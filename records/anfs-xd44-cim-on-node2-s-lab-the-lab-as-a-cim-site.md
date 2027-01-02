---
type: item
id: anfs-xd44
title: "cim on node2's lab: the lab as a cim site, the cluster layer adopting rws-lab"
kind: plan
state: dropped
unit_id: mgjj62c0y0
name: kingdom
created_at: "2026-12-17T19:57:08+08:00"
closed_at: "2026-12-29T11:31:20+08:00"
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

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-nk3v (the person, 2026-12-29: rws/technical owns cim); closed here as moved.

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
- 2026-12-17, the gaps in cim (stack/cloud-infrastructure-manager 0.6.0, stack 74f5f1f..6384579,
  one commit each; not pushed). Tests: tests/cim.bats in cim's Linux bench, 132/132 (4 need the
  venv: run again with ansible-core 2.22 in the bench, 4/4: every play and role file parses, the
  cluster play and host-verify.yml run for real against the bench itself).
  a. discovery: nmap by its full path (`command -v nmap`) under sudo; a failed scan (its exit, or
     no "Nmap done") leaves discovered.yml as it was; `--from` keeps the local MAC.
  f. `CIM_SITES_DIR` defaults to `~/.config/cim/sites` (CONFIG: a site is declared, as pmm's
     machines/); the site key stays DATA.
  e. `cim site new --ip-blocks node=10-19,...` (`role=` drops a block), checked for overlaps and
     the DHCP pool; all.yml's ip_blocks says to edit it before devices are defined.
  b, c. `cim device adopt <node>...` (a verb: what it does is not prepare's): the node at its
     target takes the site key as root (no erase, no password route), then enroll; no
     install_disk for it. A node without the key: the key and how to put it there (by hand; in
     the lab `pmm exec <vm> -- sudo sh -c "echo '<key>' >> /root/.ssh/authorized_keys"`), 75.
  h. the cluster layer: cluster.yml `name:`, `links` checked and used; the play reads
     corosync.conf and `pvecm status`: as declared is no change (adopted), a difference is a `~`
     line apply refuses (never re-created); create (`pvecm create --linkN`) and join (`pvecm add
     --use_ssh`, serial) are written, idempotent by `creates:`; verify checks quorum, the
     members and each link (`corosync-cfgtool -s`).
  g. host-verify.yml checks each node: the declared os, pve-cluster/pvedaemon/pveproxy/pvestatd
     active, the API on :8006 answering.
  i. the backplane: discovery marks this machine, device ls offers it as one (`--role backplane
     --os debian|raspios`); a Debian backplane keeps its address.
  j. "is blocked: , below it" names the layer; site.yml's `proxmox:` is a key (yq edits land in
     it; `insecure: false` now reaches tofu).
  d is pmm's (core: the system disk has no serial), untouched. Not run against real hosts:
  create and join need a fresh lab (a pmm snapshot from before the cluster). node2, from site
  `lab` with pve1-3 enrolled, after `anfs src update` and cim 0.6.0: `cim device discover`;
  `cim device define 10.40.0.1 node2 --role backplane --os debian --target-ip 10.40.0.1 -y`;
  `cim device enroll node2`; `cim host apply node2 pve1 pve2 pve3`; cluster.yml `name: rws-lab`
  (members pve1-3, links [storage, compute]); `cim cluster plan` (no change), `apply`,
  `cim cluster verify`, `cim host verify`.

## Log: rws-lab adopted by cim 0.6.0 on node2 (2026-12-17)

node2's session (core 9a924c3, stack 6384579), the person approving the sudo use on node2: discover (sudo nmap
by path, 3 known + the libvirt bridge), node2 defined as the backplane, `device enroll node2 -y`
(no terminal: 77 without `-y`, as designed; asserted the address, changed=0), `host apply node2
pve1 pve2 pve3` (pve1-3 changed=0; node2 changed=1: `/etc/sysctl.d/90-cim.conf`
`net.ipv4.ip_unprivileged_port_start=53`, live), cluster.yml `name: rws-lab`, links storage
(10.41.0.0/24, link0) and compute (10.40.0.0/24, link1). **`cim cluster plan`: no changes**
(adopts it); apply changed=0, "rws-lab quorate, 3 member(s), link(s) storage, compute up";
cluster verify and host verify pass (node2's play skipped: no boot media declared). Snapshots on
pve1-3: clean, pre-cim, pre-adopt. Findings filed: the backplane's sysctl, yq's output warning.
