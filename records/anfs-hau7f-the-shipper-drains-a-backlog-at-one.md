---
type: item
id: anfs-hau7f
title: "The shipper drains a backlog at one scope's rate: batches taken fairly across scopes"
kind: bug
state: draft
unit_id: 4oxn1ouk65
name: frontier
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:19+08:00"}
---

# The shipper drains a backlog at one scope's rate: batches taken fairly across scopes

The shipper's `collect` fills each 256-line batch from the first file with a backlog, so the
per-scope token buckets never run side by side: a backlog drains at one scope's rate. Measured:
20,000 events across 10 scopes took 100 s at the defaults (every scope's burst once, then 100/s
for the whole host). Review F8's "a flooding scope stalls shipping for all scopes" holds.

The fix: batches taken fairly across the scopes with a backlog (round robin), each scope at its
own rate. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 2, Measured).
