---
type: item
id: anfs-vib02
title: "donwunder33: its space and docs store (wsm new, a docs repo, dsm), after organization new"
kind: task
state: dropped
unit_id: wsm-spaces
blocked_by_ids: [anfs-fdmwe]
created_at: "2026-12-22T12:48:10+08:00"
closed_at: "2026-12-22T15:15:12+08:00"
generated: {by: claude-code, at: "2026-12-22T12:47:56+08:00"}
---

# donwunder33: its space and docs store (wsm new, a docs repo, dsm), after organization new

The person, 2026-12-22: donwunder33 needs a docs store to keep its items (anfs-hpu6f first).

1. The space: `wsm new donwunder33` (the organisation's root space, in `donwunder33/anfs/spaces/`),
   installed at `~/spaces/donwunder33`.
2. The docs repo: the person creates `donwunder33/docs` on GitHub (empty); the space's `stores:`
   names it as its docs store; `wsm install donwunder33` clones it.
3. The store itself: its `.anfs/store.yml` and id (dsm's format 2), its first units (for example
   `home`, for the home network and Home Assistant), committed.
4. Then anfs-hpu6f moves into it (`dsm promote`, or filed there anew).

Check first whether one command starts a docs store end to end (wsm, dsm); if none does, that is a
gap to file: starting a store should be one command, like `anfs organization new`.

Folded into anfs-fdmwe (2026-12-22): dsm and wsm create the space and the docs store in reply to
`organization.created`. Done when anfs-fdmwe is.

Folded into anfs-fdmwe (2026-12-22): `anfs organization new` creates the docs store through dsm's callback.

## Log

### 2026-12-22

- state: draft → dropped (claude-code)
