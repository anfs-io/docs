---
type: item
id: anfs-xd44
title: "cim on node2's lab: the lab as a cim site, the cluster layer adopting rws-lab"
kind: plan
state: ready
unit: deploy
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T19:57:05+08:00"}
---

# cim on node2's lab: the lab as a cim site, the cluster layer adopting rws-lab

From the person, 2026-12-17: with the three Proxmox nodes up (anfs-whxu stage 1) and the NAS
coming (anfs-ug4q), the lab's provisioning goes through **cim**, the tool that is to manage a
cluster: Ceph (anfs-7rg7), VyOS (anfs-jcqz), the NAS's pool and shares, and what RWS's spec adds
(anfs-k1ur). cim may use Ansible (it does: its plays and roles), but cim is the tool: no agent
hand-rolls config on the nodes. Where cim lacks a capability, the work is adding it to cim, then
running it.

## What cim has (stack/cloud-infrastructure-manager 0.5.0)

Layers, each gated on the one before: site, devices, hosts, cluster (`cluster.yml`: members,
corosync links, qdevice, storage: "the NAS's pool, the shared datasets and what Proxmox mounts"),
network (`network.yml`: entries of a kind, e.g. `vyos`: VMs on the cluster's members, OpenTofu),
services (`services.yml`, e.g. `telemetry`). `playbooks/cluster.yml` is only prerequisites and
asserts so far; its header lists what is to come: Debian -> Proxmox, corosync on two links,
create and join, the QDevice, the NAS's pool and datasets, storage attached, SDN, API tokens.

## Steps

1. **Where cim runs**: node2 itself (Linux; it is on the lab's `mgmt` as 10.40.0.1, which is what
   discovery and cim's ssh need). Install stack/cloud-infrastructure-manager there, `cim setup`.
2. **The site**: `cim site new lab`; hosts.yml with pve1-3 (their MACs from `pmm show`, role
   node) and the NAS; `cim device discover` sees them (real ARP on pve_mgmt); `define`, and
   `enroll` the running nodes (prebuilt by pmm: this is enrolling existing hosts, the zero-to-hero
   path is deferred, anfs-3uoq). cim's key on the nodes.
3. **The cluster layer adopts rws-lab**: cluster.yml says members pve1-3, links [ring, mgmt];
   `cim cluster plan` shows no change for what node2 already did by hand (create and join become
   idempotent tasks that detect an existing cluster), then `apply`, `verify`. This turns the
   README's hand steps into cim's.
4. Then, each as cim capability first, then a run: the NAS (anfs-ug4q step 4: cluster.yml's
   storage), Ceph (anfs-7rg7: a `ceph:` in cluster.yml), VyOS (anfs-jcqz: network.yml's vyos
   entry), and RWS's list (anfs-k1ur).
5. Every capability gets cim's own tests (its bats, its Linux bench) and a lab run; the lab run's
   reset is `pmm snapshot` (clean, then per stage).

The README's hand steps (stack/images/proxmox) stay as the image's smoke test, not as how a site
is built.

## Log

- 2026-12-17, node2 first pass (cim 0.5.0, as it is): `cim setup` ok (uv, OpenTofu 1.13.9,
  ansible-core 2.22, no sudo). Site `lab` (`CIM_SITES_DIR=~/lab/cim`, index 42, lan 10.40.0.0/24,
  storage 10.41.0.0/24, domain lab.internal); hosts pve1-3 by MAC; ip_blocks edited (nodes .10-.19);
  cluster.yml members pve1-3, links [storage, compute]. Discovery needed a workaround; enroll
  needed the site key on root by hand (lab bootstrap: one append, PVE shares root's
  authorized_keys through /etc/pve); then `cim device enroll -y pve1 pve2 pve3` passed (4 s).
  `cim host plan` no changes; `cim cluster plan` "1 to create" (blind to rws-lab). Snapshots
  `pre-cim`. Gaps:
  a. discover runs bare `nmap` under sudo (secure_path misses linuxbrew) and ignores the scan's
     exit: a failed scan overwrites discovered.yml (discover.sh:80-87).
  b. no adopt path for an installed node: "prepared" needs root by the site's key, and the only
     route there is `prepare` (erase, Debian from media).
  c. `install_disk` required (NEXT `define -i`) even for adoption.
  d. pmm (core): the system disk has no serial, so no /dev/disk/by-id name.
  e. the IP plan is fixed at `site new` (no ip_blocks flags; the node block .100-.119).
  f. `CIM_SITES_DIR` has no default.
  g. hosts layer for node/proxmox: a declaration check only; host-verify.yml has no node checks.
  h. cluster layer: no detection of an existing cluster (pvecm, its name, links), plan says
     create; `links` unused and unchecked; no quorum or link checks; no cluster name.
  i. the backplane (node2, 10.40.0.1) is not modelled: an unknown device, `--from` loses its MAC.
  j. layered.sh:153's empty layer name in "is blocked: , below it"; yq key placement.
