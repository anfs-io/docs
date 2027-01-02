---
type: item
id: anfs-9h15d
title: "Handlers on the bus: a package declares the events or clock it takes; anfsd runs its command"
kind: plan
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-591ku, anfs-cmkek, anfs-iwpr3, anfs-zf3vi, anfs-6o1zb]
name: swallow
created_at: "2026-12-24T02:38:12+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:32+08:00"}
---

# Handlers on the bus: a package declares the events or clock it takes; anfsd runs its command

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 6 and the migration's step 11.4, following the person's
Decided of 2026-12-24 (recommendations 1-12 taken).

What: one contract for what anfsd delivers to a tool. A package declares in its `meta:` the
events or the clock it takes and the command to run (`meta.schedule` extended, the event on
stdin); anfsd subscribes and calls it. The report sink (anfs-zf3vi) and the clock move onto it.

Why: anfsd keeps a job only when it holds a subscription, a listener, a timer or a process's
life, and only moves an event or calls a declared command (recommendation 1).

## Log

### 2026-12-24

- The clock's half is built in anfs-1e99h: a package's meta.schedule reaches anfsd as handler.<org>.<name> in ppm's KV bucket (anfs/anfsd's ppm callback publishes it), and anfsd asks no tool; a declared event's handler (the event on stdin) is not built yet
