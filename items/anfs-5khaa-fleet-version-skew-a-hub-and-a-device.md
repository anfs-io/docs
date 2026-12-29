---
type: item
id: anfs-5khaa
title: "Fleet version skew: a hub and a leaf one release apart, tested; an incompatible join refused"
kind: task
state: draft
unit_id: remote-agents
tags: [fleet]
name: drawer
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:18+08:00"}
---

# Fleet version skew: a hub and a leaf one release apart, tested; an incompatible join refused

anfs-ewjz8 decided fleet upgrades over the bus, not built. The breaking case is real: anfs-u8krt's
runbook takes joined leaves off the bus from the hub's first render with the new nats until
each leaf upgrades (accounts, `js_ack_fc_v2`). Nothing tests a hub and a leaf one release
apart, and a join does not say a version is incompatible.

The fix: a test with a hub and a leaf one release apart; a join (and the hub's view of a
leaf) that refuses an incompatible version with the upgrade to run. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 4,
Upgrades).
