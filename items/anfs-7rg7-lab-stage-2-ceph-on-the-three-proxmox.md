---
type: item
id: anfs-7rg7
title: "Lab stage 2: Ceph on the three Proxmox nodes (mons, OSDs, a pool, HA test)"
kind: plan
state: draft
unit_id: machine-images
blocked_by_ids: [anfs-ug4q, anfs-xd44]
tags: [deferred]
name: cashmere
created_at: "2026-12-17T19:55:34+08:00"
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

**Through cim** (the person, 2026-12-17; anfs-xd44): not by hand on the nodes. The work is a `ceph:`
in cim's cluster.yml (mons, managers, OSDs by device id, pools, the networks) and its tasks in
cim's cluster play (Ansible; check for a maintained Proxmox/Ceph collection or role before
writing tasks), with cim's tests; then `cim cluster plan/apply/verify` on the lab, and the HA
drill. The steps above are what that play must do.

Parked by the person, 2026-12-17: "ceph" in the order (TrueNAS, then Ceph, then VyOS) was meant as
corosync, the cluster's quorum layer, which rws-lab already runs on two links and cim's cluster
layer takes over (anfs-xd44: links, qdevice). Ceph waits for RWS's spec (anfs-k1ur: Ceph or the
NAS as guest storage).

## Log

### 2026-12-17

- state: ready → draft (claude-code)
