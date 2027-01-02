---
type: item
id: anfs-nbnay
title: "Event log retention: month files archived past a window, runs/ and anfsd's records pruned (F8)"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: rainfall
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:20+08:00"}
---

# Event log retention: month files archived past a window, runs/ and anfsd's records pruned (F8)

The month files are kept forever (the permanent record), and `runs/`, `approvals/` and the
supervisor's indexes grow unbounded (review F8, still open: no prune or retention in runtime's
code). `ANFS` is a window (1 GiB, about 8 hours at 100/s), not the record.

The plan: month files archived (compressed, still readable) past a window; `runs/` and anfsd's
records pruned past theirs; both settings with documented defaults. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 2, What
bounds anfsd today).
