---
type: item
id: anfs-591ku
title: "agm work merge: fast-forward a job into its sources' main, checked, with source.updated"
kind: task
state: draft
unit: agents
after: [anfs-k3ehi]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:06+08:00"}
---

# agm work merge: fast-forward a job into its sources' main, checked, with source.updated

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 5 (§3, landing) and the migration's step 11.3, following
the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: `agm work merge <job>` fast-forwards a job's branches into its sources' main, with the
checks of anfsd's `land/perform.go` moved from Go to agm, and publishes `source.updated`. Push
stays the person's.

Why: landing is the work, not the bus's; the coordinator lands a fix with the tools.
