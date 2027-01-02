---
type: item
id: anfs-fpf99
title: "dsm's blocked lint reads words in a linked item's slug as ids"
kind: bug
state: draft
unit_id: 1y234rcrkc
name: iris
created_at: "2026-12-28T17:37:12+08:00"
generated: {by: claude-code, at: "2026-12-28T17:37:04+08:00"}
---

# dsm's blocked lint reads words in a linked item's slug as ids

## Spec

The `blocked` lint reads ids out of a Markdown link's target. In an item's body, a link to
`anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md` is read as the ids `and-what` and
`it-means` (found 2026-12-28 by the agent consolidating pasture; it wrote plain text in crag,
anfs-e1zqi, to get past it).

- A link's target is a path, not text: the lint takes an id only from its leading
  `<prefix>-<id>` (the store engine's id grammar, pasture Q8), never from words inside a slug.
