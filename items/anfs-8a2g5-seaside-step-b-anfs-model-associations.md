---
type: item
id: anfs-8a2g5
title: "Seaside Step B: anfs-model associations on the quire-record seam"
kind: task
state: draft
unit_id: ui
blocked_by_ids: [anfs-ts6zw, anfs-wh6md]
name: robin
created_at: "2026-12-29T18:57:54+08:00"
generated: {by: claude, at: "2026-12-29T18:57:55+08:00"}
---

# Seaside Step B: anfs-model associations on the quire-record seam

## Goal

Seaside (anfs-2ie2u) Step B, after flicker (anfs-ts6zw) and Step A: anfs-model's associations, on the adapter seam that becomes quire-record.

## Scope

Every seaside Decided line of 2026-12-29, as the quire-orm spike (sdk branch quire-orm) shows them:
1. The models built from Quire's schema at load (hearth's Q1 decides how the schema reaches them), an extension file reopening a built class, `quire models dump`.
2. belongs_to and has many by ids, their inverses, the macro from the field's shape; the `Store` model at the top.
3. External associations as GlobalID (the globalid gem), resolved through `Store`; `StoreNotReachable` beside `RecordNotFound`.
4. Lazy loading, `preload` only; `strict_loading` with Rails' names; an association never writes the other end; `update`, `update!`, `reflect_on_all_associations`.
5. The adapter seam with the RPC adapter only (Q10).
6. Missing today: a `wim unit show` the models can call for `item.unit` (found by seaside step 2's agent): add it, or say which read serves it.

Minitest against `Transport::Fake`.
