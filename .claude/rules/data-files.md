---
paths:
  - "_data/**"
---

# Data files

All four are YAML: indent with spaces. In single-quoted values write `''` for an apostrophe; a syntax
error stops the build.

## `references.yml`

- One entry per source: `key`, `author` ("Last, First"), `short` (used in citations), `title`,
  optional `short_title`, `year`, optional `series` and `edition`, `publisher`, `url`.
- Optional `reading: true` lists the source under "Currently reading" on the home page, in the order of
  this file, so move an entry up to list it first (nothing else depends on the order). Delete the line
  when I finish the book. With none set, the home page leaves that section out.
- Check the details against the publisher's or author's page, not memory.
- `/references/` lists every source; notes and posts list only those they cite.

## `glossary.yml`

- Each entry: `key` (lowercase, hyphenated, e.g. `full-subcategory`), `term` (display name, lowercase),
  `short`, `link`.
- `short` is one sentence based on the page's own definition, always in single quotes so backslashes
  stay literal. Write maths exactly as MathJax should see it: kramdown doesn't process this text, so
  `\{` stays `\{`.
- `link` is a permalink plus a box id (`/category-theory/category-theory-basics/#def-category`) or a
  `<span id>` anchor. Leave it empty if there's nothing to link to. A wrong link fails the proof on
  `/glossary/`.

## `notation.yml`

- This file generates both the MathJax macros (looped into `_includes/head/custom.html`) and the
  `/notation/` page. Never add a macro to the head include by hand.
- **A macro** is an entry with `section`, `macro`, `tex` and `meaning`. Add `example` (the usage shown,
  defaulting to `\macro`), `args: n` for macros that take arguments (a `#1` without `args` gives a red
  MathJax error), and `link` (a permalink plus a box id) when the site defines it.
- **A standing convention** with no symbol uses `convention` in place of `macro`, `tex` and `example`.
- Write `tex` with single quotes and single backslashes, as in a note (`'\operatorname{Hom}'`).
- `\inv` is `'^{-1}'`, without a backslash, on purpose: that's what the old hand-written config gave
  MathJax.
- When a note gains a box for something already here, fill in that entry's `link`.
- After changing macros, build and check in a browser that every page's maths still renders.

## `navigation.yml`

`main:` is the top menu, in order (`title`, `url`). Add an entry for each new top-level page. The
reference pages sit together: Glossary, Notation, References, then Tags.
