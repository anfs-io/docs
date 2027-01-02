---
type: item
id: anfs-tvex
title: "pmm snapshots on qemu as cheap as on tart"
kind: task
state: done
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# pmm snapshots on qemu as cheap as on tart

~~**pmm snapshots on qemu as cheap as on tart**~~ **Done** (pmm 0.8.0; core AGENTS.md "Snapshots
cost nothing on either backend", snapshot.sh's header): qcow2 layers, not internal snapshots
(those live in the disk a reset onto a newer build replaces). Create moves the disk to a frozen
layer and goes on over a new overlay; reset to one is a new overlay; remove drops a layer only
when nothing stands on it (no rebase, no broken chain); full-copy snapshots become layers by a
move. Tested on real qcow2 disks (`tests/snapshot-qcow2.bats`, qemu-img and qemu-io); not booted
yet: the next VM-phase run on Linux should snapshot, reset and remove on a running machine.
The ask was (the person, 2026-12-15: parity between macOS and
Linux): on tart a snapshot is a `tart clone` (APFS copy-on-write: instant, stores only changes);
on qemu it is a full copy of `disk.qcow2` (slow, the disk's full size each). Use qcow2's own
copy-on-write: a snapshot freezes the current disk as a backing file and the machine continues on
a new overlay (`qemu-img create -f qcow2 -b <frozen> -F qcow2`), reset makes a fresh overlay on the
snapshot's file; or internal snapshots (`qemu-img snapshot -c/-a`). Keep the commands and their
output as they are; `snapshot remove` must not break a chain other snapshots stand on (rebase or
refuse). Tests on Linux in a VM (the VM phase).

