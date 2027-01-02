---
type: item
id: anfs-dbsak
title: "dsm counts: an item whose needs: is a list holding person is not counted as waiting on the person"
kind: bug
state: done
unit_id: 1y234rcrkc
created_at: "2026-12-24T05:40:29+08:00"
closed_at: "2026-12-24T05:58:00+08:00"
generated: {by: claude-code, at: "2026-12-24T05:40:07+08:00"}
---

# dsm counts: an item whose needs: is a list holding person is not counted as waiting on the person

## Spec

Finding 5 of the dsm audit ([anfs-2qwi5](anfs-2qwi5-dsm-audit-what-to-delete-merge-or-split.md)):
`dsm counts` (the ui's "waiting on you") matched `needs = 'person'`. FORMAT.md 2.3 allows
`person` or a list holding it, which the index keeps space-joined, so `needs: [person,
anfs-abcd]` was not counted, while lint counts it.

When an item's `needs:` is a list holding `person`, `dsm counts` and `dsm list --needs person`
shall count and list it, from the index and from the files.

## Log

### 2026-12-24

- state: draft → done (claude-code): merged in kernel e3887d72
