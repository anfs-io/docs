---
type: item
id: anfs-o3ny7
title: "The store engine's write boundary: wim hands it values, not text (write.sh's writer goes)"
kind: task
state: ready
unit: dsm
after: [anfs-ucbxp]
alias: [zinc]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:20:23+08:00"}
---

# The store engine's write boundary: wim hands it values, not text (write.sh's writer goes)

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the fourth of its nine, in order.

## Spec

The store engine behind one write boundary, written to as values, not text (pasture Q12, Q18;
river Q17, trowel Q8).

- **Values, not text** (Q18): wim hands the store engine the fields and the body it changed, and
  the engine writes the front matter and the file (its key order, its quoting). wim's `write.sh`
  copy of the front-matter writer (`wim/lib/wim/write.sh:6-17`, the `## Log` built as text too)
  goes; `dsm record update --from -` with a whole file stops being wim's way in.
- **One write boundary** (Q12): every write of a record goes through the engine's record commands,
  so a service (dsmd, an idea, not designed) could take that boundary over later with nothing above
  it changed.
- Quire decides the value, the store engine the bytes (Q5); the engine's enum check knows a value
  is declared, never what it means.

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.
