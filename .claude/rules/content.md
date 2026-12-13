---
paths:
  - "_groups/**"
  - "_rings/**"
  - "_algebraic-geometry/**"
  - "_differential-geometry/**"
  - "_category-theory/**"
  - "_posts/**"
  - "_drafts/**"
  - "_pages/**"
  - "/*.md"
---

# Writing notes, posts and pages

To start a note, post or collection, run `ruby _scripts/new.rb` (see `--help`) instead of writing front matter by
hand; then replace every `PLACEHOLDER:`, which production builds reject.

The user guide (`docs/user-guide/user-guide.pdf`) has every feature with tested examples and the real
error messages. This file is what's needed to write correctly.

## Front matter

A note:

```yaml
---
title: Ring Basics
permalink: /algebra/rings/ring-basics/
excerpt: "One plain-text sentence, no $...$ maths."
status: stub                   # stub | in-progress | complete
last_modified_at: YYYY-MM-DD   # update whenever the page changes
changes:                       # optional, newest first
  - date: YYYY-MM-DD
    note: Added the first isomorphism theorem
order: 2                       # unique within the collection
toc: true                      # only once the page has a ## heading
toc_sticky: true
---
```

- The `_config.yml` defaults set `layout: content` for every collection and for posts; don't add
  `note` or `post` layouts. Collection index pages (`algebra.md` …) use `layout: collection`.
- **Summary:** every note needs an `excerpt:`; every post and page a `description:`. Plain text based
  on what the page says. Without one, notes and posts use their first paragraph and other pages the
  site description.
- **`toc`:** set `toc: true` and `toc_sticky: true` only once the page has a `##` heading. With none,
  the theme shows an empty "On this page" box and its scroll-spy throws a script error, which the
  proof's browser check reports.
- **`order`:** keep it unique: two notes with the same `order` give the pager an arbitrary order, with
  no warning.
- **Posts:** file `_posts/YYYY-MM-DD-slug.md`; a future date means the post isn't built at all.
  The URL is `/blog/YEAR/MONTH/SLUG/`. Don't use `categories:` (it stops the build); group posts with
  tags. When a page or post moves, add `redirect_from:` with its old URL. Posts get no `status` by
  default. Don't put a footnote in a post's first paragraph: it becomes the excerpt in listings.
- **Tags** are for posts only (a tag on a note fails the proof), lowercase and hyphenated. Tag a post
  `exercises` if it works through a textbook exercise: `/exercises/` lists posts by that tag.
- **`mathjax: false`** is set on pages with no maths (home, About, Blog, Reference, index pages, Tags,
  404…). Delete the line if the page gains maths.
- **Home page** (`index.md`): only the welcome is typed; the rest comes from `_includes/home/`.
  `start_here:` is the permalink of the "Start here" card (one that matches no page stops the build;
  delete the field for no card). Cards take each section page's `title:` and `description:`, so keep
  those accurate. "Recently updated" lists notes and posts by `last_modified_at` (a post without one by
  its date) and leaves out a note without it. "Currently reading" is the sources with `reading: true` in
  `_data/references.yml`, in that file's order.
- **New top-level page:** link it from `_data/navigation.yml` (the menu, the Reference page or the
  footer: see the data-files rule), so no page is reachable only by its URL.
- Quote a value containing a colon and indent with spaces: a front matter YAML error doesn't stop the
  build (it prints `Error: YAML Exception…` and builds the page without its front matter).

## Status and changes

- `status:` shows a badge under the title and in every list. `stub` is a placeholder or list of
  topics; `in-progress` is readable but has planned or commented-out sections; `complete` is finished.
  Any other value (case aside) stops the build with `Unknown status "<value>" in <page>`.
- `changes:` shows as "Recent changes" at the end (latest three, the rest collapsed). Record only real
  content changes a reader would care about. Each needs `date` and `note`, and `last_modified_at` must
  be at least the newest change's date (a post's date if it has none), or the build stops.

## Boxes

```html
<div class="definition" id="def-category" data-title="Category" markdown="1">

Content, with blank lines after the opening tag and before the closing tag.

</div>
```

- `theorem`, `proposition`, `lemma`, `corollary`, `definition`, `example` share one counter;
  `exercise` has its own; `remark` is unnumbered with no heading. Numbers are section.number by `##`.
- Always add `markdown="1"`. `data-title` is optional (ignored on exercises).
- Ids: `def-`, `ex-`, `exr-`, `sol-`, `thm-`, `prop-`, `lem-`, `cor-`. Link with
  `[text](#def-category)`, or `/path/#id` on another page. For a definition in running text, put
  `<span id="def-..."></span>` at the start of its paragraph.
- A `$$` display that ends a box needs the blank line before `</div>`, or it renders inline.
- Proofs: `<details class="proof" open markdown="1">` then `<summary>Proof</summary>`, a blank line,
  the proof, a blank line, `</details>`. Keep `open` for short proofs, delete it for long ones. Don't
  write "Proof" or ∎ in the text. The old `<div class="proof" markdown="1">` still works (always open).
- Solutions go inside the exercise: `<details class="solution" id="sol-..." markdown="1">` with
  `<summary>Solution</summary>`.

## Maths

- `$...$` inline; `$$...$$` on lines of their own with a blank line before and after; multi-line
  displays use `\begin{split} ... \end{split}` inside `$$`.
- Don't use `\(...\)` or `\[...\]`: the MathJax config lists them, but kramdown removes the
  backslashes, so they reach the page as plain text in brackets.
- Kramdown and Liquid process inline maths first. In `$...$` write `\\{ \\}` for braces (or use inline
  `$$\{…\}$$`), `\ast` not `*`, `\lvert x\rvert` / `\lVert v\rVert` not `|`, `{ {k} }` not `{{k}}`.
  Write a literal dollar as `\\$`. Display `$$` blocks are safe.

### Numbered equations

Always wrap the environment in `$$ … $$` (on its own, kramdown mangles `\\` and `equation*`):

```
$$
\begin{equation}
(h\circ(g\circ f))(x)=((h\circ g)\circ f)(x).
\label{eq:assoc-set}
\end{equation}
$$

Associativity is inherited from composition of functions $\eqref{eq:assoc-set}$.
```

- Numbered: `equation`, `align`, `gather` (rows without `\nonumber`). Unnumbered: `equation*`,
  `align*`, `split`, plain `$$`; `\tag{…}` sets a manual tag.
- Labels: `eq:` prefix, lowercase and hyphenated. Numbers are (section.n), restarting at each `##`;
  (0.n) before the first `##`.
- `\eqref` finds labels on the same page only; elsewhere it shows (???). Link to the box or section
  instead, never to `#mjx-eqn:…` (the proof fails: MathJax creates that id in the browser). The
  proof's browser check reports an undefined label: `\eqref shows (???) …, label not on this page`.

## Footnotes

`text.[^short-name]` in the sentence and `[^short-name]: The note, maths allowed.` on its own line after
the paragraph or box. Use descriptive names, not numbers.

## Citations and glossary terms

Keep these inline, on one line inside the sentence:

- `{% include cite.html key="aluffi" loc="Exercise III.2.3" %}` gives (Aluffi 2009, Exercise III.2.3);
  `loc` is optional.
- `{% include cite.html key="vakil" style="title" %}` gives the linked italic title.
- `{% include cite.html key="riehl" text="Riehl's book" %}` uses my wording (`loc` works too).
- `{% include term.html key="isomorphism" text="isomorphisms" %}` marks a glossary term (`text`
  optional).
- An unknown cite key fails the proof (`#ref-unknown-…`). An unknown glossary key stops the build
  (`Unknown glossary key "..." in <page>`), even inside an HTML comment. New sources and terms go in
  `_data/` (see the data-files rule).
- Notes and posts end with an automatic References section listing the sources they cite.

## Diagrams

```html
<figure class="diagram-figure">
<img
src="{{ '/assets/diagrams/svg/posts/name.svg' | relative_url }}"
alt="Plain description of the diagram."
class="diagram-medium">
</figure>
```

Sizes: `diagram-small`, `diagram-medium`, `diagram-large`, `diagram-full`. Always write `alt` (the
proof fails without it), and use `relative_url` for every internal asset link.
