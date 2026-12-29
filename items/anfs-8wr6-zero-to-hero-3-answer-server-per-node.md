---
type: item
id: anfs-8wr6
title: "Zero to hero 3: answer server, per-node installer answers by MAC"
kind: task
state: dropped
unit_id: machine-images
blocked_by_ids: [anfs-1o1r]
tags: [deferred, zero-to-hero]
name: goulash
created_at: "2026-12-17T19:55:22+08:00"
closed_at: "2026-12-29T10:00:34+08:00"
generated: {by: claude-code, at: "2026-12-17T19:54:55+08:00"}
---

# Zero to hero 3: answer server, per-node installer answers by MAC

Deferred by the person, 2026-12-17: the zero-to-hero boot (bare metal: no OS, discover, power,
PXE, unattended install, enroll, cluster) waits until the production cluster track (anfs-k1ur)
is done. The plan, the order and the reasoning are anfs-3uoq; this is one of its steps. Prior
art: `~/spaces/core/docs/units/metal.md` (netboot artifacts, `boot: network`, backplane
serving, rehearsal).

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-g3tc (the person, 2026-12-29: RWS manages the PXE work on its own board); closed here as moved.
