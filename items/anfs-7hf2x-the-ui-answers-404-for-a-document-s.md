---
type: item
id: anfs-7hf2x
title: "The ui answers 404 for a document's images: elk's screenshots do not show"
kind: bug
state: ready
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

- An image a document links by a relative path inside its store shall be served, never a path
  outside the store.
- **The command first** (padlock Q15): no dsm command gives a file's bytes today, and the ui reads
  only JSON over RPC. So dsm gains a read of an attachment's file (its name by the REST grammar,
  anfs-gptfs): its type from its extension (png, jpg, svg, gif, webp), size-capped, base64 in
  `--json`; bats first, then the ui's route on it.
- **Its own fixture** (padlock Q15, Q19): its ui test uses a fixture image of its own, not elk's.
  elk's screenshots stay in the store until this has that fixture and dill's phase 2a is reviewed.
- **Proven** as dill's Plan says (padlock Q5 as amended).
- Part of the ui milestone, dill (anfs-l3ntf), its phase 1; started now, beside the rename job
  (padlock Q4).

## Log

### 2026-12-28

- state: draft → ready (claude-code): padlock (anfs-60e8g) Q4, Q15: dill's phase 1, now
- padlock (anfs-60e8g) applied: a dsm read of an attachment's file, type by extension, size-capped, base64 in --json, bats first, then the route, with its own fixture image (Q15); now, in dill's phase 1 (Q4); proven as dill's Plan says (Q5 amended); the screenshots stay until its fixture and 2a's review (Q19).
