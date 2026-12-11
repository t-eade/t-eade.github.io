---
paths:
  - "assets/diagrams/**"
  - "assets/images/**"
---

# Diagrams and images

## Diagrams

- Source: `assets/diagrams/source/<section>/name.tex` (`<section>` is `posts`, `category-theory`, …),
  `standalone` class with `border=5pt`, `eulervm`, white strokes, accent `#4F83FF`. The source folder is
  excluded from the build.
- Compile from the source's folder into `assets/diagrams/svg/<section>/name.svg`:

  ```sh
  latex name.tex
  dvisvgm --no-fonts -o ../../svg/<section>/name.svg name.dvi
  ```

- Commit the `.tex` and the `.svg`, not the `.aux`, `.dvi`, `.log` or `.pdf`.

### dvisvgm pitfalls

- **One clip path per scope.** A nested or second `\clip` becomes a `<clipPath>` that is itself
  clipped: Edge renders it, but Inkscape drops the outer clip and MuPDF ignores clipping. Draw the
  clipped region with a single clip instead.
- **Bounding box.** dvisvgm counts everything drawn, even what a clip hides. A clipped path lying wholly
  outside the clip enlarges the SVG and leaves empty space beside the diagram: trim what's drawn.
  `\useasboundingbox` has no effect; `dvisvgm --bbox=papersize` uses TikZ's box plus the border.
- After compiling, open the SVG in a browser and check its size and clipping.

## Site images

- The favicon (a trefoil knot) and the default preview card (`og_image`, 1200×630) live in
  `assets/images/`, with their sources in `assets/images/source/`.
- The card is drawn in LaTeX (`social-card.tex`). Rebuild it with `bundle exec rake card`, which writes
  to the `og_image` path; for a new design, give the PNG a new name (platforms cache by URL) and update
  `og_image_alt`.
- The favicon is a hand-made 32×32 SVG written by a plain Ruby script (`favicon.rb`), so it stays small
  and crisp at 16 px. `bundle exec rake favicon` writes `favicon.svg` and exports `favicon-32.png` and
  `apple-touch-icon.png` (an opaque square: iOS rounds it). After a new design, bump the `?v=` query on
  the favicon links so browsers fetch it.
- Commit the `.tex` sources and the exported SVG/PNG files, not the PDFs.
- A page can use its own preview image with `header.og_image`. The favicon links are at the end of
  `_includes/head/custom.html`, outside the MathJax block.
