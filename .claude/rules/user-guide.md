---
paths:
  - "docs/user-guide/**"
---

# The user guide

- LaTeX in `docs/user-guide/`: `user-guide.tex` inputs the files in `parts/`; code examples are
  `examples/*` (included with `\example{lexer}{file}`), screenshots `images/*.png`. `bundle exec rake
  guide` runs latexmk (LuaLaTeX, minted) and rebuilds `user-guide.pdf`, which is committed.
- **Document what the code does**, not what CLAUDE.md or a plan says. Where they disagree, follow the
  code and update the appendix "Where CLAUDE.md and the code disagree".
- **Test every example:** build it on a copy of the site outside the repo (not a test page in the
  repo), run `bundle exec rake proof` there, and inspect the HTML. Trigger each documented error and
  quote the real message, shortening long paths to `<site>`.
- After rebuilding, check the log for undefined references and overfull boxes, and look at changed
  pages (for example `mutool draw`).
- `\Verb|…|` (fvextra) works in table cells but not in captions or section titles. `\output` is a TeX
  primitive, so the error-output environment is `errout`.
