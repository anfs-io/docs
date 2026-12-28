---
type: item
id: anfs-7hf2x
title: "The ui answers 404 for a document's images: elk's screenshots do not show"
kind: bug
state: draft
unit: ui
alias: [peacock]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T17:31:28+08:00"}
---

# The ui answers 404 for a document's images: elk's screenshots do not show

## Spec

A document's images do not show in the ui. elk's write-up
(`items/anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research.md`) links 53 PNG files in the
directory beside it (`anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-01-flow.png`); the
page renders the `<img>` with that relative src, and the ui answers it 404 (found 2026-12-28, the
person and the coordinator):

    curl -s -o /dev/null -w '%{http_code}' \
      http://127.0.0.1:9292/anfs/technical/docs/items/anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-01-flow.png
    404

- An image a document links by a relative path inside its store shall be served (its type from
  its extension, png, jpg, svg, gif, webp), through dsm's commands, never a path outside the store.
- Part of the ui milestone, dill (anfs-l3ntf).
