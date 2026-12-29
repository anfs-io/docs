---
type: item
id: anfs-1o1r
title: "Zero to hero 2: backplane VM with proxy DHCP and netboot.xyz"
kind: task
state: dropped
unit_id: machine-images
blocked_by_ids: [anfs-k4dd]
tags: [deferred, zero-to-hero]
name: voyage
created_at: "2026-12-17T19:55:21+08:00"
closed_at: "2026-12-29T10:00:08+08:00"
generated: {by: claude-code, at: "2026-12-17T19:54:55+08:00"}
---

# Zero to hero 2: backplane VM with proxy DHCP and netboot.xyz

Deferred by the person, 2026-12-17: the zero-to-hero boot (bare metal: no OS, discover, power,
PXE, unattended install, enroll, cluster) waits until the production cluster track (anfs-k1ur)
is done. The plan, the order and the reasoning are anfs-3uoq; this is one of its steps. Prior
art: `~/spaces/core/docs/units/metal.md` (netboot artifacts, `boot: network`, backplane
serving, rehearsal).

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-vvs7 (the person, 2026-12-29: RWS manages the PXE work on its own board); closed here as moved.
