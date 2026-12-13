# Mathematical Journey: conventions

A personal Jekyll site (Minimal Mistakes 4.28.1 from the gem, dark skin) for my notes on algebra,
geometry and category theory. Pushing to `main` deploys it to GitHub Pages
(`.github/workflows/jekyll.yml`), so **ask before pushing**.

Detail for each area is in `.claude/rules/`, which loads when you read or edit matching files. Before
writing a new note or post, read an existing one in the same folder so the content rules load. The
author's guide is `docs/user-guide/user-guide.pdf` (source in `docs/user-guide/`); the README covers
the stack and local setup.

## Commands

- `bundle exec jekyll serve`: preview at http://127.0.0.1:4000/.
- `bundle exec rake proof`: production build, then html-proofer checks every internal link, `#anchor`
  and image, then the browser check opens every page in headless Chrome or Edge and reports MathJax
  errors, unknown macros, (???) from `\eqref`, maths left as plain text and script errors.
  **Run it after every content or template change, before committing.** CI runs the same checks
  (`rake proof:internal`, `rake proof:browser`) and a failure stops the deploy.
- `bundle exec rake guide`: rebuild the user guide PDF (LuaLaTeX).
- `bundle exec rake card`: rebuild the social preview card from its LaTeX source (pdflatex, Inkscape),
  writing to the `og_image` path.
- `bundle exec rake favicon`: rebuild the favicon SVG and PNGs from `assets/images/source/favicon.rb`
  (Ruby, Inkscape); bump the `?v=` query on the favicon links after a new design.
- `bundle exec rake proof:external` also checks external links; the weekly workflow
  `.github/workflows/external-links.yml` runs it.
- On Windows html-proofer needs libcurl: `ridk exec pacman -S --needed mingw-w64-ucrt-x86_64-curl`.
- The browser check (`_scripts/browser_check.rb`) uses Chrome, or Edge on Windows without Chrome;
  `BROWSER_PATH` overrides. It needs the network, since MathJax comes from jsDelivr.

The browser check finds errors, not bad layout. After changing maths, equations or scripts, still look
at the page: equation numbers are right, tooltips open, proofs fold.

## Hard rules

- **The repository is public:** never add an email address or other private details.
- **Ask before pushing.**
- Don't commit `_site/`, `.jekyll-cache/` or LaTeX build output (`*.aux`, `*.dvi`, `*.log`, the
  guide's `_minted/`). Do commit diagram and image `.tex` sources with their exported SVG/PNG, and
  `docs/user-guide/user-guide.pdf`.
- **Whenever a feature is added or changed, update the user guide and rebuild the PDF**
  (`bundle exec rake guide`). Test any changed example on a copy of the site, and quote error messages
  from a real build.
- Unfinished sections stay in the file inside `<!-- ... -->` comments. Don't delete them. (They're
  still published in the HTML source, and Liquid inside them still runs.)
- Keep local copies of theme files to the three overrides in `_includes/` (see the templates rule).

## Writing style

- British English (`locale: en-GB`): emphasise, organisation, colour, analyse.
- Write in the first person ("I", "we"). The tone is relaxed but the maths must be rigorous.
- Keep my voice. Fix errors and unclear wording, but don't rewrite my prose into a different style or
  add enthusiasm I didn't write.
- Italicise a term where it is defined (`*morphism*`) and book titles (`*Algebra: Chapter 0*`).
- Cite sources by author with the citation include, never a hand-typed link: Aluffi
  (*Algebra: Chapter 0*), Vakil (*The Rising Sea*), Riehl (*Category Theory in Context*).

## Maths conventions

- Rings are unital, and ring homomorphisms send $1$ to $1$ (stated on `/notation/`).
- Use the macros (`\cat{C}`, `\Hom`, `\id`, `\then` for →, `\inv` for ^{-1}, `\Z`, `\Spec`, …) rather
  than writing them out. They're defined only in `_data/notation.yml`, which generates both the MathJax
  macros and the `/notation/` page: never add a macro to `_includes/head/custom.html` by hand.
- Name categories in sans-serif: `$\cat{Set}$`, `$\cat{Grp}$`.

## Where things are

| What | Where |
|------|-------|
| Notes | `_groups/`, `_rings/`, `_algebraic-geometry/`, `_differential-geometry/`, `_category-theory/` (collections sorted by `order`; the algebra ones are under `/algebra/`, a landing page in `algebra.md`, and the geometry ones under `/geometry/`, in `geometry.md`) |
| Posts | `_posts/YYYY-MM-DD-slug.md` |
| Top-level pages | root `*.md` and `_pages/`; link each from `_data/navigation.yml` (see the data-files rule) |
| Menu, Reference page cards, footer links | `_data/navigation.yml` (`main:`, `reference:`, `footer:`) |
| Home page cards, recent list, reading list | `index.md` and `_includes/home/` |
| Glossary, notation, references | `_data/glossary.yml`, `notation.yml`, `references.yml` |
| Styles, every colour | `assets/css/custom.css` |
| All site JavaScript | `assets/js/site.js` |
| The one layout for notes and posts | `_layouts/content.html` (wraps the theme's `single`) |
| Build-stopping checks | `_plugins/build_error.rb` (`{{ "message" \| build_error }}`) |
| Browser check of the built site | `_scripts/browser_check.rb` (`rake proof:browser`) |
| Site settings, defaults, exclude list | `_config.yml` |

## Commits

One plain sentence in the past tense, sentence case, no prefix or full stop (for example, "Added posets
as a categorical example").
