# frozen_string_literal: true

# The browser check behind `bundle exec rake proof:browser` (and the end of `rake proof`).
#
# html-proofer reads the HTML Jekyll writes; this opens every page of an existing _site in a
# headless Chrome or Edge, after MathJax and site.js have run, and reports:
#   - MathJax errors (red text: a TeX typo, an unknown macro), with the TeX and its ## section;
#   - (???) from an \eqref whose label isn't on the page;
#   - uncaught script errors, console errors and failed loads (a missing script, say).
# It skips the redirect stubs that redirect_from: writes.
#
# The site is served from _site on a free local port. MathJax comes from jsDelivr, so the check
# needs a network connection. The browser is BROWSER_PATH if set; otherwise Ferrum finds Chrome,
# and on Windows without Chrome this falls back to Edge.

require "ferrum"
require "webrick"

module BrowserCheck
  WINDOWS_BROWSERS = [
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "C:/Program Files/Microsoft/Edge/Application/msedge.exe"
  ].freeze

  # Runs in each page once it has loaded. Waits for MathJax's first typeset, then looks at the
  # MathML of every formula and at the page's remaining text:
  #   - a TeX error is an <merror>, with its message in data-mjx-error;
  #   - an unknown macro isn't an error in MathJax 4: it shows its name in red (mathcolor="red");
  #   - an \eqref to an unknown label is the text "(???)";
  #   - a formula MathJax never found (an unclosed brace hides the closing delimiter) stays in the
  #     text as \[ ... \], \( ... \), $$ or a $ directly before \ or { (kramdown removes the backslash
  #     from a typed \( or \[, and a literal dollar, \\$, is followed by a number).
  # Finally it scrolls down and back: the theme's table-of-contents script only fails on a scroll.
  PAGE_SCRIPT = <<~'JS'
    const problems = [];
    const content = document.querySelector(".page__content") || document.body;
    const headings = Array.from(content.querySelectorAll("h2"));
    const heading = (h) => Array.from(h.childNodes)
      .filter((n) => !(n.classList && n.classList.contains("header-link")))
      .map((n) => n.textContent).join("").trim();
    const section = (node) => {
      let last = null;
      for (const h of headings) {
        if (h.compareDocumentPosition(node) & Node.DOCUMENT_POSITION_FOLLOWING) last = h;
      }
      return last ? ` in section "${heading(last)}"` : "";
    };
    const shorten = (s) => { s = s.trim().replace(/\s+/g, " "); return s.length > 80 ? s.slice(0, 77) + "..." : s; };

    if (window.MathJax && !window.MathJax.version) {
      problems.push("MathJax didn't load (the page has maths, but the MathJax script never ran)");
    } else if (window.MathJax && window.MathJax.startup && window.MathJax.startup.promise) {
      await MathJax.startup.promise;
      for (const item of MathJax.startup.document.math) {
        const mml = MathJax.startup.toMML(item.root);
        const tex = shorten(item.math);
        const where = section(item.typesetRoot || item.start.node);
        const error = mml.match(/<merror[^>]*data-mjx-error="([^"]*)"/);
        if (error || mml.includes("<merror")) {
          problems.push(`MathJax error${where}: ${error ? error[1] : "unknown error"}: ${tex}`);
        }
        for (const red of mml.matchAll(/<m(?:text|i)[^>]*mathcolor="red"[^>]*>\s*(\\[^<\s]*)/g)) {
          problems.push(`unknown macro ${red[1]}${where}: ${tex}`);
        }
        if (mml.includes("???")) {
          problems.push(`\\eqref shows (???)${where}, label not on this page: ${tex}`);
        }
      }
    }

    const skip = "mjx-container, code, pre, kbd, script, style";
    const walker = document.createTreeWalker(content, NodeFilter.SHOW_TEXT, {
      acceptNode: (n) => n.parentElement.closest(skip) ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT
    });
    while (walker.nextNode()) {
      const text = walker.currentNode.textContent;
      const at = text.search(/\\[\[\]()]|\$\$|\$[\\{]/);
      if (at >= 0) {
        problems.push(`maths shown as plain text${section(walker.currentNode)} (often an unclosed brace): ` +
                      shorten(text.slice(at)));
      }
    }

    const pause = () => new Promise((resolve) => setTimeout(resolve, 300));
    window.scrollTo(0, document.documentElement.scrollHeight);
    window.dispatchEvent(new Event("scroll"));
    await pause();
    window.scrollTo(0, 0);
    window.dispatchEvent(new Event("scroll"));
    await pause();
    return problems;
  JS

  module_function

  def run(site_dir)
    abort "No #{site_dir} folder: build the site first (bundle exec jekyll build)." unless Dir.exist?(site_dir)
    files = Dir.glob("**/*.html", base: site_dir).sort
    # Skip redirect_from stubs (jekyll-redirect-from): they hold no content, and they jump to the
    # live site, where a page that moved in this build doesn't exist yet.
    files.reject! { |file| File.read(File.join(site_dir, file)).include?("<title>Redirecting&hellip;</title>") }
    pages = files.map { |file| url_path(file) }

    server = WEBrick::HTTPServer.new(Port: 0, BindAddress: "127.0.0.1", DocumentRoot: site_dir,
                                     Logger: WEBrick::Log.new(File::NULL), AccessLog: [])
    Thread.new { server.start }
    base = "http://127.0.0.1:#{server.config[:Port]}"
    browser = Ferrum::Browser.new(**browser_options)

    puts "Opening #{pages.size} pages in #{File.basename(browser.process.command.path)} ..."
    problems = pages.flat_map do |path|
      check_page(browser, base, path).map { |problem| "#{path}: #{problem}" }
    end

    if problems.empty?
      puts "Browser check finished: no MathJax errors, (???) or script errors on #{pages.size} pages."
    else
      puts problems
      $stdout.flush # so the list comes before abort's message, which goes to stderr
      abort "Browser check found #{problems.size} #{problems.size == 1 ? 'problem' : 'problems'}."
    end
  ensure
    browser&.quit
    server&.shutdown
  end

  def check_page(browser, base, path)
    browser.console.clear
    browser.go_to(base + path)
    problems = browser.evaluate(PAGE_SCRIPT, timeout: 30)
    problems + browser.console.select(&:error?).map { |message| console_problem(message, base) }
  rescue Ferrum::Error => e
    ["couldn't be checked: #{e.class.name.split('::').last}: #{e.message.lines.first&.strip}"]
  end

  def console_problem(message, base)
    text = message.text.to_s.lines.first.to_s.strip # an exception's first line; its stack trace follows
    location = message.location
    if location&.url && !location.url.empty?
      file = location.url.delete_prefix(base)
      text += " (#{file}#{":#{location.line}" if location.line})"
    end
    message.source == :exception ? "script error: #{text}" : "console error: #{text}"
  end

  # _site/category-theory/index.html -> /category-theory/; 404.html stays as it is.
  def url_path(file)
    "/" + file.sub(%r{(\A|/)index\.html\z}, '\1')
  end

  def browser_options
    options = { headless: true, timeout: 30, process_timeout: 30 }
    path = ENV.fetch("BROWSER_PATH", nil)
    path ||= WINDOWS_BROWSERS.find { |p| File.exist?(p) } if Gem.win_platform?
    options[:browser_path] = path if path
    # GitHub's Ubuntu runners don't allow Chrome's sandbox; a CI run only opens this site's pages.
    options[:browser_options] = { "no-sandbox" => nil } if ENV["CI"]
    options
  end
end
