---
type: item
id: anfs-0l2b
title: "anfs report's file backend writes an item (kind bug), not a BACKLOG.md entry"
kind: idea
state: draft
unit: report
created: 2026-12-15
generated: {by: claude-code, at: "2026-12-15T19:36:48+08:00"}
---

# anfs report's file backend writes an item (kind bug), not a BACKLOG.md entry

`anfs report`'s file backend (`ANFS_REPORT_TO`) appends to a file such as BACKLOG.md. In chorus format 2 it should write `items/<id>-<slug>.md` (`kind: bug`, `report: r-...`) instead. The code is core's.
