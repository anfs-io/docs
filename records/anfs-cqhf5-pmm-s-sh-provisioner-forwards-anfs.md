---
type: item
id: anfs-cqhf5
title: "pmm's sh provisioner forwards ANFS_MACHINE_*, not the renamed ANFS_PMM_MACHINE_*"
kind: bug
state: done
unit_id: 2fsc6hvq0z
name: pillow
created_at: "2026-12-30T02:20:10+08:00"
closed_at: "2026-12-30T02:50:03+08:00"
generated: {by: claude, at: "2026-12-30T02:20:11+08:00"}
---

# pmm's sh provisioner forwards ANFS_MACHINE_*, not the renamed ANFS_PMM_MACHINE_*

Report f770e4b7 from rws/technical (2026-12-29T18:19Z, pmm 0.52.0 and main): a machine's sh step never sees ANFS_PMM_MACHINE_NAME or ANFS_PMM_MACHINE_SOURCE: provision.sh sets them, but provisioners/sh forwards `compgen -v ANFS_MACHINE_` (the names before pug's rename, anfs-5q0ek, kernel 40061af3), so a step using them stops with 'unbound variable' (images/proxmox/README.md's node.sh among them). rws works around it with the machine's environment:. The class: any prefix match or list of names the rename left on the old names.

## Log

### 2026-12-30

- state: draft → done (claude): fixed by f770e4b7, b48d4d7e
- fixed: job arrow-fix, kernel b48d4d7e (provisioners/sh forwards ANFS_PMM_MACHINE_*; pmm's test fixtures on the new names), merged ff-only; the new provision.bats test passes, the changed set 331 passed, 13 failed (each failing on main too).
