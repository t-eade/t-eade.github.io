# Link and image checks for the built site, using html-proofer.
#
#   bundle exec rake proof            build (production) and run the internal check: run this after content changes
#   bundle exec rake proof:internal   internal check on an existing _site (CI runs this after its own build)
#   bundle exec rake proof:external   internal + external links on an existing _site (weekly workflow)
#   bundle exec rake guide            rebuild the user guide PDF (docs/user-guide/user-guide.pdf) with LuaLaTeX
#   bundle exec rake card             rebuild the social preview card (og_image) from its LaTeX source
#
# Windows needs libcurl for html-proofer to load, even for the internal check:
#   ridk exec pacman -S --needed mingw-w64-ucrt-x86_64-curl   (from an administrator terminal)

require "html-proofer"
require "yaml"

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

desc "Build the site for production and check internal links, anchors and images"
task proof: :build do
  proof(INTERNAL_OPTIONS)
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

namespace :proof do
  desc "Check internal links, anchors and images in an existing _site"
  task :internal do
    proof(INTERNAL_OPTIONS)
  end

  desc "Check internal and external links in an existing _site"
  task :external do
    proof(EXTERNAL_OPTIONS)
  end
end
