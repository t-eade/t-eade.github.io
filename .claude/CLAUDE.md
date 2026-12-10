# Mathematical Journey: conventions

A personal Jekyll site (Minimal Mistakes theme, dark skin) for my notes on algebra, geometry, category
theory and topology. It deploys to GitHub Pages through `../.github/workflows/jekyll.yml` on every push to
`main`, so pushing publishes. Ask before pushing.

- Local preview: `bundle exec jekyll serve`
- Build check: `bundle exec jekyll build`

## Writing style

- British English (`locale: en-GB`): emphasise, organisation, colour, analyse.
- Write in the first person ("I", "we"). The tone is relaxed but the maths must be rigorous.
- Keep my voice. Fix errors and unclear wording, but don't rewrite my prose into a different style or
  add enthusiasm I didn't write.
- Italicise a term where it is defined (`*morphism*`) and book titles (`*Algebra: Chapter 0*`).
- Cite sources by author, with the citation include rather than a hand-typed link: Aluffi
  (*Algebra: Chapter 0*), Vakil (*The Rising Sea*), Riehl (*Category Theory in Context*). See Citations below.

## Content layout

| What | Where | Notes |
|------|-------|-------|
| Blog posts | `_posts/YYYY-MM-DD-slug.md` | `layout: content`, `tags:`, optional `categories:` |
| Topic notes | `../_algebra`, `_geometry/`, `_category-theory/` | collections sorted by `order` |
| Top-level pages | root `*.md`, `../_pages` | collection index pages use `layout: collection` |
| Navigation | `../_data/navigation.yml` | add an entry for each new top-level page |

Front matter for a collection page:

```yaml
---
layout: content
title: Rings
permalink: /algebra/rings/
toc: true
toc_sticky: true
excerpt: "One-sentence summary."
status: stub                   # optional: stub | in-progress | complete
last_modified_at: YYYY-MM-DD   # update whenever the page changes
changes:                       # optional, see "Status and changes"
  - date: YYYY-MM-DD
    note: Added the first isomorphism theorem
order: 2
---
```

- Tags are lowercase and hyphenated (`ring-isomorphisms`, `category-theory`).
- Tag a post `exercises` if it works through a textbook exercise: `../exercises.md` lists posts by that tag.
- Unfinished sections stay in the file inside `<!-- ... -->` comments. Don't delete them.
- Every page and post needs a one-sentence summary in its front matter, for search results and link
  previews:
  - **Pages and posts:** a `description:` line under the title.
  - **Collection notes:** an `excerpt:`, which also appears in the collection listings.
  - **Writing it:** use plain text, with no `$...$` maths, and base it on what the page actually
    says. Without one, the page falls back to the site-wide description.

### Status and changes

- **`status:`** is `stub`, `in-progress` or `complete`. It shows as a badge under the page title, and
  under the page's entry in every list (the collection index pages, tags, related posts). No field means
  no badge.
  - **Choosing:** `stub` is a placeholder or a list of topics; `in-progress` is readable but still has
    planned or commented-out sections; `complete` is finished.
  - **Posts** don't get a status by default.
  - Any other value stops the build with `Unknown status "<value>" in <page>`.
- **`changes:`** is an optional list of `date` and `note` pairs, shown as "Recent changes" at the end of
  the page. They're newest first, with the latest three shown and the rest collapsed.
  - Only record real content changes a reader would care about, not site or formatting work.
  - `last_modified_at` stays the one authoritative date (the theme shows it as "Updated:"). When you add
    a change, set `last_modified_at` to at least that date. The build stops if the newest change is later
    than `last_modified_at` (or a post's date), or if a change lacks a `date` or `note`.
- The includes are `_includes/status-badge.html` and `_includes/recent-changes.html`. Styles are in the
  "Status badges" and "Recent changes" sections of `assets/css/custom.css`.
- The build errors come from the `build_error` Liquid filter in `_plugins/build_error.rb`:
  `{{ "message" | build_error }}` stops the build with that message (shown as "Liquid Exception: …").
  Use it for any other front matter an include can't render, and name the page in the message.

## Maths

- MathJax 4 (pinned in `../_includes/head/custom.html`) with the Euler font. Use `$...$` inline and `$$...$$`
  on their own lines, with a blank line before and after.
- MathJax loads on every page by default (`mathjax: true` in the `_config.yml` defaults). Pages with no
  maths (home, About, Blog, the index pages, Tags, Categories, 404 and so on) set `mathjax: false` in
  their front matter: delete that line if the page gains maths. Notes and posts keep it on.
- Use the macros instead of writing them out:
  `\cat{C}`, `\obj`, `\Mor`, `\Hom`, `\End`, `\Aut`, `\id`, `\then` (for →), `\inv` (for ^{-1}),
  `\Z`, `\R`, `\C`, `\Spec`, and so on. The full list, with meanings, is on `/notation/`.
- Macros are defined only in `../_data/notation.yml`. That file generates both the MathJax macros
  (looped into `../_includes/head/custom.html`) and the `/notation/` page, so never add a macro to
  the head include by hand.
  - **A new macro** is an entry with `section`, `macro`, `tex` and `meaning`. Add `example` (the
    usage shown on the page, defaulting to `\macro`), `args: n` for macros that take arguments, and
    `link` (a permalink plus a box id) when the site defines it.
  - **A standing convention** with no symbol uses `convention` in place of `macro`, `tex` and `example`.
  - **Writing `tex`:** single quotes and single backslashes, as in a note (`'\operatorname{Hom}'`).
  - **After changing macros,** build and check that every page's maths still renders.
    `\inv` is `'^{-1}'`, without a backslash, on purpose: that's what the old hand-written
    config actually gave MathJax.
- When a note gains a box for something already in `notation.yml`, fill in that entry's `link`.
- Name categories in sans-serif: `$\cat{Set}$`, `$\cat{Grp}$`.
- Multi-line displays use `\begin{split} ... \end{split}`.
- Kramdown eats some backslashes: write literal braces as `\\{ \\}`.

### Numbered equations

Always wrap the environment in `$$ … $$`: on its own, kramdown mangles it (`\\` becomes `<br />`, the `*` of
`equation*` becomes italics).

```
$$
\begin{equation}
(h\circ(g\circ f))(x)=((h\circ g)\circ f)(x).
\label{eq:assoc-set}
\end{equation}
$$

Associativity is inherited from composition of functions $\eqref{eq:assoc-set}$.
```

- **Numbered:** `equation`, `align`, `gather` (each row of `align`, unless it has `\nonumber`).
- **Unnumbered:** `equation*`, `align*`, `split` and plain `$$…$$`. A `\label` there is ignored.
  `\tag{…}` sets a manual tag.
- Labels use the `eq:` prefix, lowercase and hyphenated.
- Numbers follow the `##` sections like the boxes: (2.1), (2.2), restarting at each `##`. Before the first
  `##` (and on pages with none) they're (0.1), (0.2). Equations in closed proofs are numbered in page order.
  - The section numbering is the `startup.ready` pre-filter plus `tagformat` in `../_includes/head/custom.html`.
- Clicking an `\eqref` smooth-scrolls to the equation, opens a closed proof around it and flashes it.
  That's the equation-references part of `assets/js/site.js`. Styles are under "Numbered equations" in
  `custom.css`.
- **Whenever the pinned MathJax version changes, retest equation numbering and `\eqref` in the browser.**
  The section numbering relies on MathJax internals (its tags object and startup hooks), and `site.js`
  relies on the markup MathJax generates (`mjx-container`, `data-mjx-href`, the `mjx-eqn:` ids). Check
  that a page's numbers are still (2.1), (2.2)… and that clicking an `\eqref`, and loading a page with an
  equation `#hash`, still scrolls, flashes and opens a closed proof.
- **What doesn't work:**
  - `\eqref` only finds labels on the same page. Elsewhere it shows (???): link to the box or section
    instead. A hand-typed link to `#mjx-eqn:…` on another page fails the link check, because MathJax
    creates that id in the browser.
  - The build and link check can't see an undefined label (it renders (???)), so check `\eqref`s in the
    browser.

### Footnotes

- Kramdown footnotes: `text.[^name]` in the sentence, and `[^name]: The note, maths allowed.` on its own line
  (after the paragraph or box). Use a short, descriptive name rather than a number. They're numbered in order
  and listed at the end of the page, before References.
- Styles are under "Footnotes" in `custom.css`. There's no hover preview.
- Don't put a footnote in a post's first paragraph: it becomes the excerpt shown in post listings.

## Environment boxes

Numbered boxes are styled and auto-numbered (section.number) in `../assets/css/custom.css`.
Classes: `theorem`, `proposition`, `lemma`, `corollary`, `definition`, `example`, `remark`, `proof`,
`exercise`.

```html
<div class="definition" id="def-category" data-title="Category" markdown="1">

Content, with blank lines after the opening tag and before the closing tag.

</div>
```

- Always add `markdown="1"`. `data-title` is optional and appears in brackets after the number.
- Id prefixes: `def-`, `ex-`, `exr-`, `sol-`, `thm-`, `prop-`, `lem-`, `cor-`. Cross-reference with
  `[text](#def-category)`.
- To link to a definition that sits in running text, put an empty `<span id="def-..."></span>` at the
  start of its paragraph.
- Solutions go inside the exercise as `<details class="solution" id="sol-..." markdown="1">` with a
  `<summary>Solution</summary>`.

### Proofs

Proofs are collapsible. Leave `open` in for short proofs and delete it for long ones, which then start closed:

```html
<details class="proof" open markdown="1">
<summary>Proof</summary>

The proof, in normal markdown and maths. Keep the blank lines after </summary> and before </details>.

</details>
```

- The "Proof" label, the ∎ (shown only when open), the chevron and printing all come from `custom.css`. Don't
  write "Proof" or ∎ in the text.
- The older `<div class="proof" markdown="1">` form still works and is always expanded. Convert proofs when convenient.
- Proofs are unnumbered and never affect box numbering.
- A link to an id or equation inside a closed proof opens it automatically, and printing expands every
  proof. That's the collapsible-proofs part of `assets/js/site.js`.
- Equations inside a proof can be labelled and referenced like any other (see Numbered equations): a click on
  the reference opens the proof.

### Colours

- Every colour in `custom.css` is set once, in the `:root` block under "Colours: edit here only" at the top
  of `../assets/css/custom.css`. Each box type has one accent variable (`--box-theorem` …
  `--box-solution`), used for both its left border and its background tint.
- Never write a colour as a hex or `rgba()` value in a rule: use a variable. For boxes that's
  `var(--box-…)`, including the glossary and pager purples (`var(--box-definition)`) and the link flash
  (`var(--box-flash)`).
- The other colours are under "Other colours" in `:root`:
  - `--divider` (`#51555d`): thin rules above References, footnotes and Recent changes, notation rows,
    pager borders;
  - `--text` (`#eaeaea`) and `--text-muted` (`#a8abb1`): note pager titles and labels;
  - `--caption` (`#bbbbbb`): diagram captions;
  - `--link` (`#8cd2d5`) and `--link-hover` (`#a9dddf`): the dark skin's link colours, for `\eqref`
    numbers and footnote markers;
  - `--pager-bg` (`#1f242c`): note pager cards;
  - `--gloss-tip-shadow`: the glossary tooltip's shadow.
- A new colour gets its own variable there, with a comment saying where it's used.
- Backgrounds are translucent: `color-mix(in srgb, var(--box-…) var(--box-tint), transparent)`.
  `--box-tint` (8%) sets how strong every tint is. Keep it at 25% or below so text and links
  meet WCAG AA over the page background `#252a34`.
- A new box type gets its own accent variable in `:root` and the same `color-mix` background.
- The glossary tooltip background (`--gloss-tip-bg`) stays solid, because it floats over text.

## Citations

- Sources live in `_data/references.yml`, one entry each: `key`, `author` ("Last, First"), `short` (used in
  citations), `title`, optional `short_title`, `year`, optional `series` and `edition`, `publisher`, `url`.
  Check the details against the publisher's or author's page, not memory.
- Cite inline, on one line inside the sentence:
  - `{% include cite.html key="aluffi" loc="Exercise III.2.3" %}` gives (Aluffi 2009, Exercise III.2.3).
    `loc` is optional free text.
  - `{% include cite.html key="vakil" style="title" %}` gives the linked italic title (`short_title` if set).
  - `{% include cite.html key="riehl" text="Riehl's book" %}` uses my own wording (markdown allowed);
    `loc` works here too.
- Never hand-type a book link: add the source to `references.yml` and cite it.
- Notes and posts (`layout: content`) end with an automatic "References" section listing only
  the sources they cite, and citations link to it. The `_config.yml` defaults set this layout for every
  collection and for posts, so a new collection needs a defaults entry too. On other pages, citations link
  to `/references/`, which lists every source and is in the top navigation (between Notation and Tags,
  with the other reference pages).
  - `_layouts/content.html` is a thin wrapper around the theme's `single` layout, not a copy. It also adds
    Recent changes.
- An unknown key renders "⚠ unknown source: …" and links to a missing `#ref-unknown-…` anchor. `jekyll build`
  still succeeds, but `bundle exec rake proof` (and CI) fails, naming the page.
- Styles are in the "Citations and references" section at the end of `assets/css/custom.css`.

## Glossary

- Entries live in `_data/glossary.yml` and are listed alphabetically on `/glossary/` (`glossary.md`).
  Each entry has:
  - `key`: lowercase and hyphenated, e.g. `full-subcategory`
  - `term`: the display name, in lowercase
  - `short`: one sentence, may use inline `$...$` and the MathJax macros
  - `link`: a permalink plus a box id
- Always put `short` in single quotes so backslashes stay literal (write `''` for an apostrophe).
  Write maths exactly as MathJax should see it: kramdown doesn't process this text, so `\{` stays `\{`.
- Base `short` on the page's own definition. Link to the box's id
  (`/category-theory/category-theory-basics/#def-category`), or to a `<span id>` anchor for a
  definition in running text. Leave `link` empty if there is nothing to link to.
- Mark a term in any note or post with
  `{% include term.html key="isomorphism" %}`, adding `text="isomorphisms"` to change the displayed word.
  Keep it inline, inside the sentence.
- A missing key doesn't break the build: the word shows unstyled with a
  `<!-- glossary: missing key "..." -->` comment, so grep `_site` for that after adding terms.
- The tooltip CSS (`.gloss*`) is at the end of `assets/css/custom.css`. Its script is the glossary part
  of `assets/js/site.js`.

## Diagrams

- TikZ sources go in `assets/diagrams/source/<section>/name.tex` (`standalone` class, `eulervm`, white
  strokes, accent `#4F83FF`), compiled to SVG in `assets/diagrams/svg/<section>/name.svg`. `<section>` is
  `posts`, `category-theory`, and so on. The source folder is excluded from the build.
- Embed with:

```html
<figure class="diagram-figure">
<img
src="{{ '/assets/diagrams/svg/posts/name.svg' | relative_url }}"
alt="Plain description of the diagram."
class="diagram-medium">
</figure>
```

- Size classes: `diagram-small`, `diagram-medium`, `diagram-large`, `diagram-full`. Always write `alt` text.
- Use `relative_url` for every internal asset link.

## Site metadata

- **Author, footer and dates:** set in `../_config.yml`.
  - `author` (name, bio, links) is metadata only, because `author_profile: false` hides the sidebar.
  - `footer.links` gives the footer's GitHub link; the Feed link is added by the theme.
  - `copyright` is the footer name.
  - `date_format: "%-d %B %Y"` gives British dates.
- **Licence:** my notes are CC BY 4.0, and book material belongs to its authors. That line is the
  `<p>` at the top of `../_includes/footer/custom.html`, above the `site.js` tag.
- **The repository is public:** never add an email address or other private details.
- **Images:** the favicon (Euler ∂) and the default preview card (`og_image`, 1200×630) live in
  `../assets/images/`.
  - They're drawn in LaTeX: the sources are in `../assets/images/source/`, with rebuild commands
    (pdflatex, then Inkscape) in each file's header comment.
  - Commit the `.tex` sources and the exported SVG/PNG files, not the PDFs.
  - A page can use its own preview image with `header.og_image`.
- **Favicon links:** they're at the end of `../_includes/head/custom.html`, outside the MathJax block.

## Site script

- All the site's own JavaScript is in `assets/js/site.js`: the link flash, glossary tooltips, collapsible
  proofs and equation references, each in its own commented part. Shared helpers (scrolling, opening
  proofs, flashing) are at the top.
- It's loaded by one `<script defer>` tag in `_includes/footer/custom.html`. Don't add inline scripts
  there: put new behaviour in `site.js`.
- Order matters, and the comment at the top of `site.js` explains it. Deferred scripts run after the page
  is parsed, after MathJax and the theme's `main.min.js`. Its click handlers use the capture phase so they
  run before the theme's smooth scrolling, and anything involving equations waits for
  `MathJax.startup.promise`.

## Theme overrides

The theme comes from the gem: `bundle info minimal-mistakes-jekyll --path` shows its files. Keep local
copies of theme layouts and includes to a minimum. There are two overrides:

- `_includes/post_pagination.html` replaces the theme's file of the same name (written against
  4.28.1). The theme's `single` layout renders it at the foot of every page.
  - **Collection notes:** previous/next cards by `order`, showing the note titles, with no link at
    either end of a series. Styles are in the "Note pager" section of `assets/css/custom.css`.
  - **Posts:** the theme's original markup, kept word for word. When upgrading Minimal Mistakes,
    compare that branch with the gem's new `_includes/post_pagination.html`.
- `_includes/page__meta.html` is the theme's 4.28.1 file with one added line (marked with a comment) that
  shows the status badge. The theme renders it under a note's title and under every list entry. When
  upgrading Minimal Mistakes, copy the gem's new file and add that line again.
- `_layouts/content.html` isn't an override: it's the one layout for notes and posts, a thin wrapper
  around the theme's `single` (see Citations). Don't add `note` or `post` layouts back.
- Jekyll's `page.previous` / `page.next` for collection documents follow `sort_by: order`. Keep
  `order` unique within a collection.

## User guide

- The author's guide is a PDF built from LaTeX in `docs/user-guide/` (excluded from the Jekyll build):
  `bundle exec rake guide` rebuilds `docs/user-guide/user-guide.pdf`, which is committed. Its code
  examples are the files in `docs/user-guide/examples/`, and its screenshots are in `docs/user-guide/images/`.
- **Whenever a feature is added or changed, update the user guide and rebuild the PDF.** Test any
  changed example on a copy of the site, and quote error messages from a real build.

## Git

- After content changes, run `bundle exec rake proof` before pushing. It builds the site and checks every internal
  link, `#anchor` and image, and CI runs the same check, so a failure there stops the deploy.
- Commit messages: one plain sentence in the past tense, sentence case, no prefix or full stop
  (for example, "Added posets as a categorical example").
- Don't commit `../_site`, `.jekyll-cache/` or LaTeX build output (`*.aux`, `*.dvi`, `*.log`).
