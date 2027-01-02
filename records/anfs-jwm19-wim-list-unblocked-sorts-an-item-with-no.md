---
type: item
id: anfs-jwm19
title: "wim list --unblocked sorts an item with no priority before P0 (the recommended item too)"
kind: bug
state: draft
unit_id: 8mw2aomzbf
needs: person
name: doctor
created_at: "2026-12-30T06:56:45+08:00"
generated: {by: claude, at: "2026-12-30T06:56:46+08:00"}
---

# wim list --unblocked sorts an item with no priority before P0 (the recommended item too)

`wim list --unblocked` sorts by `priority,-unblocks_count,created_at` (items.sh's
`_WIM_UNBLOCKED_SORT`, through `sort -V`), and an empty value sorts first ascending: an item
with no priority comes before a P0. On this store (2026-12-30) the first five are all
`priority: null`. elk's (anfs-m8uj0) Q3 reads "by priority, then unblocks, then oldest", and
the recommended item of `wim graph show` (dill's phase 1, which follows the list's order so the
two agree) inherits it.

**Needs the person:** whether an item with no priority ranks after P4 (the fix: none last in the
list's sort and in graph.sh's `_gr_sort_sql`, both tested), or before P0 as now.
