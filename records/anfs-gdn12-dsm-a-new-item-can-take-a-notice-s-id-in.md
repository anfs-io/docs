---
type: item
id: anfs-gdn12
title: "dsm: a new item can take a notice's id in a store that is also the register (anfs/docs)"
kind: bug
state: done
unit_id: 1y234rcrkc
created_at: "2026-12-24T05:40:29+08:00"
closed_at: "2026-12-24T05:57:56+08:00"
generated: {by: claude-code, at: "2026-12-24T05:40:06+08:00"}
---

# dsm: a new item can take a notice's id in a store that is also the register (anfs/docs)

## Spec

Finding 3 of the dsm audit ([anfs-2qwi5](anfs-2qwi5-dsm-audit-what-to-delete-merge-or-split.md)):
`_fmt_new_id` did not look in `notices/`, so in anfs/docs (a docs store and the register both) a
new item could take a notice's id, and a reference to the notice then opened the item. The two
id makers also sized ids differently.

When dsm makes an item's or a notice's id, it shall make neither an existing item's nor a
notice's id: one `_fmt_new_id [prefix]` checks `items/`, `notices/` and `MIGRATION.md`, sized by
items and notices together; `notice post` calls it with the register's prefix.

## Log

### 2026-12-24

- state: draft → done (claude-code): merged in kernel 6026949d
