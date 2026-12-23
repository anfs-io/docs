---
type: item
id: anfs-zf3vi
title: "anfs bug __sink commits what it renders (commit.sh), so anfsd's report sink only delivers"
kind: task
state: draft
unit: report
after: [anfs-k3ehi]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:08+08:00"}
---

# anfs bug __sink commits what it renders (commit.sh), so anfsd's report sink only delivers

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 6 (the sink's half) and the migration's step 11.3,
following the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: `anfs bug __sink` commits the report it renders (core's commit.sh), so anfsd's report sink
only delivers the event to the command; then the sink moves onto the handler contract.

Why: anfsd keeps a job only when it moves an event or calls a declared command.
