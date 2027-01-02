---
type: item
id: anfs-wh6md
title: "Seaside Step A: wim associations from Quire schema (lint, external_blocked_by, filters)"
kind: task
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-akuyt, anfs-vpwr0, anfs-rg1oy]
name: cabbage
created_at: "2026-12-29T18:57:33+08:00"
generated: {by: claude, at: "2026-12-29T18:57:34+08:00"}
---

# Seaside Step A: wim associations from Quire schema (lint, external_blocked_by, filters)

## Goal

Seaside (anfs-2ie2u) Step A, after optic (anfs-akuyt) and hearth (anfs-vpwr0): wim's associations come from Quire's schema.

## Scope

1. The store engine's links are derived from `x-quire-association` in Quire's schema (seaside Q1); `links:` leaves wim's package.yml (hearth Q3's answer decides whether here or in hearth).
2. wim's lint over every declared association (each id resolves in its store; an external one warns when its store is not reachable, FORMAT 2.11).
3. The external field `external_blocked_by` (seaside Q13): its writes and its display.
4. The list filters for each association and inverse (`--epic`, `--blocks`, `--blocked-by`).
5. `--store` taking a store id is anfs-rg1oy's (done before this).

Tested with bats. No alias, no shim.
