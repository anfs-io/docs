---
type: item
id: anfs-d3bd6
title: "The full suite after a merge: the developer package's handler on source.updated, out of anfsd"
kind: task
state: draft
unit_id: dev-source
blocked_by_ids: [anfs-9h15d]
name: trolley
created_at: "2026-12-24T02:38:12+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:32+08:00"}
---

# The full suite after a merge: the developer package's handler on source.updated, out of anfsd

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 7 (§4, `post_merge:`) and the migration's step 11.4,
following the person's Decided of 2026-12-24 (recommendations 1-12 taken; `post_merge` off,
anfs/anfs 9d771a8).

What: the full suite after a merge leaves anfsd for the developer package (anfs/dev) as a handler
on `source.updated` (the contract of anfs-9h15d); `post_merge:` becomes its key, read by the handler.

Why: running a suite is work, not delivery.
