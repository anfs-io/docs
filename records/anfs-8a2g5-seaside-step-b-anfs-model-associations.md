---
type: item
id: anfs-8a2g5
title: "Seaside Step B: anfs-model associations on the quire-record seam"
kind: task
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-ts6zw, anfs-wh6md]
name: robin
created_at: "2026-12-29T18:57:54+08:00"
closed_at: "2026-12-30T07:56:33+08:00"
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
7. `to_cli` (the person, 2026-12-29): a relation's `to_cli` gives the command line(s) it would run, ready to paste (`wim list --store <id> --state ready ... --json`), as Rails' `to_sql`; preloads included as their own lines.
8. Rails' relation, found in the spike by the person (2026-12-29): each model's relation class is a named constant (`Item::Relation`, as Rails' `Item::ActiveRecord_Relation`), and a relation delegates the model's class methods and scopes to it, scoped (`Item.ready_for_me.name` is "Item"), with `klass` and `model`.
6. Missing today: a `wim unit show` the models can call for `item.unit` (found by seaside step 2's agent): add it, or say which read serves it.

Minitest against `Transport::Fake`.

## Log

### 2026-12-30

- state: draft → done (claude): the spike tagged; keel landed its results
- the spike branch quire-orm tagged spike-quire-orm (sdk a7ce88f) and removed with its job (the person, 2026-12-30); its results landed on main in keel.
- Not closed: 1 of its commits is on sdk's spike branch quire-orm, kept unmerged by design; the person's choice is on lifeboat (anfs-sujq3, its Needs the person).
- Closed with keel (anfs-klmu0, its Q8): anfs-model's models (sdk 6f9ceca, vendored into the ui at kernel d6446001) carry the ui's items list and item page within keel's budgets (keel's log, 2026-12-30); the generated Unit model now reads its rows through wim.units.
