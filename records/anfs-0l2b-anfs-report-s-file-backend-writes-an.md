---
type: item
id: anfs-0l2b
title: "anfs report's file backend writes an item (kind bug), not a BACKLOG.md entry"
kind: idea
state: done
unit_id: rrj1q1u17g
created_at: "2026-12-15T19:37:20+08:00"
closed_at: "2026-12-20T09:15:09+08:00"
generated: {by: claude-code, at: "2026-12-15T19:36:48+08:00"}
---

# anfs report's file backend writes an item (kind bug), not a BACKLOG.md entry

`anfs report`'s file backend (`ANFS_REPORT_TO`) appends to a file such as BACKLOG.md. In chorus format 2 it should write `items/<id>-<slug>.md` (`kind: bug`, `report: r-...`) instead. The code is core's.

## Log

### 2026-12-20

- state: draft → done (human:robertroach)
