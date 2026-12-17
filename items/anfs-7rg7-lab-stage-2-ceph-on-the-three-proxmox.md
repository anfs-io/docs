---
type: item
id: anfs-7rg7
title: "Lab stage 2: Ceph on the three Proxmox nodes (mons, OSDs, a pool, HA test)"
kind: plan
state: ready
unit: machine-images
after: [anfs-ug4q]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T19:54:53+08:00"}
---

# Lab stage 2: Ceph on the three Proxmox nodes (mons, OSDs, a pool, HA test)

The lab's stage 2 (anfs-whxu README, "Ceph (stage 2)"), on node2: `pveceph install --repository
no-subscription` on each node, `init` (public 10.40.0.0/24, cluster 10.41.0.0/24), a mon and a
manager on each, an OSD on each `/dev/disk/by-id/virtio-osd`, one RBD pool (size 3, min 2) as
Proxmox storage. Then: a guest on it, `ha-manager add`, `pmm down -f pve2` and watch it come
back elsewhere; the pool degraded and healed. Snapshot `ceph` on each node. Memory: 7G per node
may be tight with Ceph's daemons; measure and say. Fix the README with what the run teaches, as
stage 1 did. After TrueNAS (anfs-ug4q) in the person's order; RWS's spec (anfs-k1ur) may change
the pool layout.
