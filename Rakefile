# Checks of the built site: links and images with html-proofer, then every page in a headless browser.
#
#   bundle exec rake proof            build (production), the internal check, then the browser check: run this after content changes
#   bundle exec rake proof:internal   internal check on an existing _site (CI runs this after its own build)
#   bundle exec rake proof:browser    browser check on an existing _site: MathJax errors, (???) from \eqref, script errors (CI too)
#   bundle exec rake proof:external   internal + external links on an existing _site (weekly workflow)
#   bundle exec rake guide            rebuild the user guide PDF (docs/user-guide/user-guide.pdf) with LuaLaTeX
#   bundle exec rake card             rebuild the social preview card (og_image) from its LaTeX source
#   bundle exec rake favicon          rebuild the favicon files from assets/images/source/favicon.rb
#
# Windows needs libcurl for html-proofer to load, even for the internal check:
#   ridk exec pacman -S --needed mingw-w64-ucrt-x86_64-curl   (from an administrator terminal)

require "html-proofer"
require "yaml"
require "tmpdir"

SITE_DIR = "./_site"

# Every option that differs from html-proofer's defaults, with the reason.
INTERNAL_OPTIONS = {
  checks: %w[Links Images Scripts],
  # internal links and #anchors (including anchors on other pages) are checked by default;
  # external URLs are left to proof:external so an outside site can never block a deploy
  disable_external: true,
  # every <img> must have non-empty alt text (html-proofer 5 allows alt="" by default)
  ignore_empty_alt: false,
  # links to the live site itself are checked against _site, not fetched over the network
  swap_urls: { %r{\Ahttps://t-eade\.github\.io} => "" },
  # ignore rules: each one is listed here with its reason
  ignore_urls: []
}

EXTERNAL_OPTIONS = INTERNAL_OPTIONS.merge(
  disable_external: false,
  # be polite to other sites and tolerate slow ones
  hydra: { max_concurrency: 4 },
  typhoeus: { followlocation: true, connecttimeout: 10, timeout: 30 }
)

def proof(options)
  abort "No #{SITE_DIR} folder: build the site first (bundle exec jekyll build)." unless Dir.exist?(SITE_DIR)
  # html-proofer modifies the options it is given, so pass a deep copy
  HTMLProofer.check_directory(SITE_DIR, Marshal.load(Marshal.dump(options))).run
end

desc "Build the site for production, check internal links, anchors and images, then check every page in a browser"
task proof: :build do
  proof(INTERNAL_OPTIONS)
  Rake::Task["proof:browser"].invoke
end

task :build do
  ENV["JEKYLL_ENV"] = "production"
  sh "bundle exec jekyll build"
end

desc "Build the user guide PDF (docs/user-guide/user-guide.pdf) with latexmk and LuaLaTeX"
task :guide do
  Dir.chdir("docs/user-guide") { sh "latexmk" }
end

# The card's PNG is written to the og_image path in _config.yml, so the two can't drift apart.
# Needs pdflatex and Inkscape (1.x) on the PATH. RGB_8 drops the unused alpha channel.
desc "Rebuild the social preview card (og_image in _config.yml) from assets/images/source/social-card.tex"
task :card do
  og_image = YAML.safe_load_file("_config.yml", permitted_classes: [Date, Time])["og_image"]
  abort "No og_image in _config.yml." unless og_image
  png = File.expand_path(og_image.delete_prefix("/"))
  Dir.chdir("assets/images/source") do
    sh "pdflatex -interaction=nonstopmode -halt-on-error social-card.tex"
    sh "inkscape social-card.pdf --export-type=png --export-width=1200 --export-height=630 " \
       "--export-background=#252a34 --export-png-color-mode=RGB_8 --export-filename=#{png}"
  end
  puts "Wrote #{og_image} (#{File.size(png) / 1024} KB)"
end

# The favicon SVG is written by a plain Ruby script; Inkscape (1.x, on the PATH) exports the PNGs.
# The Apple touch icon is exported from a copy with square corners, because iOS rounds the corners
# itself and shows transparent corners as black. After a new design, bump the ?v= query on the
# favicon links in _includes/head/custom.html so browsers fetch it.
desc "Rebuild favicon.svg, favicon-32.png and apple-touch-icon.png from assets/images/source/favicon.rb"
task :favicon do
  images = File.expand_path("assets/images")
  ruby "assets/images/source/favicon.rb"
  sh "inkscape #{images}/favicon.svg --export-type=png --export-width=32 --export-height=32 " \
     "--export-filename=#{images}/favicon-32.png"
  Dir.mktmpdir do |dir|
    square = File.join(dir, "apple-touch-icon.svg")
    File.write(square, File.read("#{images}/favicon.svg").sub('rx="6" ', ""))
    sh "inkscape #{square} --export-type=png --export-width=180 --export-height=180 " \
       "--export-png-color-mode=RGB_8 --export-filename=#{images}/apple-touch-icon.png"
  end
  %w[favicon.svg favicon-32.png apple-touch-icon.png].each do |name|
    puts "#{name}: #{File.size("#{images}/#{name}")} bytes"
  end
end

namespace :proof do
  desc "Check internal links, anchors and images in an existing _site"
  task :internal do
    proof(INTERNAL_OPTIONS)
  end

  desc "Check internal and external links in an existing _site"
  task :external do
    proof(EXTERNAL_OPTIONS)
  end

  # _scripts/browser_check.rb explains what it reports. Needs Chrome or Edge, and the network for MathJax.
  desc "Open every page of an existing _site in a headless browser: MathJax errors, (???), script errors"
  task :browser do
    require_relative "_scripts/browser_check"
    BrowserCheck.run(SITE_DIR)
  end
end
