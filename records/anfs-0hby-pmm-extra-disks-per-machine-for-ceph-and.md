---
type: item
id: anfs-0hby
title: "pmm: extra disks per machine (for Ceph and ZFS in the Proxmox lab)"
kind: task
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-17T14:05:30+08:00"
generated: {by: claude-code, at: "2026-12-17T14:05:18+08:00"}
---

# pmm: extra disks per machine (for Ceph and ZFS in the Proxmox lab)

From anfs-whxu (the Proxmox lab, decided 2026-12-17): proposed pmm addition, see that item's research file for the detail.

## Log

### 2026-12-17

Done in core@019600d (pmm 0.14.0, one commit with anfs-mh3b): `disks: [{name, size, format}]` (qcow2 default, or raw). `disk-<name>.<format>` beside disk.qcow2, made at create or at the up after it is added, attached at every up as virtio disks with the name as serial (`/dev/disk/by-id/virtio-<name>`, so names are at most 20 chars), kept across down, gone with remove, new and empty after a reset onto the build; one taken out of the definition is not attached and up says so. **In snapshots** (decided): a reset should bring back the disks the guest's state was taken with, since an OSD or a pool that disagrees with its node's root disk is broken. A qcow2 disk is a layer of the snapshot's id (`<id>+<name>.qcow2`, gone with it in snap_gc, re-pointed by snap_repath); a raw one is copied into the snapshot (a clone on APFS, btrfs, XFS). validate checks the shape, show and `--json` list them (`disks[name,size,format,file]`), tart refuses them; core AGENTS.md's "Not yet: extra disks" is gone. Tests: lab.bats and snapshot-qcow2.bats (real qemu-img). Size and format are fixed when a disk is made.
