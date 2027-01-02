---
type: item
id: anfs-y2mkd
title: "wim list --at a revision before a store's FORMAT 3 commit reads its old names through names3.tsv"
kind: bug
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-gzh5w]
name: sickle
created_at: "2026-12-29T13:27:37+08:00"
generated: {by: claude, at: "2026-12-29T13:27:28+08:00"}
---

# wim list --at a revision before a store's FORMAT 3 commit reads its old names through names3.tsv

## Spec

`wim list --at <rev>` and `wim unit list --at <rev>` read the items and units as a past commit held
them, from its files. Since a store's FORMAT 3 commit (`dsm migrate --to 3`, acorn anfs-gzh5w),
a revision before it holds the old names (`unit:`, `after:`, `alias:`, `created:`): read at such a
revision, an item shows no unit, no after_ids and no name. Read those revisions through
`format/names3.tsv`, the one name map (acorn Q12), as the history indexer will for
`record_changes` (elk, anfs-m8uj0 step 3), one reader for both. Test: a store migrated in its
fixture, `--at` the commit before the migration, the unit and after_ids shown.
