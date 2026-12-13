# Mathematical Journey

[![Deploy Jekyll site to Pages](https://github.com/t-eade/t-eade.github.io/actions/workflows/jekyll.yml/badge.svg)](https://github.com/t-eade/t-eade.github.io/actions/workflows/jekyll.yml)
[![Licence: CC BY 4.0](https://img.shields.io/badge/licence-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

A public notebook of my study of algebra, geometry and category theory: notes written as I work
through the textbooks, with definitions, theorems, proofs and worked exercises.

**Read it at [t-eade.github.io](https://t-eade.github.io).**

## What's in it

- **Notes**, in four collections, each a series read in order:
  - Algebra: groups, rings
  - Algebraic Geometry and Differential Geometry, both listed on the Geometry page
  - Category Theory: category theory basics
- **Blog**: dated posts, some working through textbook exercises.
- **Exercises**: every post that solves a textbook exercise.
- **Glossary**: short definitions, linked to where each term is defined; they also appear as
  tooltips in the notes.
- **Notation**: every LaTeX macro the site uses, with its meaning.
- **References**: the books cited, with links.
- **Tags**: posts grouped by topic.

The menu keeps to the three collections, the Blog and a Reference page, which gathers Glossary,
Notation, References and Tags. About, Exercises and the reference pages are also linked in the footer.

Each note shows a status (stub, in progress or complete) and a list of recent changes.

## Built with

| | Version |
|---|---|
| [Jekyll](https://jekyllrb.com/) with kramdown (GitHub-flavoured Markdown) | 4.4.1, kramdown 2.6.1 |
| [Minimal Mistakes](https://mmistakes.github.io/minimal-mistakes/) theme, dark skin | 4.28.1 |
| [MathJax](https://www.mathjax.org/) (CHTML, Euler font), from jsDelivr | 4.1.3 |
| [html-proofer](https://github.com/gjtorikian/html-proofer), for link and image checks | 5.2.3 |
| [Ferrum](https://github.com/rubycdp/ferrum), for the browser check (headless Chrome or Edge) | 1.0.0 |
| GitHub Actions and GitHub Pages | |
| Diagrams: TikZ, compiled with `latex` and converted to SVG with `dvisvgm` | |

## Repository layout

```
_groups/, _rings/, _category-theory/,        notes (one collection each); the algebra ones
_algebraic-geometry/, _differential-geometry/  are listed on /algebra/ (algebra.md), the geometry
                                              ones on /geometry/ (geometry.md)
_posts/                  blog posts (YYYY-MM-DD-slug.md)
_data/                   glossary, notation (also defines the MathJax macros), references, navigation
                         (the menu, the Reference page's cards and the footer links)
_includes/, _layouts/    citations, glossary terms, status badges, recent changes, the note pager
_plugins/build_error.rb  stops the build on invalid front matter or an unknown glossary key
_scripts/                new.rb (starts a note, post or collection), browser_check.rb (the browser check)
assets/css/custom.css    box styles, numbering and every colour
assets/js/site.js        tooltips, collapsible proofs, equation references
assets/diagrams/         TikZ sources and their SVGs
docs/user-guide/         the author's guide (LaTeX source and PDF)
Rakefile                 link checks, the guide build, the preview card and the favicon
_config.yml              site settings
```

## Running locally

You need Ruby (CI uses 4.0) and Bundler.

```sh
bundle install
bundle exec jekyll serve      # http://127.0.0.1:4000/, rebuilds on save
bundle exec jekyll build      # build into _site/ without serving
bundle exec rake proof        # production build, check every internal link, #anchor and image,
                              # then open every page in a headless browser (see below)
```

The browser check (`rake proof:browser` on its own) catches what only shows once MathJax and the
scripts have run: MathJax errors, unknown macros, (???) from `\eqref`, maths left as plain text and
script errors. It uses Chrome, or Edge on Windows without Chrome (set `BROWSER_PATH` to choose), and
needs the network for MathJax.

On Windows, html-proofer needs libcurl. Install it once from an administrator terminal:

```sh
ridk exec pacman -S --needed mingw-w64-ucrt-x86_64-curl
```

## Deployment

Every push to `main` runs [the deploy workflow](.github/workflows/jekyll.yml): it builds the site,
checks every internal link, anchor and image with `rake proof:internal`, opens every page in headless
Chrome with `rake proof:browser`, and deploys to GitHub Pages only if both checks pass. A [separate workflow](.github/workflows/external-links.yml) checks external
links every Monday, so a site that's down elsewhere never blocks a deploy.

## Writing content

Notes and posts are Markdown with LaTeX maths, plus HTML boxes for definitions, theorems and proofs.
Liquid includes handle citations and glossary terms. Everything is covered, with tested examples, in
the [user guide (PDF)](docs/user-guide/user-guide.pdf); its source is in
[docs/user-guide/](docs/user-guide/). Rebuild it with `bundle exec rake guide` (needs TeX Live with
LuaLaTeX).

The preview card for shared links is drawn in LaTeX
([assets/images/source/social-card.tex](assets/images/source/social-card.tex)). Rebuild it with
`bundle exec rake card` (needs pdflatex and Inkscape); it writes the PNG to the `og_image` path in
`_config.yml`.

The favicon, a trefoil knot, is written by a plain Ruby script
([assets/images/source/favicon.rb](assets/images/source/favicon.rb)). Rebuild the SVG and both PNGs
with `bundle exec rake favicon` (needs Inkscape).

## Licence

My notes and posts are my own work, licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Book material quoted or paraphrased here,
such as definitions and exercises, belongs to its authors and is not covered by this licence.

## Credits

- [Minimal Mistakes](https://github.com/mmistakes/minimal-mistakes) by Michael Rose and contributors,
  MIT licence.
- [MathJax](https://www.mathjax.org/), Apache 2.0 licence.
