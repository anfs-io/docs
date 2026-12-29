---
type: item
id: anfs-1ny19
title: "The hub moves without re-joins: a join names the hub's role, and the hub on an always-on host"
kind: plan
state: draft
unit_id: remote-agents
tags: [fleet]
name: holly
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:18+08:00"}
---

# The hub moves without re-joins: a join names the hub's role, and the hub on an always-on host

A hub is one nats-server and one anfsd on mbp2, a laptop; a join names its hub by host name (dvm),
so moving the hub means a new join for every leaf. While it is down the shared view,
notifications (anfs-wliw) and the hub's word of leaves' approvals (anfs-9i7j) are lost.

The plan: a join names the hub's role (`tag:bus-hub`, a DNS name), so the hub moves by one
change; the hub moved to an always-on host (Sapphire, anfs-ceeb Needs the person 2); a 3-server
cluster only when an organisation needs it. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 4, HA).
