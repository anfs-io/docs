---
type: item
id: anfs-n6t6q
title: "Audit: an off-host, append-only copy of each host's event log; a rewritten month file detected"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [fleet, security]
name: yogurt
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:21+08:00"}
---

# Audit: an off-host, append-only copy of each host's event log; a rewritten month file detected

The person's user can rewrite any month file (the shipper reads a shorter file again from its
start), and no copy leaves the host except the hub's 90-day window of shared spaces.

The plan: an off-host, append-only copy of each host's event log (shipped as it is written), and
a check that a month file was not rewritten (a running hash per file, compared with the copy).
From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 3, Audit).
