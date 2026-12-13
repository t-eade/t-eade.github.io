---
paths:
  - "_includes/**"
  - "_layouts/**"
  - "_plugins/**"
  - "assets/css/**"
  - "assets/js/**"
  - "_config.yml"
  - "Gemfile"
  - "Gemfile.lock"
  - "Rakefile"
---

# Templates, styles, scripts and settings

## Theme overrides: recheck on a Minimal Mistakes upgrade

The theme comes from the gem (`bundle info minimal-mistakes-jekyll --path` shows its files). Keep local
copies of theme files to these three, all written against 4.28.1:

- `_includes/post_pagination.html`: previous/next cards by `order` for collection notes (no link at
  either end of a series); for posts, the theme's original markup word for word. On upgrading, compare
  the posts branch with the gem's new file.
- `_includes/page__meta.html`: the theme's file with one added line (marked with a comment) for the
  status badge. On upgrading, copy the gem's new file and add that line again.
- `_includes/breadcrumbs.html`: rewritten, keeping the theme's markup and classes. Each crumb is a
  folder of the URL that is a page, with that page's title; folders with no page (a post's year and
  month) are skipped; a page with no title (404) gets none. On upgrading, compare the markup with the
  gem's new file.

The "Page layout: centred on wide screens" block in `assets/css/custom.css` also depends on the theme:
it centres the page from 1024px (the theme leaves an empty author-profile column on the left) and
hard-codes the theme's gutter widths, 200px and 300px (`$right-sidebar-width-narrow`,
`$right-sidebar-width`). The "Breadcrumbs" block after it lines the crumbs up with the title, using the
same widths and `$max-width` (1550px, set in `assets/css/main.scss`). On upgrading, check those in the
gem's `_sass/` and look at a note, a post and the home page on a wide screen.

`_layouts/content.html` isn't an override: it's the one layout for notes and posts, a thin wrapper
around the theme's `single` that adds References and Recent changes, and stops production builds
on `PLACEHOLDER:` text from `_scripts/new.rb`. Don't add `note` or `post` layouts
back. Jekyll's `page.previous`/`page.next` for collection documents follow `sort_by: order`.

## MathJax: retest on every version change

MathJax is pinned (4.1.3) in `_includes/head/custom.html`. **Whenever the pinned version changes,
retest equation numbering and `\eqref` in the browser:** numbers are still (2.1), (2.2)… restarting at
each `##`; clicking an `\eqref`, and loading a page with an equation `#hash`, still scrolls, flashes and
opens a closed proof. The section numbering relies on MathJax internals (the tags object and the
`startup.ready` pre-filter plus `tagformat` in the head include), and `site.js` on MathJax's markup
(`mjx-container`, `data-mjx-href`, the `mjx-eqn:` ids). Category Theory Basics has a labelled
equation to test with. The browser check (`_scripts/browser_check.rb`) relies on MathJax too:
`MathJax.startup.document.math`, `startup.toMML`, `<merror data-mjx-error>` and the red `mathcolor`
of an unknown macro. Break a copy of the site (an unknown macro, `x^1^2`, an unknown `\eqref`, an
unclosed brace) and check each is still reported.

## Colours (`assets/css/custom.css`)

- Every colour is set once, in the `:root` block under "Colours: edit here only". Never write a hex or
  `rgba()` value in a rule: use a variable (`var(--box-…)` for boxes, glossary and pager purples, and the
  link flash `--box-flash`).
- A new colour gets its own variable in `:root`, with a comment saying where it's used. A new box type
  gets its own accent variable and the same background.
- Backgrounds are translucent: `color-mix(in srgb, var(--box-…) var(--box-tint), transparent)`.
  `--box-tint` (8%) sets every tint; keep it at 25% or below so text meets WCAG AA over `#252a34`.
- The glossary tooltip background (`--gloss-tip-bg`) stays solid, because it floats over text.

## Scripts (`assets/js/site.js`)

- All the site's own JavaScript, in commented parts: link flash, glossary tooltips, collapsible proofs,
  equation references, with shared helpers at the top. Put new behaviour here, never as an inline
  script in `_includes/footer/custom.html`.
- Loaded by one `<script defer>` tag in that footer include, so it runs after the page is parsed, after
  MathJax and the theme's `main.min.js`. Click handlers use the capture phase to run before the theme's
  smooth scrolling; anything involving equations waits for `MathJax.startup.promise`.

## Build errors

`{{ "message" | build_error }}` (`_plugins/build_error.rb`) stops the build with that message, shown as
"Liquid Exception: …". Use it for any front matter an include can't render, and name the page in the
message. The status, recent-changes and glossary-term includes already use it.

## Settings (`_config.yml`)

- `exclude:` keeps `docs`, `README.md`, `Rakefile` and the LaTeX source folders out of the site.
- `sass: quiet_deps: true` hides the theme gem's Sass deprecation warnings. The two left, for the
  `@import` lines in `assets/css/main.scss`, are expected: the theme has to be imported that way for
  `$max-width` to override it.
- A new collection needs a `collections:` entry and a `defaults:` entry setting `layout: content`;
  `ruby _scripts/new.rb collection` adds both, with its index page, menu item and home card (or, with
  `--under algebra` or `--under geometry`, a `/algebra/…` or `/geometry/…` permalink and a
  `note_collections:` entry in `algebra.md` or `geometry.md`). Add the new folder to `paths:` in
  `.claude/rules/content.md`.
- `author` is metadata only (`author_profile: false`); `copyright` is the footer name;
  `date_format: "%-d %B %Y"` gives British dates.
- `_includes/footer/custom.html` holds, in order: the site links (`footer:` in
  `_data/navigation.yml`, styled as the theme's "Follow" row), the licence line (notes CC BY 4.0, book
  material belongs to its authors) and the `site.js` tag. The theme's own footer (Follow, copyright)
  comes after it.
- Plugins: `jekyll-feed`, `jekyll-include-cache` and `jekyll-redirect-from` (for `redirect_from:` on a
  moved page; the browser check skips its redirect pages).
- No new gems, plugins or JS libraries without asking me first.
