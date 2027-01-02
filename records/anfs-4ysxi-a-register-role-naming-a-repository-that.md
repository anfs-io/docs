---
type: item
id: anfs-4ysxi
title: "dsm: a register that is only a register (notices, no items) is a store"
kind: idea
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T19:37:11+08:00"
closed_at: "2026-12-20T09:04:16+08:00"
generated: {by: claude-code, at: "2026-12-19T19:36:29+08:00"}
---

# dsm: a register that is only a register (notices, no items) is a store
Rewritten 2026-12-20 for anfs-hgiui. Today chorus reads a `role: register` repository only when it
is also a docs store (a `chorus.yml` with a prefix, an `.anfs/id`), and refuses otherwise. With
the split, a space names its stores in `space.yml`'s `stores:` (`docs:`, `register:`, read by dsm,
anfs-pvkbg), and `chorus.yml` goes (`.anfs/store.yml`). So: dsm takes the repository
`stores.register` names as a store when it has `.anfs/id`, `.anfs/store.yml` and `notices/`,
with no items or units needed; its lint checks only what a register holds. Part of anfs-hgiui.

## Log

### 2026-12-20

- state: draft → done (human:robertroach)
