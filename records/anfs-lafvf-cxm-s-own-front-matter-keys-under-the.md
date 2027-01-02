---
type: item
id: anfs-lafvf
title: "cxm's own front-matter keys under the naming standard (acorn Q14)"
kind: task
state: draft
unit_id: rrj1q1u17g
blocked_by_ids: [anfs-gzh5w]
name: whisk
created_at: "2026-12-29T11:15:05+08:00"
generated: {by: claude, at: "2026-12-29T11:14:55+08:00"}
---

# cxm's own front-matter keys under the naming standard (acorn Q14)

## Spec

acorn (anfs-gzh5w) Q14, the person's decision (2026-12-29): the one naming standard (Rails conventions, OKF's fields kept: acorn's Decided line) reaches cxm's own front-matter keys, cxm's context documents: its own keys, after acorn's merge (which changes the shared keys: type, title, description, created_at, generated, item_ids) and before hearth (anfs-vpwr0). No nested maps of our own (Q6: e.g. `window: {from, to}` flattened); the tool's writer, reader and tests changed together, the store's existing files rewritten by the same migration mechanism (acorn's `dsm migrate --to 3` map, or a step of its own). No compatibility reads (nothing is in production).
