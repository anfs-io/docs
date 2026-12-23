---
type: item
id: anfs-6o1zb
title: "report.created carries its item, and a report filed in no space reaches the owning space"
kind: task
state: draft
unit: report
after: [anfs-k3ehi]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:09+08:00"}
---

# report.created carries its item, and a report filed in no space reaches the owning space

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 10 and the migration's step 11.3, following the person's
Decided of 2026-12-24 (recommendations 1-12 taken; messages the direction for reports).

What: `report.created` carries `item` when the report is an item, so the coordinator woken by it
reads the item. The routing half (this Mac's `ANFS_REPORT_TO`, or a report routed to the space
that owns its package) is superseded by the messages item (addressed messages, routed by
package): only what the coordinator needs until that lands is done here.

Why: the coordinator is woken by the report and needs its item to work on it.
