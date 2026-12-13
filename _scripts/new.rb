# frozen_string_literal: true

# Creates a new note or post with the site's front matter and a starting skeleton.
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
  Create a new note or post with correct front matter and a starting skeleton.

  Usage:
    ruby _scripts/new.rb note <collection> "<title>" [--order N]
    ruby _scripts/new.rb post "<title>" [--category NAME]... [--tag NAME]...
    ruby _scripts/new.rb --help

  Collections: %<collections>s

  Examples:
    ruby _scripts/new.rb note algebra "Rings and Ideals"
    ruby _scripts/new.rb note algebraic-geometry "Affine Varieties" --order 2
    ruby _scripts/new.rb post "Units in a Product of Rings" --category algebra --tag rings --tag exercises

  Options:
    --order N        Notes: the note's position in its collection. Default: one more than the
                     highest. If N is already taken, the notes that would need their order
                     raised are listed; none of them is changed.
    --category NAME  Posts: a category (it becomes part of the URL). Repeat for more than one.
    --tag NAME       Posts: a tag, lowercase and hyphenated. Repeat for more than one.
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
when "post"
  nil
when nil
  fail_with("say what to create: note or post.")
else
  fail_with("unknown kind \"#{kind}\". Use note or post.")
end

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
