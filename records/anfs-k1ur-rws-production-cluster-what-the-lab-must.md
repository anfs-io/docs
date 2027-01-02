---
type: item
id: anfs-k1ur
title: "RWS production cluster: what the lab must reach (spec, with the person)"
kind: task
state: dropped
unit_id: bfnmcr3byf
needs: person
name: waffle
created_at: "2026-12-17T19:55:46+08:00"
closed_at: "2026-12-29T10:04:01+08:00"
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

Prior art: `~/spaces/core/docs/units/metal.md` and `records/mgjj62c0y0-deploy.md` (an older outline: pcs,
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

## The person's answers, round 2 (2026-12-17)

**2 Storage: the simplest way forward in the lab; production decided when we get there.**
- Lab: **local ZFS on each node plus Proxmox storage replication** (every 1-15 min, over the
  storage network); HA restarts a guest from its last replica (minutes of writes can be lost).
  TrueNAS holds backups (PBS's datastore), ISOs, bulk and later tenant buckets. Lab numbers
  prove function (failover, migration, replication, NAS loss), never performance: every disk is
  a file on node2's one drive.
- Why not Ceph now: replica 3 on every write over the network; wants 10 GbE minimum (25
  recommended), PLP SSD/NVMe, ~1 core and 4-5 GB RAM per OSD, and 4+ nodes to self-heal (3
  can't re-replicate with one down). **Singapore's storage network is 2.5 GbE**: too slow for
  Ceph; it fits local ZFS + replication.
- Why not TrueNAS for guest disks: one box (down or updating: every guest stalls; HA is paid
  Enterprise); NFS sync writes need a PLP SLOG.
- Ceph when there are 4+ nodes and 25 GbE, or a tenant can't lose minutes (anfs-7rg7, deferred).
- **Measure, don't guess: `cim site benchmark`** (fio for disks and pools, iperf3 between nodes
  on each network), cim's own command with its own report (filed).

**4 Network: two NICs per host, no VLANs.**
- Each host has two interfaces: **compute** (management, the uplink, the guests' VXLAN underlay)
  and **storage** (storage, replication, corosync). The lab's two networks are these (mgmt =
  compute, ring = storage).
- **Corosync: link0 on storage, link1 on compute** (knet fails over; a storage burst can't take
  quorum away alone). What the lab runs today.
- **No VLANs**: RWS is a tenant in a colo and does not control the switch. Proxmox needs none:
  one bridge per NIC; guests are isolated by **SDN VXLAN zones** over the compute network (UDP
  4789 between nodes, no switch config; guest MTU 1450, or 1500 if the compute network carries
  1550). VXLAN is not encrypted: the nodes' firewall limits management ports to admin sources
  and VXLAN to the nodes.
- **DNS: a flat network per tenant, like a VPC with one subnet**: one VXLAN vnet per tenant,
  Proxmox SDN's DHCP (dnsmasq) and names `<vm>.<tenant>.internal`. No subnets for now.
- **Admin access: yes**: Tailscale for people, WireGuard between sites (sg <-> roc, PBS sync).
- **Router redundancy: a pair of the Debian 13 routers (anfs-p6yf)** sharing a virtual address
  with **VRRP** (the open standard for what Cisco calls HSRP), keepalived, already in the image;
  the two on different nodes. In a colo the provider must allow the virtual address's failover
  on the uplink (keepalived's unicast peers avoid multicast); to confirm per site.
- The switch: the colo's; nothing asked of it beyond two ports per host.

**8 Updates: yes**, every layer, cim running the rolling node updates (guests off, update,
reboot, quorum checked, next); the lab rehearses them first.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-7gk9 (the person, 2026-12-29: rws/technical takes over the PXE, zero-to-hero and lab work); closed here as moved.

### 2026-12-17

- Round 2's storage in cim 0.7.0 (stack@484a0cb, stack@10b1132; on main, not pushed). Tests:
  tests/cim.bats in cim's Linux bench 142/142 (4 skip: no venv there, anfs-gmomz); the plays'
  syntax and an end-to-end run against fake pvesh/pvesm and a fake TrueNAS by hand with
  ansible-core 2.22. Not yet run on node2.
  - **Replication and HA** are the cluster layer's: cluster.yml `replication: {schedule: "*/5",
    rate: <MB/s>, guests: [tag:cim, tag:ctm]}` and `ha: true`. **Decided:** a guest is marked by
    its tags: by default every guest cim or ctm makes (cim tags each VM `cim`), `all`, VM IDs or
    names too; a guest tagged `cim-local` never is. Each is replicated to every other member (one
    pvesr job per target), HA for every replicated guest (ha needs replication: local ZFS). No HA
    group (PVE 9 replaced groups with rules). Only what carries the comment `cim` is changed or
    removed. Shown in `cim cluster plan`, checked by `cim cluster verify` (jobs not failing, HA
    quorate, a manager active).
  - **TrueNAS is a service**, services.yml `kind: truenas` (not cluster.yml `storage:` as anfs-ug4q
    step 4 said): adopt by address and `admin.password_file`, then an API key in the site's state
    (0600, the certificate pinned), the storage port, pool, datasets and NFS shares `backups` and
    `iso` (storage network only), NFS bound to the storage address, and the shares as Proxmox NFS
    storage `nas-backups` (backup) and `nas-iso` (iso). JSON-RPC over `wss://<address>/api/current`
    (27.0's documented methods; stdlib Python). A kind may now be a playbook (`playbook.yml`).
    The services stand on the cluster when network.yml declares nothing.
  - **Memory:** pve1-3 at 7G each (21G) plus TrueNAS's 8G is 29G on node2's 27G: lower each pve
    node to 5G (15G + 8G = 23G), or stop something while the NAS runs. The person's call; nothing
    in code decides it.
  - Gaps filed: anfs-trf70 (vyos's disks default to local-lvm), anfs-vmjje (a guest made above the
    cluster is replicated at the next cluster apply), anfs-e4a89 (the NAS an unknown device),
    anfs-omde1 (tool check, pre-existing), anfs-gmomz (the bench has no venv).
  - node2's steps: in `~/lab/truenas/pmm.yml`, the NAS on the lab's networks instead of the
    user-mode one: `networks: {mgmt: {ipv4_address: 10.40.0.20}, ring: {ipv4_address:
    10.41.0.20}}` on the machine and `networks: {mgmt: {external: true, name: pve_mgmt}, ring:
    {external: true, name: pve_ring}}` at the top (the pve project's, `pmm network list`), its
    pool disks `disks: [{name: tank1, size: 64G}, {name: tank2, size: 64G}]`, memory 8G; pve1-3
    `memory: 5G` in `~/lab/pve/pmm.yml`, each node down and up in turn. Then cluster.yml
    `replication: {schedule: "*/5"}`, `ha: true`; services.yml's `nas` (kinds/truenas/README.md);
    `cim cluster plan`, `apply`, `verify`; `cim service plan nas`, `apply nas`, `verify nas`.

- 2026-12-18, node2 (cim 0.8.4): proven on rws-lab. Hosts: site DNS, node_exporter and journal-upload on node2 and pve1-3. Cluster: replication */5 and HA healthy, metric server cim-otlp, webhook cim-events plus matcher cim-events-all. Telemetry verify: proxmox_node_* from pve1-3, node_* and logs from all four. NAS (TrueNAS 27.0.1): pool tank mirror, NFS on the storage net, Proxmox storages nas-backups and nas-iso active on pve1-3. Snapshot `storage-telemetry` taken.
