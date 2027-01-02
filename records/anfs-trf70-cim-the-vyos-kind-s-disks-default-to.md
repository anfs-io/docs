---
type: item
id: anfs-trf70
title: "cim: the vyos kind's disks default to local-lvm; a ZFS node has local-zfs, and replication needs ZFS"
kind: bug
state: dropped
unit_id: mgjj62c0y0
name: sawmill
created_at: "2026-12-17T23:00:09+08:00"
closed_at: "2026-12-29T11:28:28+08:00"
generated: {by: claude-code, at: "2026-12-17T22:59:18+08:00"}
---

# cim: the vyos kind's disks default to local-lvm; a ZFS node has local-zfs, and replication needs ZFS

Found in anfs-k1ur (stack@484a0cb, cim's replication). `kinds/vyos/variables.tf` defaults
`datastore` (the router's disk and cloud-init drive) to `local-lvm`. A Proxmox node installed on
ZFS (stack's `images/proxmox`, every lab node) has `local-zfs` and no `local-lvm`, so the router's
apply fails there unless the entry names `datastore: local-zfs`; and pvesr replicates only ZFS
volumes, so a router on any other storage cannot be replicated or restarted by HA.

To decide: the default `local-zfs`, or the site's (a `storage:` fact in group_vars), and the
cloud-vm module checking that the datastore is ZFS when cluster.yml declares replication.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-a8j5 (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
