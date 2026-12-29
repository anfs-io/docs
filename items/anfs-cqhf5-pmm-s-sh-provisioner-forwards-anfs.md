---
type: item
id: anfs-cqhf5
title: "pmm's sh provisioner forwards ANFS_MACHINE_*, not the renamed ANFS_PMM_MACHINE_*"
kind: bug
state: draft
unit_id: pcm
name: arrow
created_at: "2026-12-30T02:20:10+08:00"
generated: {by: claude, at: "2026-12-30T02:20:11+08:00"}
---

# pmm's sh provisioner forwards ANFS_MACHINE_*, not the renamed ANFS_PMM_MACHINE_*

Report f770e4b7 from rws/technical (2026-12-29T18:19Z, pmm 0.52.0 and main): a machine's sh step never sees ANFS_PMM_MACHINE_NAME or ANFS_PMM_MACHINE_SOURCE: provision.sh sets them, but provisioners/sh forwards `compgen -v ANFS_MACHINE_` (the names before pug's rename, anfs-5q0ek, kernel 40061af3), so a step using them stops with 'unbound variable' (images/proxmox/README.md's node.sh among them). rws works around it with the machine's environment:. The class: any prefix match or list of names the rename left on the old names.
