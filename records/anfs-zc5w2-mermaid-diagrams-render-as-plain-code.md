---
type: item
id: anfs-zc5w2
title: "Mermaid diagrams render as plain code blocks in the ui's markdown (core and chorus)"
kind: bug
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T08:04:53+08:00"
closed_at: "2026-12-19T08:04:53+08:00"
generated: {by: claude-code, at: "2026-12-19T07:33:09+08:00"}
---

# Mermaid diagrams render as plain code blocks in the ui's markdown (core and chorus)

The person (2026-12-19): mermaid diagrams show as plain code blocks on the Resource hub
(`/resources/architecture/overview`) and in chorus's `/docs` and item pages. Every ```mermaid
block in the ui's markdown (`Views::Markdown`, which chorus's plugin renders with too) should draw
as a diagram: vendored (no Node build), lazy, under the strict CSP, in the ui's theme, the source
under a note when it does not parse, on Turbo visits too.

## Log

### 2026-12-19

- state: draft → done (claude-code)
core@a526798 (core/ui 0.28.0), core@95f2167 (core/ui 0.30.1). Chorus unchanged: its pages render with core's `Views::Markdown`.

- **Vendored** mermaid 13.0.0 (MIT; npm `latest`, released 2026-12-16): `dist/mermaid.esm.min.mjs`
  and `dist/chunks/*.mjs` from the npm tarball, its sha512 integrity checked against the
  registry's, unchanged, with LICENSE and THIRD_PARTY_NOTICES, in
  `public/vendor/mermaid/13.0.0/` (3.5 MB, 266 chunks). `public/vendor/mermaid.js` re-exports it:
  the one import-map entry (Anfs::Assets maps `*.js`, not the chunks; a new version is a new
  directory). A page with a flowchart loads about 340 KB of it (25 files); a page with none, nothing.
- **Drawn** by the `diagram` Stimulus controller on `Views::Markdown`'s `.diagram` box (a dynamic
  import on the first connect), in mermaid's `dark` or `default` theme after `.dark`/`.light` on
  `<html>` or the system's, again on a toggle; `securityLevel: "strict"`. Turbo: drawn on connect;
  `turbo:before-cache` puts the source back, so a snapshot holds no SVG. A source that does not
  parse stays, under "Diagram not drawn: <the error's first line>". A wide diagram keeps 560 px
  and scrolls in its box on a phone.
- **CSP unchanged.** mermaid 13 renders without the DOM and writes no `<style>` (presentation
  attributes and custom properties); its SVG's one `style` attribute is taken off before the SVG
  joins the page and set again through CSSOM. No eval, no fetch off the origin.
- **Checked** in headless Chrome (Playwright from the npx cache, channel chrome), 1440x900 and
  390x844, light and dark: on a trial ui (the branch) a test doc with flowchart, sequence, state,
  class, ER, gantt, pie, mindmap, gitGraph (each an SVG) and a broken one (the note and its
  source); on the live ui after `pcm down ui && pcm up ui`, chorus's `/docs/CHORUS.md`,
  `AGENT-NATIVE-OVERVIEW.md`, the anfs-37q5x research doc, and the Resource hub's overview and
  signals-events-work (the docs use flowchart and sequenceDiagram only; subgraphs, classDef and
  linkStyle drew). No CSP violations (securitypolicyviolation listener), no console errors or page
  errors; `/docs` and `/resources` request nothing of mermaid; the theme toggle redraws; a Turbo
  visit and back/forward draw. Specs 316 green (core), chorus plugin 76, node tests 50, RuboCop
  clean.
- **0.30.1:** the live check caught the ui restarted (another session's merge) under a page
  mid-import: the failed import was kept as the page's, so nothing drew until a full reload. A
  failed import is now dropped, and the next connect or theme change imports again (checked with
  the chunk aborted, then let through: the note, then the diagram).
- Found on the way: anfs-mel3q (a wrapped code span starting a line with `<stack>` turns the rest
  of the overview doc into raw text).
