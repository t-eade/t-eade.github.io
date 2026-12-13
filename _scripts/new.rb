# frozen_string_literal: true

# Creates a new note, post or collection with the site's front matter and a starting skeleton.
# Plain Ruby (standard library only). Run it from anywhere in the repository:
#
#   ruby _scripts/new.rb --help
#
# Placeholders in the new file start with "PLACEHOLDER:". _layouts/content.html stops a
# production build (bundle exec rake proof, and the deploy workflow) while any are left,
# so a page can't go live half-written; bundle exec jekyll serve still shows it.

require "date"
require "fileutils"
require "json"
require "yaml"

ROOT = File.expand_path("..", __dir__)
MARKER = "PLACEHOLDER:"

HELP = <<~TEXT
  Create a new note, post or collection with correct front matter and a starting skeleton.

  Usage:
    ruby _scripts/new.rb note <collection> "<title>" [--order N]
    ruby _scripts/new.rb post "<title>" [--category NAME]... [--tag NAME]...
    ruby _scripts/new.rb collection "<title>" [--under PAGE]
    ruby _scripts/new.rb --help

  Collections: %<collections>s

  Examples:
    ruby _scripts/new.rb note algebra "Rings and Ideals"
    ruby _scripts/new.rb note algebraic-geometry "Affine Varieties" --order 2
    ruby _scripts/new.rb post "Units in a Product of Rings" --category algebra --tag rings --tag exercises
    ruby _scripts/new.rb collection "Topology"
    ruby _scripts/new.rb collection "Riemann Surfaces" --under geometry

  Options:
    --order N        Notes: the note's position in its collection. Default: one more than the
                     highest. If N is already taken, the notes that would need their order
                     raised are listed; none of them is changed.
    --category NAME  Posts: a category (it becomes part of the URL). Repeat for more than one.
    --tag NAME       Posts: a tag, lowercase and hyphenated. Repeat for more than one.
    --under PAGE     Collections: list it on the landing page at /PAGE/ (one with
                     note_collections:, such as geometry) instead of in the menu and on the
                     home page. Its URL is then /PAGE/<name>/.
    -h, --help       Show this help.

  Put the title in double quotes. In Windows PowerShell 5.1, a title containing a double
  quote doesn't arrive in one piece: create the page with a simpler title, then edit it.

  The new file's placeholders start with "#{MARKER}". bundle exec rake proof (and the deploy)
  fails until every one is filled in or deleted; bundle exec jekyll serve still shows the page.
TEXT

def fail_with(message)
  warn "Error: #{message}"
  warn "Run ruby _scripts/new.rb --help for usage."
  exit 1
end

def rel(path)
  path.delete_prefix("#{ROOT}/")
end

# The front matter of a Markdown or HTML file, or {} if it has none or it doesn't parse.
def front_matter(path)
  text = File.read(path, encoding: "UTF-8")
  match = text.match(/\A---\s*\r?\n(.*?)\r?\n---\s*(\r?\n|\z)/m)
  return {} unless match

  data = YAML.safe_load(match[1], permitted_classes: [Date, Time], aliases: false)
  data.is_a?(Hash) ? data : {}
rescue Psych::Exception
  {}
end

def slugify(title)
  title.unicode_normalize(:nfkd)
       .gsub(/\p{Mn}/, "")        # accents: "é" -> "e"
       .downcase
       .gsub(/['’]/, "")     # apostrophes: "groups'" -> "groups"
       .gsub(/[^a-z0-9]+/, "-")
       .gsub(/\A-+|-+\z/, "")
end

def yaml_string(text)
  JSON.generate(text) # a JSON string is a valid double-quoted YAML string
end

def collection_config
  config = YAML.safe_load(File.read(File.join(ROOT, "_config.yml"), encoding: "UTF-8"),
                          permitted_classes: [Date, Time], aliases: false)
  config["collections"] || {}
end

def collections
  collection_config.keys
end

# A note's permalink: the collection's permalink: in _config.yml with :name (or :title) as the
# slug, e.g. /geometry/algebraic-geometry/:name/; without one, /<collection>/<slug>/.
def note_permalink(collection, slug)
  pattern = (collection_config[collection] || {})["permalink"] || "/:collection/:name/"
  pattern.gsub(":collection", collection).gsub(/:name|:title/, slug).sub(%r{/?\z}, "/")
end

def site_files
  dirs = ["", "_pages"] + collections.map { |c| "_#{c}" }
  dirs.flat_map { |d| Dir.glob(File.join(ROOT, d, "*.{md,markdown,html}")) }.uniq
end

def list_values(value)
  case value
  when Array then value.map(&:to_s)
  when String then value.split
  else []
  end
end

def check_name!(kind, name)
  return if name.match?(/\A[a-z0-9]+(-[a-z0-9]+)*\z/)

  fail_with("#{kind} \"#{name}\" must be lowercase letters and digits, joined by hyphens (e.g. ring-isomorphisms).")
end

def write_new(path, text)
  fail_with("#{rel(path)} already exists. Nothing was written.") if File.exist?(path)
  File.open(path, "wx", encoding: "UTF-8") { |f| f.write(text) } # "x": never overwrite
rescue Errno::EEXIST
  fail_with("#{rel(path)} already exists. Nothing was written.")
end

# --- collection helpers ------------------------------------------------------
# A new collection is written into existing files as text, never by re-dumping the YAML, so their
# comments and layout stay as they are. Every edit is worked out and checked first, and only then
# are the files written, so a refused collection changes nothing.

RESERVED_COLLECTIONS = %w[posts drafts data includes layouts plugins pages scripts sass site].freeze
MENU_FITS = 5 # menu items that fit on one line down to about 880px (see the user guide)

# A file's lines, its line ending and whether it ended with one, so edits keep its style.
def read_lines(path)
  text = File.read(path, encoding: "UTF-8")
  { lines: text.split(/\r?\n/, -1).tap { |l| l.pop if l.last == "" }, eol: text.include?("\r\n") ? "\r\n" : "\n" }
end

def join_lines(file)
  file[:lines].join(file[:eol]) + file[:eol]
end

# The index of the line after the YAML block that starts at the top-level key, skipping blank
# lines at its end: where a new entry at the end of that block goes.
def block_end(lines, key, path)
  start = lines.index { |l| l.match?(/\A#{Regexp.escape(key)}:\s*(#.*)?\z/) }
  fail_with("no top-level #{key}: in #{rel(path)}. Nothing was written.") unless start
  stop = ((start + 1)...lines.size).find { |i| lines[i].match?(/\A\S/) } || lines.size
  stop -= 1 while stop > start + 1 && lines[stop - 1].strip.empty?
  [start, stop]
end

def create_collection(title, name, under)
  config_path = File.join(ROOT, "_config.yml")
  nav_path = File.join(ROOT, "_data", "navigation.yml")
  cards_path = File.join(ROOT, "_includes", "home", "sections.html")
  index_path = File.join(ROOT, "#{name}.md")

  if collections.include?(name) || RESERVED_COLLECTIONS.include?(name) || Dir.exist?(File.join(ROOT, "_#{name}"))
    fail_with("there is already a collection or folder called #{name}. Choose a different title.")
  end
  fail_with("#{rel(index_path)} already exists. Nothing was written.") if File.exist?(index_path)

  landing = nil
  if under
    landing = site_files.find { |f| front_matter(f)["permalink"].to_s.sub(%r{/?\z}, "/") == "/#{under}/" }
    fail_with("no page has the permalink /#{under}/.") unless landing
    unless front_matter(landing).key?("note_collections")
      fail_with("#{rel(landing)} has no note_collections: list, so it isn't a landing page.")
    end
  end
  permalink = under ? "/#{under}/#{name}/" : "/#{name}/"
  clash = site_files.find { |f| front_matter(f)["permalink"].to_s.sub(%r{/?\z}, "/") == permalink }
  fail_with("the permalink #{permalink} is already used by #{rel(clash)}. Choose a different title.") if clash

  # _config.yml: the collection, and its layout: content default
  config = read_lines(config_path)
  _, stop = block_end(config[:lines], "collections", config_path)
  entry = ["", "  #{name}:", "    output: true", "    sort_by: order"]
  entry << "    permalink: #{permalink}:name/" if under
  config[:lines].insert(stop, *entry)
  _, stop = block_end(config[:lines], "defaults", config_path)
  config[:lines].insert(stop, "  - scope:", "      path: \"\"", "      type: #{name}", "    values:",
                        "      layout: content")
  new_config = join_lines(config)
  parsed = YAML.safe_load(new_config, permitted_classes: [Date, Time], aliases: false)
  unless parsed.dig("collections", name) &&
         parsed["defaults"].any? { |d| d.dig("scope", "type") == name && d.dig("values", "layout") == "content" }
    fail_with("couldn't add the collection to _config.yml safely; add it by hand (see the user guide). Nothing was written.")
  end

  edits = { config_path => new_config }
  menu_size = nil
  if under
    # the landing page: add the name to its note_collections: [ ... ] list
    text = File.read(landing, encoding: "UTF-8")
    pattern = /^(note_collections:[ \t]*\[)([^\]\r\n]*)\]/
    unless text.match?(pattern)
      fail_with("write note_collections: in #{rel(landing)} on one line, as [a, b], or add #{name} to it by hand. Nothing was written.")
    end
    edits[landing] = text.sub(pattern) { "#{Regexp.last_match(1)}#{[Regexp.last_match(2).strip, name].reject(&:empty?).join(', ')}]" }
  else
    # the menu: before Blog if it's there (the subjects come first), otherwise at the end
    nav = read_lines(nav_path)
    start, stop = block_end(nav[:lines], "main", nav_path)
    blog = (start...stop).find { |i| nav[:lines][i].match?(%r{\A\s+url:\s*/blog/\s*\z}) }
    item = ["  - title: #{yaml_string(title)}", "    url: #{permalink}"]
    if blog && nav[:lines][blog - 1].match?(/\A\s*- title:/)
      nav[:lines].insert(blog - 1, *item, "")
    else
      nav[:lines].insert(stop, "", *item)
    end
    new_nav = join_lines(nav)
    main = YAML.safe_load(new_nav)["main"]
    unless main.is_a?(Array) && main.any? { |m| m["url"] == permalink }
      fail_with("couldn't add the collection to the menu in #{rel(nav_path)} safely. Nothing was written.")
    end
    menu_size = main.size
    edits[nav_path] = new_nav

    # the home page's Notes cards
    cards = File.read(cards_path, encoding: "UTF-8")
    pattern = /(default: "Notes\|[^;"]*)/
    unless cards.match?(pattern)
      fail_with("couldn't find the Notes group in #{rel(cards_path)}. Nothing was written.")
    end
    edits[cards_path] = cards.sub(pattern) { "#{Regexp.last_match(1)} #{permalink}" }
  end

  write_new(index_path, <<~INDEX)
    ---
    title: #{yaml_string(title)}
    description: "#{MARKER} one plain-text sentence saying what these notes cover, no maths."
    layout: collection
    permalink: #{permalink}
    collection: #{name}
    entries_layout: list
    mathjax: false   # no maths on this page; delete this line if it gains some
    ---

    <!-- Anything written here appears above the list of notes: an introduction, the main source,
    or a list of planned topics. -->
  INDEX
  edits.each { |path, text| File.binwrite(path, text) } # binary: keep each file's own line endings

  puts "Created #{rel(index_path)}, the index page of the #{name} collection (live at #{permalink} once published)."
  puts "Added #{name} to collections: and defaults: in _config.yml."
  if under
    puts "Added #{name} to note_collections: in #{rel(landing)}, so it has a card on /#{under}/."
  else
    puts "Added #{title} to the menu (main: in #{rel(nav_path)}) and to the Notes cards on the home page " \
         "(#{rel(cards_path)})."
    if menu_size > MENU_FITS
      puts
      puts "The menu now has #{menu_size} items. Only #{MENU_FITS} fit on one line on narrower screens; the theme " \
           "moves the last ones behind its menu button. To keep it short, put the collection under a landing " \
           "page instead (--under)."
    end
  end
  puts
  puts "Next:"
  puts "  1. Replace the \"#{MARKER}\" in #{rel(index_path)}'s description: it shows on the collection's card."
  puts "  2. Restart bundle exec jekyll serve if it's running: it doesn't reload _config.yml."
  puts "  3. Write the first note: ruby _scripts/new.rb note #{name} \"<title>\""
  puts "  4. Run: bundle exec rake proof"
end

# --- arguments ---------------------------------------------------------------

args = ARGV.dup
if args.empty? || args.include?("--help") || args.include?("-h")
  puts format(HELP, collections: collections.join(", "))
  exit 0
end

options = { categories: [], tags: [] }
positional = []
until args.empty?
  arg = args.shift
  case arg
  when "--order"
    value = args.shift
    fail_with("--order needs a whole number of 1 or more, e.g. --order 2.") unless value&.match?(/\A[1-9]\d*\z/)
    options[:order] = value.to_i
  when "--under"
    value = args.shift
    fail_with("--under needs a landing page's name, e.g. --under geometry.") if value.nil? || value.start_with?("-")
    options[:under] = value.delete_prefix("/").delete_suffix("/")
  when "--category", "--tag"
    value = args.shift
    fail_with("#{arg} needs a name, e.g. #{arg} algebra.") if value.nil? || value.start_with?("-")
    (arg == "--tag" ? options[:tags] : options[:categories]) << value
  when /\A-/
    fail_with("unknown option #{arg}.")
  else
    positional << arg
  end
end

kind = positional.shift
case kind
when "note"
  collection = positional.shift
  fail_with("give a collection and a title: ruby _scripts/new.rb note algebra \"Rings and Ideals\".") if collection.nil?
  unless collections.include?(collection)
    fail_with("unknown collection \"#{collection}\". Use one of: #{collections.join(', ')}.")
  end
when "post", "collection"
  nil
when nil
  fail_with("say what to create: note, post or collection.")
else
  fail_with("unknown kind \"#{kind}\". Use note, post or collection.")
end
fail_with("--under is for collections only.") if options[:under] && kind != "collection"
fail_with("--order is for notes only.") if options[:order] && kind != "note"

title = positional.shift.to_s.strip
fail_with("the title is missing or empty.") if title.empty?
unless positional.empty?
  fail_with("too many words after the title (#{positional.map(&:inspect).join(' ')}). " \
            "Put the whole title in one pair of double quotes.")
end
slug = slugify(title)
fail_with("the title \"#{title}\" has no letters or digits to make a file name from.") if slug.empty?

today = Date.today.iso8601

# --- note --------------------------------------------------------------------

if kind == "note"
  fail_with("--category and --tag are for posts only (tags on a note fail the proof).") unless
    options[:categories].empty? && options[:tags].empty?

  dir = File.join(ROOT, "_#{collection}")
  path = File.join(dir, "#{slug}.md")
  permalink = note_permalink(collection, slug)
  fail_with("#{rel(path)} already exists. Nothing was written.") if File.exist?(path)

  clash = site_files.find { |f| front_matter(f)["permalink"].to_s.sub(%r{/?\z}, "/") == permalink }
  fail_with("the permalink #{permalink} is already used by #{rel(clash)}. Choose a different title.") if clash

  notes = Dir.glob(File.join(dir, "*.md")).map do |f|
    fm = front_matter(f)
    { file: rel(f), title: fm["title"].to_s, order: fm["order"] }
  end
  orders = notes.map { |n| n[:order] }.grep(Integer)
  order = options[:order] || (orders.max || 0) + 1
  to_raise = notes.select { |n| n[:order].is_a?(Integer) && n[:order] >= order }.sort_by { |n| n[:order] }

  FileUtils.mkdir_p(dir) # a new collection's folder may not exist yet (git keeps no empty folders)
  write_new(path, <<~NOTE)
    ---
    layout: content
    title: #{yaml_string(title)}
    permalink: #{permalink}
    toc: true
    toc_sticky: true
    excerpt: "#{MARKER} one plain-text sentence saying what this note covers, no maths."
    status: stub
    last_modified_at: #{today}
    order: #{order}
    ---

    #{MARKER} an introductory paragraph.

    ## Definitions

    #{MARKER} write this section, or rename it.

    ## Examples

    #{MARKER} write this section, or rename it.
  NOTE

  puts "Created #{rel(path)} (order #{order}, live at #{permalink} once published)."
  unless to_raise.empty?
    puts
    puts "Order #{order} is already taken. To insert this note, raise these notes' order by 1 (not changed):"
    to_raise.each { |n| puts "  #{n[:file]}: #{n[:title]} (order #{n[:order]} -> #{n[:order] + 1})" }
  end
  puts
  puts "Next:"
  puts "  1. Replace every \"#{MARKER}\": the excerpt, the introduction and the two sections."
  puts "  2. Write the note, and preview it with: bundle exec jekyll serve"
  puts "  3. Run: bundle exec rake proof"
  exit 0
end

# --- collection --------------------------------------------------------------

if kind == "collection"
  fail_with("--category and --tag are for posts only.") unless options[:categories].empty? && options[:tags].empty?
  create_collection(title, slug, options[:under])
  exit 0
end

# --- post --------------------------------------------------------------------

options[:categories].each { |c| check_name!("Category", c) }
options[:tags].each { |t| check_name!("Tag", t) }

path = File.join(ROOT, "_posts", "#{today}-#{slug}.md")
fail_with("#{rel(path)} already exists. Nothing was written.") if File.exist?(path)

posts = Dir.glob(File.join(ROOT, "_posts", "*.{md,markdown,html}")).map { |f| front_matter(f) }
known_tags = posts.flat_map { |fm| list_values(fm["tags"]) }.uniq.sort
known_categories = posts.flat_map { |fm| list_values(fm["categories"]) }.uniq.sort

categories_line = options[:categories].empty? ? "" : "categories: [#{options[:categories].uniq.join(', ')}]\n"
write_new(path, <<~POST)
  ---
  layout: content
  title: #{yaml_string(title)}
  description: "#{MARKER} one plain-text sentence saying what this post is about, no maths."
  #{categories_line}tags: [#{options[:tags].uniq.join(', ')}]
  ---

  #{MARKER} the first paragraph. It becomes the summary in post listings, so keep footnotes out of it.

  ## #{MARKER} first section
POST

puts "Created #{rel(path)}."
puts "Existing categories: #{known_categories.empty? ? '(none)' : known_categories.join(', ')}"
puts "Existing tags: #{known_tags.empty? ? '(none)' : known_tags.join(', ')}"
new_categories = options[:categories] - known_categories
new_tags = options[:tags] - known_tags
puts "New categories (check they aren't near-duplicates): #{new_categories.join(', ')}" unless new_categories.empty?
puts "New tags (check they aren't near-duplicates): #{new_tags.join(', ')}" unless new_tags.empty?
puts "Tag it exercises if it works through a textbook exercise." unless options[:tags].include?("exercises")
puts
puts "Next:"
puts "  1. Replace every \"#{MARKER}\": the description, the first paragraph and the heading."
puts "  2. Write the post, and preview it with: bundle exec jekyll serve"
puts "  3. Run: bundle exec rake proof"
