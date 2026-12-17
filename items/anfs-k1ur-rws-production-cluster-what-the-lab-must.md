---
type: item
id: anfs-k1ur
title: "RWS production cluster: what the lab must reach (spec, with the person)"
kind: task
state: draft
unit: machine-images
needs: person
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T19:54:53+08:00"}
---

# RWS production cluster: what the lab must reach (spec, with the person)

**Needs the person:** 

From the person, 2026-12-17: after the lab's installs (anfs-whxu stage 1, done), agents take the
node2 cluster to what RWS needs for production: TrueNAS (anfs-ug4q, with anfs-wvhe), Ceph
(anfs-7rg7), VyOS (anfs-jcqz), and the rest this item names. Then the zero-to-hero boot
(anfs-3uoq, deferred).

**Needs the person:** what "production" means for RWS's cluster, so the lab has a finish line.
Proposed list to confirm, cut or extend:

1. Nodes: 3 (quorum), HA for guests (ha-manager), fencing (watchdog).
2. Storage: Ceph RBD for guest disks (replica 3), TrueNAS NFS/iSCSI for bulk and backups; which
   is primary?
3. Backups: Proxmox Backup Server (a VM in the lab; on TrueNAS storage?), retention.
4. Network: the router (Debian 13, anfs-p6yf) as edge router and firewall; VLANs (management, corosync, Ceph public and
   cluster, guests, storage); NAT out; DNS; WireGuard or Tailscale for admin access.
5. Corosync: two links (done in the lab: ring + mgmt).
6. Access: no root passwords; keys only; the API with tokens; who/what (cim, ctm) holds them.
7. Observability: metrics to telemetry (pcm's), alerts, logs.
8. Updates: a rolling upgrade procedure, tested in the lab.
9. Tenancy: how RWS tenants (LGAT first) get guests: pools, quotas, SDN zones?
10. The proof: a scripted lab run (anfs-whxu README) that builds it all from snapshots, and a
    failure drill (a node down, a disk out, the router down).

Prior art: `~/spaces/core/docs/units/metal.md` and `units/deploy.md` (an older outline: pcs,
pdm, a PVE host image, rehearsal in VMs).

## The person's answers, round 1 (2026-12-17)

- 1 Nodes: yes, 3 (Proxmox's minimum for quorum).
- 2 Storage: wants the detail first: Ceph against TrueNAS, performance in the lab (nested) and
  on metal. Explained in the session; still open.
- 3 Backups: Proxmox Backup Server, no evaluation needed (Proxmox's own).
- 4 Network: wants each bullet explained; still open.
- 5, 6, 9: done or settled. 10: yes.
- 7 Observability: yes, through pcm's telemetry; an agent evaluates what Proxmox publishes
  against the telemetry container (traces only today) and what it should add.
- 8 Updates: asked what is meant; explained (every layer: nodes, NAS, router, guests' images,
  firmware); still open.
