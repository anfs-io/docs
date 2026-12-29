---
type: item
id: anfs-rg1oy
title: "One --store flag names a store (its id, repository id or label); --repo goes"
kind: task
state: draft
unit_id: dsm
name: spring
created_at: "2026-12-29T16:49:34+08:00"
generated: {by: claude, at: "2026-12-29T16:49:34+08:00"}
---

# One --store flag names a store (its id, repository id or label); --repo goes

## Goal

One flag names a store (seaside anfs-2ie2u Q5, the person 2026-12-29): `--store <store>` on every tool (wim, dsm, vrm, rsm and the rest), taking any of a store's names: its store id (`.anfs/id`), its wsm repository id (`anfs/docs`), its label. The store engine resolves all three (`REF_BYID`, refs.sh).

## Scope

1. `--repo` goes from every tool that has it, with its help, completions, tests and the RPC methods' params (`repo:` becomes `store:`); no alias.
2. `--space` stays: it names a space, and its store is meant.
3. The SDK (flicker) passes `store:` the store id on every call; the spike's `Store` model holds only it.
4. The skills (dsm, wim, agm), the docs and the glossaries on the one flag.
