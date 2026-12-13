source "https://rubygems.org"

gem "jekyll", "~> 4.4.1"
gem "minimal-mistakes-jekyll", "~> 4.28"

# Jekyll plugins, also listed under plugins: in _config.yml
group :jekyll_plugins do
  gem "jekyll-feed", "~> 0.12"
  gem "jekyll-include-cache", "~> 0.2"
  gem "jekyll-redirect-from", "~> 0.16"
end

# Windows and JRuby have no zoneinfo files, so bundle the time zone data
platforms :mingw, :x64_mingw, :mswin, :jruby do
  gem "tzinfo", ">= 1", "< 3"
  gem "tzinfo-data"
end

# faster directory watching for jekyll serve on Windows
gem "wdm", "~> 0.1", :platforms => [:mingw, :x64_mingw, :mswin]

# newer http_parser.rb versions have no JRuby build
gem "http_parser.rb", "~> 0.6.0", :platforms => [:jruby]

# Link and image checking of the built site: bundle exec rake proof
group :test do
  gem "html-proofer", "~> 5.2"
  gem "rake", "~> 13.0"
  # Browser check of the built site (MathJax errors, (???), script errors): bundle exec rake proof:browser
  gem "ferrum", "~> 1.0"
end
