---
type: item
id: anfs-a4jut
title: "The resource hub's contents drawer: a Kindle-style ToC from core/docs' README"
kind: plan
state: draft
unit: ui
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T13:23:19+08:00"}
---

# The resource hub's contents drawer: a Kindle-style ToC from core/docs' README

The person (2026-12-19), from the Kindle web app: a button near the top of the resource hub that
reveals a table of contents, as a drawer over the page.

The list is not hard: core/docs/README.md already is the index, curated and in reading order:
its `##` sections (Architecture, Concepts, Guides, Reference) and their links. No second list to
keep.

1. `Anfs::Resources` builds the contents from README.md: sections in order, each link's title and
   page (the link text, not the file name); the pages a section's index links to (reference/README)
   one level down. Links outside the mounted docs (packages' READMEs) are shown as leaving the hub
   (or omitted: decide), never as broken. Cached by the files' mtimes.
2. Each page's own `##` headings nested under it (Kindle's "Notes 1..6"), linking to their anchors;
   the current page expanded and highlighted, the current heading tracked on scroll (Stimulus,
   IntersectionObserver).
3. The drawer: a contents button at the top of every hub page; slides over the page from the
   left with its own scroll, closes on ✕, Escape, a click outside or picking an entry; keyboard
   reachable; under the CSP (no inline script or style).
4. lint (in core's docs check, or a spec): a page in core/docs that README.md does not reach is
   reported, so the contents never silently miss one.
5. Follow the anfs-ui-page skill; specs and a headless Chrome check.
