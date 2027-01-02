---
type: item
id: anfs-c5s5e
title: "Epic: anfs and anfs-ui from the tap, ppm restructured, a stable SDK, then the Partitia engine"
kind: plan
state: draft
unit_id: 4s0uotm6r0
tags: [opening-night]
name: atom
created_at: "2026-12-21T13:14:57+08:00"
generated: {by: claude-code, at: "2026-12-21T13:14:55+08:00"}
---
# Epic: anfs and anfs-ui from the tap, ppm restructured, a stable SDK, then the Partitia engine

**Decided:** (the person, 2026-12-21) the milestone now:

1. anfs is installed from the Homebrew tap, with `anfs-ui` (anfs-vlxf0, anfs-bj4pp).
2. The machine family and ppm are restructured out of the product (anfs-vlxf0).
3. The Ruby SDK is stable: its contract settled (anfs-73dj6's JSON-RPC proposals), a version
   check on connect, and whatever else it needs.
4. Then cnfs builds the Partitia engine on the SDK (anfs-g61vs); not before the SDK is stable.

The split runs up to its VM runs and pauses there for the person (2026-12-21).

**Decided:** (the person, 2026-12-21) Sapphire is a separate production machine: it runs only the
tap's releases (and ppm for the person's own setup), is a hub for its own VMs (LGAT, RWS), and is
not joined to this Mac's bus. Deployments are tested on this Mac in VMs that join a test hub (a
second NATS on other ports, or a VM as hub), never this Mac's live bus. Before the cut: check that
nothing on this Mac depends on events from Sapphire (it is the `cnfs` hub today).

**Decided:** (the person, 2026-12-21) the target layout, after this milestone and as a separate
step once the dust settles: this Mac runs the tap as production, as Sapphire does; development
moves into a Debian VM on this Mac; test VMs run as siblings on this Mac, started from it (an M1
Pro: no nested virtualization; the Mac travels and must hold everything needed); node2 is for
cluster testing. The document store is shared from the Mac into the dev VM, one copy for both.
Open: signing and pushing from the dev VM without a prompt every few minutes (anfs-5sio4).

## Log

### 2026-12-25

- step 4, cnfs's Partitia engine: cnfs-w3o9 in cnfs/technical's store (moved from anfs-qprbt)
