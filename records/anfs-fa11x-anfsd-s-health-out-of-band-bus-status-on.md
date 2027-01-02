---
type: item
id: anfs-fa11x
title: "anfsd's health out of band: bus status on a timer, the person told when a node's bus fails"
kind: plan
state: draft
unit_id: ov6mkzcl1q
tags: [fleet]
name: teapot
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:16+08:00"}
---

# anfsd's health out of band: bus status on a timer, the person told when a node's bus fails

Nothing tells the person when anfsd, NATS, the shipper's lag or a hub's link fails: `anfs bus
status` is run by hand, anfsd exports no metrics, and the overview's rule ("Alerts about the bus
or the agents themselves go out of band to a human, never over the bus") is not built.

The plan: `anfs bus status` on a timer on every node, its failures sent out of band (an OS
notification, the phone through ntfy or the like), not over the bus; heartbeats per anfs-3cvx 10.
From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 4, Observability).
