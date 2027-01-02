---
type: item
id: anfs-stvz8
title: "rsm's own front-matter keys under the naming standard (acorn Q14)"
kind: task
state: done
unit_id: rrj1q1u17g
blocked_by_ids: [anfs-gzh5w]
name: cowboy
created_at: "2026-12-29T11:14:30+08:00"
closed_at: "2026-12-30T08:53:31+08:00"
generated: {by: claude, at: "2026-12-29T11:14:20+08:00"}
---

# rsm's own front-matter keys under the naming standard (acorn Q14)

## Spec

acorn (anfs-gzh5w) Q14, the person's decision (2026-12-29): the one naming standard (Rails conventions, OKF's fields kept: acorn's Decided line) reaches rsm's own front-matter keys, rsm's reports: window: {from, to}, counts, scores, after acorn's merge (which changes the shared keys: type, title, description, created_at, generated, item_ids) and before hearth (anfs-vpwr0). No nested maps of our own (Q6: e.g. `window: {from, to}` flattened); the tool's writer, reader and tests changed together, the store's existing files rewritten by the same migration mechanism (acorn's `dsm migrate --to 3` map, or a step of its own). No compatibility reads (nothing is in production).

## Log

### 2026-12-30

- state: draft → done (claude)
