---
type: item
id: anfs-v7oe
title: "Zero to hero 4: cim out-of-band interface (pikvm first, no behaviour change)"
kind: task
state: dropped
unit_id: machine-images
blocked_by_ids: [anfs-k1ur]
tags: [deferred, zero-to-hero]
name: badge
created_at: "2026-12-17T19:55:23+08:00"
closed_at: "2026-12-29T10:01:00+08:00"
generated: {by: claude-code, at: "2026-12-17T19:54:56+08:00"}
---

# Zero to hero 4: cim out-of-band interface (pikvm first, no behaviour change)

Deferred by the person, 2026-12-17: the zero-to-hero boot (bare metal: no OS, discover, power,
PXE, unattended install, enroll, cluster) waits until the production cluster track (anfs-k1ur)
is done. The plan, the order and the reasoning are anfs-3uoq; this is one of its steps. Prior
art: `~/spaces/core/docs/units/metal.md` (netboot artifacts, `boot: network`, backplane
serving, rehearsal).

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-bzsr (the person, 2026-12-29: RWS manages the PXE work on its own board); closed here as moved.
