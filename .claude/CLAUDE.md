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
- Cite sources by author and link the book: Aluffi (*Algebra: Chapter 0*), Vakil (*The Rising Sea*),
  Riehl (*Category Theory in Context*). Reuse the links already on the site.

## Content layout

| What | Where | Notes |
|------|-------|-------|
| Blog posts | `_posts/YYYY-MM-DD-slug.md` | `layout: posts`, `tags:`, optional `categories:` |
| Topic notes | `../_algebra`, `_geometry/`, `_category-theory/` | collections sorted by `order` |
| Top-level pages | root `*.md`, `../_pages` | collection index pages use `layout: collection` |
| Navigation | `../_data/navigation.yml` | add an entry for each new top-level page |

Front matter for a collection page:

```yaml
---
layout: single
title: Rings
permalink: /algebra/rings/
toc: true
toc_sticky: true
excerpt: "One-sentence summary."
last_modified_at: YYYY-MM-DD   # update whenever the page changes
order: 2
---
```

- Tags are lowercase and hyphenated (`ring-isomorphisms`, `category-theory`).
- Tag a post `exercises` if it works through a textbook exercise: `../exercises.md` lists posts by that tag.
- Unfinished sections stay in the file inside `<!-- ... -->` comments. Don't delete them.

## Maths

- MathJax 4 (pinned in `../_includes/head/custom.html`) with the Euler font. Use `$...$` inline and `$$...$$`
  on their own lines, with a blank line before and after.
- Use the macros defined in `../_includes/head/custom.html` instead of writing them out:
  `\cat{C}`, `\obj`, `\Mor`, `\Hom`, `\End`, `\Aut`, `\id`, `\then` (for →), `\inv` (for ^{-1}),
  `\Z`, `\R`, `\C`, `\Spec`, and so on. Add any new operator there.
- Name categories in sans-serif: `$\cat{Set}$`, `$\cat{Grp}$`.
- Multi-line displays use `\begin{split} ... \end{split}`.
- Kramdown eats some backslashes: write literal braces as `\\{ \\}`.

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

## Git

- Commit messages: one plain sentence in the past tense, sentence case, no prefix or full stop
  (for example, "Added posets as a categorical example").
- Don't commit `../_site`, `.jekyll-cache/` or LaTeX build output (`*.aux`, `*.dvi`, `*.log`).
