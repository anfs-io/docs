---
type: item
id: anfs-yyys
title: "Zero to hero 5: power emulators over pmm (Wake-on-LAN listener, Redfish)"
kind: task
state: dropped
unit_id: machine-images
blocked_by_ids: [anfs-v7oe, anfs-k4dd]
tags: [deferred, zero-to-hero]
name: cosmos
created_at: "2026-12-17T19:55:23+08:00"
closed_at: "2026-12-29T10:05:17+08:00"
generated: {by: claude-code, at: "2026-12-17T19:54:56+08:00"}
---

# Zero to hero 5: power emulators over pmm (Wake-on-LAN listener, Redfish)

Deferred by the person, 2026-12-17: the zero-to-hero boot (bare metal: no OS, discover, power,
PXE, unattended install, enroll, cluster) waits until the production cluster track (anfs-k1ur)
is done. The plan, the order and the reasoning are anfs-3uoq; this is one of its steps. Prior
art: `~/spaces/core/docs/units/metal.md` (netboot artifacts, `boot: network`, backplane
serving, rehearsal).

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-1d0u (merged) (the person, 2026-12-29: rws/technical takes over the PXE, zero-to-hero and lab work); closed here as moved.
