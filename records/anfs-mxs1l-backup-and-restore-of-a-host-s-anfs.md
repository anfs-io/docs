---
type: item
id: anfs-mxs1l
title: "Backup and restore of a host's anfs state: the log, anfsd's records, the bus's users; a drill"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [fleet]
name: signpost
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:17+08:00"}
---

# Backup and restore of a host's anfs state: the log, anfsd's records, the bus's users; a drill

The files are the record and `ANFS` can be refilled from them, but the rest of a host's state has
no backup: anfsd's cursors, `runs/`, `approvals/`, `policy/<space id>.json`, the schedule's and
hooks' records, NATS's `users/`, the host's bus seed (lost: a new join). No command backs them
up, nothing restores them, no drill exists.

The plan: a backup and a restore command for a host's anfs state, what each piece is for and
whether it can be remade, and a drill that restores a host and checks its bus. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section
4, Backup and restore).
