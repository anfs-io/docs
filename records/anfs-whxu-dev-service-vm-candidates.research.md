---
type: document
kind: research
created_at: "2026-12-17T11:21:07+08:00"
---

# Dev-service VM images that don't containerize well: the research

Attachment of [anfs-whxu](anfs-whxu-survey-dev-service-vm-images-that-don-t.md). Research only:
nothing built, installed or booted. Read on 2026-12-17 from this repo's items and units, the
installed sources (core's pmm and pmm-images skill, core's and stack's `machines/images/`,
stack's and cnfs's `containers/`), Partitia's ROADMAP, LGAT's docs vault, and the vendors' own
pages (linked). Where a fact comes from a secondary source it says so. Section 4.2 follows the
person's pick the same day (Proxmox images and a three-node cluster, on amd64 hosts of about 32 GB
with SSDs, not the Macs).

## 1. What pmm images can do today (the yardstick)

From `core/skills/pmm-images/SKILL.md` and `core/packages/pmm/home/.local/lib/pmm/`:

- **Three kinds of image.** A child (`from:`, a qcow2 overlay: almost always what is wanted); a
  root from a distro's cloud image (`cloud_image:`, NoCloud seed; core's `debian-13`,
  `fedora-44`); a root from an ISO with an answer file (preseed or kickstart, appended to the
  installer's initrd; core's `-netinst` images). `distro:` is `debian | fedora` on qemu and
  `macos` on tart (anfs-dev's `anfs-test-macos`, a vanilla macOS 27 from Cirrus Labs' OCI image).
- **Provisioning** is steps run by provisioners chosen by extension (`sh`, `anfs`; ansible is a
  file another package could stow), `files/`, then pmm's finalize (caches, logs, host keys,
  machine-id), then `test.sh` in a throwaway boot (`pmm image build --test`).
- **First boot** of a machine is cloud-init `user_data:` (cloud-image roots only).
- **Sharing:** `pmm image push|pull <image> <ssh host>` (export, rsync, import; the definition
  must match); `export` for a standalone qcow2 (what anfs-cajq's Proxmox provider publishes).
- **Machines and projects:** `machine.yml` in a source (`lgat/machines/solana`, anfs-j9p7), a
  `pmm.yml` project of several machines with `networks:` and `depends_on` (Compose-like), on
  libvirt networks from `core/pmm-network` (Linux, Debian only so far).
- **Acceleration:** hvf on macOS, kvm on Linux, same arch only; anything else is TCG ("about ten
  times slower", qemu.sh). amd64 boots SeaBIOS, arm64 UEFI (edk2 pflash). `-cpu host` under
  hvf/kvm. User-mode networking with ssh on 127.0.0.1 unless the machine is on a pmm network.

**What pmm does not do yet, relevant below** (each a gap a candidate would surface; numbered as
the proposed items P1-P5 in 4.2):

- **P1, nested virtualization.** No `virtualization=on` on arm64's `virt` machine (EL2), no setting
   for it. On amd64/kvm `-cpu host` passes VMX/SVM through when the host's `kvm_intel|kvm_amd
   nested` is on, so it may already work there, untested. On Apple silicon it needs QEMU >= 11.1
   (hvf nested virtualization and vGIC landed in 11.1, released 2026-08-11:
   https://www.qemu.org/2026/08/11/qemu-11-1-0/; the series:
   https://patchew.org/QEMU/20260316130642.13246-1-mohamed@unpredictable.fr) and an M3 or later
   (the series' cover letter; Apple's implementation is nVHE only).
- **P5, a reboot between steps.** A qemu build has none (tart's ends with one). A step that swaps
   the kernel (Proxmox's) runs its next steps on the old one; the test boot is the first on the
   new kernel.
- **P3, a distro other than Debian, Fedora or macOS.** VyOS, FreeBSD (OPNsense), Talos, Windows each
   need a new `distro:` (login, seed, finalize differ) or a new answer-file kind (Proxmox's
   `answer.toml` on a labelled partition, Windows' `autounattend.xml` on a second disk).
- **P4, L2 networks on macOS.** pmm networks are libvirt (Linux). A Mac's machines are on user-mode
   networking: fine for one VM, not for a cluster or a router with two legs.
- **P2, extra disks** (for Ceph or ZFS labs): a machine has one disk plus 9p volumes.

## 2. What containers already cover (so these are not candidates)

`stack/containers/`: authentik, cloudflared, dnsmasq, dockge, glitchtip, n8n, netboot, penpot,
postgres, telemetry (OTel, Tempo, Grafana), traefik, valkey. `cnfs/containers/`: gemstash,
ruby-ci (a repo's CI in a throwaway container: `cnfs ci`). `lgat/containers/`: twenty. GitLab is
planned as a container (anfs-tt0e, omnibus image, about 2.5-4 GB constrained). The images that
exist: `debian-13`, `fedora-44` and their `-netinst` (core), `rails-dev`, `solana-dev` (stack),
`anfs-dev`, `anfs-test-macos` (anfs-dev's source).

## 3. The test: when a VM and not a container

A service is a VM candidate when it needs at least one of: its own kernel or kernel modules;
systemd as PID 1 or many cooperating daemons; nested virtualization or privileged devices; another
OS; its own network stack (routing, DHCP, VPN, firewall) with several interfaces; real disks and
filesystems; hardware passthrough; or a vendor that supports it only as an appliance. And it has
to help a project we have (LGAT, cnfs/Partitia, RWS, anfs's own tests): no lab for its own sake.

## 4. The candidates

### 4.1 app-host: a production-like deploy target (Kamal footprint) — **build first**

**What:** `debian-13` + Docker Engine (Kamal's runtime) + a deploy user + nftables firewall +
unattended-upgrades + an OTel collector (and node metrics) pointed at stack's telemetry; no
toolchain. The "VM footprint" anfs-40le item 2 names ("Kamal under the hood for VM footprints"),
built once, run locally with pmm, and the same build published to Proxmox by anfs-cajq.

**Why a VM:** Kamal deploys to a host over ssh and drives its Docker daemon; it installs Docker
with get.docker.com as root if it is missing (https://kamal-deploy.org/docs/installation/,
https://kamal-deploy.org/docs/configuration/ssh). A container posing as that host is
docker-in-docker with sshd, no systemd, no reboot, no firewall, no cloud-init, no disk growth:
not a production stand-in. Production is a VM (EC2, a Proxmox VM), so the stand-in should be.

**For whom:**
- cnfs/Partitia D7 (production deploy, "not designed yet") and anfs-40le items 1-7: a real target
  to run `kamal setup/deploy/rollback` against, wildcard DNS and TLS through traefik
  (item 5), secrets as env (item 4), OTel endpoints handed to the app (item 7). A pmm snapshot
  before a migration is item 6's "snapshot, migrate, roll back" rehearsed for free.
- LGAT: anfs-ytez needs "the app running somewhere" that is not a dev box: a staging host for the
  Rails app reporting to GlitchTip. The operations unit's level 3 actions (restart, roll back) need
  a host with an allow-list (anfsd), which is this.
- RWS: the first image anfs-cajq publishes as a Proxmox template that is not just `debian-13`.
- anfs: a test target for deploy (pdm) without a cloud account.

**Arch:** arm64 and amd64 (Docker CE, Debian, OTel collector all ship both).
**Resources:** 2 vCPU, 2-4 GB, 20-40 GB disk. Fits a Mac, a Pi 5 (8 GB), any Debian host.
**Licence:** all free (Docker Engine Apache-2.0; Kamal MIT).
**Exercises pmm:** a child of `debian-13` with `sh`/`anfs` steps (Docker's apt repo, the user,
nftables, the collector), `user_data:` doing the per-machine part (hostname, the deploy key, the
collector's endpoint), `test.sh` (dockerd up, the deploy user can `docker ps`, firewall rules,
collector healthy), `export` to Proxmox (anfs-cajq's "root filesystem grows to a larger disk"
check comes with it), `push` between hosts. No pmm changes needed: the cheapest start.
**Honest caveat:** Docker Engine beside podman on the same host is fine (it is inside the VM);
it is the one place anfs would ship Docker. Kamal does not support podman as the remote runtime.

### 4.2 pve-cluster: Proxmox VE images and a three-node cluster — **the person's pick: build first**

The person, 2026-12-17: "Why don't we have Proxmox images, and then we could spin up a 3-node
cluster and test all of their clustering stuff." It is also the strongest candidate on the merits:
a hypervisor cannot be a container, and nothing else stands in for one.

**What:** a pmm image `pve-9` (Proxmox VE 9 installed unattended from Proxmox's own ISO), and a
`pmm.yml` project `pve-lab` of three machines from it on pmm networks, clustered (`pvecm`), with
shared storage, HA and live migration, and small guests of its own inside.

#### What it lets us test before RWS has hardware

- **anfs-cajq, the proxmox provider:** `check` (`pvesh get /version`, the storage, the bridge),
  `publish` (`scp`, `qm create`, `qm importdisk`, the cloud-init drive, `qm template`),
  `published`, `unpublish`; its two "verify on real hardware" points (growpart on a larger disk,
  SeaBIOS) against a real PVE API and `qm`; a template on shared storage seen from every node. The
  first image to publish is app-host (4.1).
- **cim's layers** (records/kwby7lxkjb-cim-eval.md): `cluster` "asserts only: makes no Proxmox cluster,
  corosync, qdevice or storage" becomes an apply against three nodes; `network` and `services`
  ("tested against stand-ins only") apply bpg/proxmox OpenTofu kinds to a real endpoint, with a
  vyos-router (4.3) on the lab's network; a ctm-scoped API token (cim-eval's step 4) against real
  PVE permissions.
- **The metal unit:** "an image definition installs onto hardware ... rehearsed in VMs". The same
  `answer.toml` that builds `pve-9` is what a PXE or Ventoy install of a real node would use.
- **anfs-7f58 (Kubernetes on RWS's Proxmox, later):** k3s or Talos VMs as guests of the lab,
  provisioned by cim's `cloud-vm` module; the wrap-or-not question answered on something real.
- **Proxmox itself, the "clustering stuff":** quorum and what loses it, a node lost and HA
  restarting its guests elsewhere, live migration, Ceph's recovery after an OSD or node goes,
  rolling upgrades one node at a time, backup and restore.

#### Hard part 1: architecture and hosts

- **Proxmox VE is amd64 first.** PVE 9.2 (August 2026) added an official arm64 build (UEFI and
  ACPI hosts; full support only on NVIDIA Grace, best effort on other UEFI ARMv8/v9 servers;
  Raspberry Pi and other device-tree boards excluded); 9.3 (2026-11-25) improves aarch64 VMs
  (https://pve.proxmox.com/wiki/Roadmap, "Proxmox VE 9.2 for 64-bit ARM";
  https://forum.proxmox.com/threads/proxmox-ve-arm64.183752/). PXVIRT is a community fork that runs
  on a Pi 5, not Proxmox's. Neither is recommended for this lab: RWS's cluster is amd64
  (anfs-cajq's provider refuses other arches), and the lab should test what RWS runs.
- **Our hosts:** the Macs are out (the person, 2026-12-17: Proxmox runs on amd64 machines, not the
  Macs). For the record: this Mac is an M1 Pro (32 GB); hvf nested virtualization needs an M3 or
  later and QEMU >= 11.1 (11.1.4 is installed), so an arm64 PVE here could not run guests anyway.
  bp1 (and bp2) are Raspberry Pis (bp1: aarch64, Debian 13, 15 GiB): no PVE, and a Cortex-A76
  has no nested virtualization. The old 2014 laptop (amd64, Debian, spinning disk) could run one
  node, not a cluster.
- **The lab hosts:** the person's amd64 machines, about 32 GB of RAM and SSDs each, joined to the
  agent network (the tailnet) for the duration: pmm and core/pmm-network installed (Debian), pmm
  builds or `pmm image pull`s `pve-9` there, and the agents drive it over ssh as any pmm host.
- **Nested KVM:** pmm runs `-cpu host` under KVM, which passes VMX/SVM through when the host's
  module allows it: `cat /sys/module/kvm_intel/parameters/nested` (or `kvm_amd`) must say `Y`/`1`
  (the default on current kernels; else `options kvm_intel nested=1` in `/etc/modprobe.d/`). The
  node sees `/dev/kvm`; `test.sh` checks it. Nothing in pmm asks for it today (gap P1).

#### Sizing: one 32 GB host

| | per node | three nodes |
|---|---|---|
| PVE itself (pve-cluster, pveproxy, corosync, ...) | 1.5 GB | 4.5 GB |
| Ceph mon + mgr | 1 GB | 3 GB |
| One Ceph OSD, `osd_memory_target` lowered to 2 GiB (default 4) | 2 GB | 6 GB |
| Guests (two small Debian or app-host guests, 512 MB-1 GB) | 1.5-2 GB | 5-6 GB |
| **A node's memory** | **6-7 GB** | **18-21 GB** |
| The host (Debian, pmm, libvirt's dnsmasq), a vyos-router (1 GB) | | 3-4 GB |

That fits 32 GB with about 8 GB to spare: three nodes at 7 GB, 2-4 vCPUs each (vCPUs
overcommit fine; memory does not). Without Ceph (stage 1 below) a node is 4-5 GB. KSM on the
host (`ksmtuned`) shares the nodes' identical pages and buys a few GB more; not needed to fit.
Disk: per node a 32 GB system disk and a 32-64 GB OSD disk, qcow2 and thin, so 100-200 GB of SSD
in use; the `pve-9` build itself is a few GB. An SSD matters: three nodes' Ceph on one spinning
disk would crawl.

**Two hosts?** Better for one thing: a real host failure (power off a host and watch quorum and
HA), and more memory per node (Ceph at its defaults). Worse for the rest: the nodes then need one
L2 across hosts, which is a `bridged` pmm network on a bridge each host already has, on the same
physical LAN (pmm never creates a host bridge; the tailnet is not an L2 and corosync and migration
should not cross it); addresses come from the LAN's DHCP; a pmm project is one host's, so the
cluster is two projects by hand. And two nodes on one host means that host's loss takes quorum
with it (2+1), unless a fourth node or a QDevice goes elsewhere. **Recommendation: one host**
(one `pmm.yml`, isolated networks, reproducible, the agents can tear it down and rebuild it), a
second host later only for host-failure tests, on the same switch.

#### The image: `pve-9` from Proxmox's ISO

Proxmox's automated installation (since 8.2; https://pve.proxmox.com/wiki/Automated_Installation):
`proxmox-auto-install-assistant prepare-iso <iso> --fetch-from iso|partition|http` adds an
"Automated Installation" boot entry, chosen after 10 s; the answer file (`answer.toml`) is
embedded in the ISO, on a partition labelled `proxmox-ais`, or fetched over HTTP (the URL from the
ISO, DHCP option 250 or a DNS TXT record). `[global]` (keyboard, country, fqdn, mailto, timezone,
`root-password` or its hash, `root-ssh-keys`), `[network]` (`source = "from-dhcp"`, writing the
DHCP answer as a static config), `[disk-setup]` (ext4, xfs, zfs or btrfs; `zfs` on one disk
works), `[first-boot]` (a script or static x86_64 binary run once on the installed system,
`before-network`, `network-online` or `fully-up`), and `[post-installation-webhook]`.

How it maps onto pmm, and what pmm lacks:

1. **The root.** `distro: proxmox`, `iso.amd64: proxmox-ve@9.x` (a catalog entry in a source's
   `isos/isos.yml`, sum pinned), `answer.toml` beside `image.yml` with `${VAR}`s from `vars:`
   (FQDN, timezone; `SSH_PUBKEY` for `root-ssh-keys`). **Gap P3:** pmm's ISO roots read the
   kernel and initrd out of the ISO and append the answer file to the initrd; Proxmox's installer
   does not read it there. pmm would instead run `prepare-iso --fetch-from iso` (the assistant is
   a Debian package from Proxmox's repo, so it runs in a throwaway container on any host, or
   natively on the Debian lab host) into a derived ISO in the cache, keyed by the answer file's
   hash, and boot that as a CD with `-no-reboot`, as today. The partition route (a small disk
   labelled `PROXMOX-AIS` holding the file) also works but needs the prepared ISO anyway.
2. **pmm's login.** The `[first-boot]` script (`network-online`): create the `pmm` user with the
   image's key and passwordless sudo, install `qemu-guest-agent`, switch `vmbr0` to `inet dhcp`
   (pmm's rule: an image runs DHCP on every interface; a pmm network's reservation keeps each
   node's address fixed), disable the enterprise repos and add `pve-no-subscription` (and Ceph's
   no-subscription repo). Then pmm's `provision/` steps run as for any image, and finalize.
3. **finalize** regenerates ssh host keys and machine-id at first boot: right for clones. PVE's
   own node certificate and the hostname baked in at install are per node (next section).
4. **test.sh:** `pveversion`, `pvesh get /version`, `systemctl is-active pve-cluster pvedaemon
   pveproxy pvestatd`, `/dev/kvm` present (nested), the no-subscription repo enabled and the
   enterprise one not, `pvesm status` sane.
5. **Build cost:** one install (5-10 minutes on an SSD), then `pmm image push` to the other lab
   host if there is one.

The fallback, if P3 waits: a `from: debian-13` child with Proxmox's "Install Proxmox VE on Debian
13 Trixie" steps (https://pve.proxmox.com/wiki/Install_Proxmox_VE_on_Debian_13_Trixie). No pmm
code, but the kernel swap needs a reboot a qemu build does not have (gap P5), and it tests a route
RWS's real nodes would not take.

**The subscription:** Proxmox VE is AGPL-3.0 and free; without a subscription the enterprise
repository is unreachable (401) and the web UI shows a "no valid subscription" dialog at login.
Nothing else is lost. The image uses `pve-no-subscription` (Proxmox: "not recommended for
production"; right for a lab) and leaves the dialog alone: it does not affect the API or `qm`,
and patching it out is what breaks at each upgrade.

#### The cluster: `pve-lab`, a pmm project

```yaml
# pve-lab/pmm.yml (in rws's source, machines beside RWS's other machines)
name: pve-lab
machines:
  pve1: {image: pve-9, cpus: 4, memory: 7G, disk: 32G, networks: {mgmt: {ipv4_address: 10.40.0.11}, ring: {ipv4_address: 10.41.0.11}}, provision: [{sh: node.sh}]}
  pve2: {image: pve-9, cpus: 4, memory: 7G, disk: 32G, networks: {mgmt: {ipv4_address: 10.40.0.12}, ring: {ipv4_address: 10.41.0.12}}, provision: [{sh: node.sh}], depends_on: [pve1]}
  pve3: {image: pve-9, cpus: 4, memory: 7G, disk: 32G, networks: {mgmt: {ipv4_address: 10.40.0.13}, ring: {ipv4_address: 10.41.0.13}}, provision: [{sh: node.sh}], depends_on: [pve2]}
networks:
  mgmt: {kind: nat, subnet: 10.40.0.0/24}        # API, ssh, vmbr0 and the guests' bridge, NAT out
  ring: {kind: isolated, subnet: 10.41.0.0/24}   # corosync link0, Ceph's cluster network
```

**Can three pmm machines share an L2 segment? Yes, on Linux, today.** A project's `nat` or
`isolated` network is a libvirt network on its own bridge (`pmm-<name>`); every machine on it is
on that bridge, with a MAC kept in its `state.yml` and an address reserved in libvirt's DHCP. Corosync 3
uses kronosnet over unicast UDP (5405-5412), so no multicast is needed, and two networks give it
two links (`ring` as link0, `mgmt` as link1). Guests inside a node sit on its `vmbr0`, which
bridges the node's `mgmt` NIC, so their MACs appear on `pmm-...` too; pmm starts qemu with the
bridge helper and no MAC filter, so that works, and libvirt's dnsmasq gives them addresses from
the upper half of the subnet. On macOS pmm has no networks (gap P4), one more reason the lab is
on the Linux hosts.

**Per node, one machine `provision:` step (`node.sh`), run after each machine's first `up`:**
an ISO root's machines take no `user_data:`, and pmm's provision steps are the per-machine hook.
It sets the node's name (`/etc/hostname`, `/etc/hosts` with the `mgmt` address, which pve-cluster
requires), moves `/etc/pve/nodes/<build name>` to the new name, `pvecm updatecerts --force`, and
restarts the PVE services. Renaming a node is supported only before it joins a cluster or has
guests, which is exactly when this runs. (The alternative, one image per node with its own FQDN
in `vars:`, is three installs for one difference; not worth it.)

**Then the cluster, as a project-level step (or the first job of cim's `cluster` layer):**

```sh
pmm exec pve1 -- sudo pvecm create rws-lab --link0 10.41.0.11 --link1 10.40.0.11
pmm exec pve2 -- sudo pvecm add 10.40.0.11 --link0 10.41.0.12 --link1 10.40.0.12 --use_ssh
pmm exec pve3 -- sudo pvecm add 10.40.0.11 --link0 10.41.0.13 --link1 10.40.0.13 --use_ssh
pmm exec pve1 -- sudo pvecm status         # Quorate: Yes, 3 nodes
```

(`--use_ssh` needs root's key from pve1 in the others' `authorized_keys`: `node.sh` puts the
image's key there; the API route asks for root's password and the fingerprint instead.)

**Shared storage, in two stages:**

1. **Stage 1, no new pmm features:** ZFS on each node's system disk (`filesystem = "zfs"` in
   `answer.toml`) with Proxmox's storage replication (`pvesr`, every 1-15 minutes) gives HA
   failover with at most a replication interval lost, and live migration with
   `--with-local-disks`. Or NFS from a fourth small machine on `mgmt` (`debian-13` plus
   `nfs-kernel-server`, about 512 MB): true shared storage, a single point of failure, which is
   itself a useful thing to break.
2. **Stage 2, Ceph:** `pveceph install --repository no-subscription`, `pveceph init --network
   10.40.0.0/24 --cluster-network 10.41.0.0/24`, a monitor and manager per node, `pveceph osd
   create /dev/vdb` per node, a pool with size 3 and min_size 2, an RBD storage. Needs a second,
   empty disk per machine: **gap P2** (pmm machines have one disk). `osd_memory_target` set to
   2 GiB to fit the table above.

**HA and migration:** `ha-manager add vm:<id>`; HA needs quorum (3 nodes) and fences through the
watchdog (softdog by default, which works in a VM). The test: `pmm down -f pve2` (pull the power),
watch the guest come back on another node within about two minutes; `pmm up pve2`, watch it
rejoin. Live migration: `qm migrate <id> pve3 --online`; the guests' CPU type must exist on every
node (PVE's default `x86-64-v2-AES`; the nodes are `-cpu host` on one host, so identical).

**Reset:** `pmm snapshot create` on the three nodes after clustering is a "clean cluster" to reset
to in seconds, per scenario; a snapshot of a running cluster should be taken with all three down
(or the corosync and Ceph state will disagree on reset).

#### What pmm needs that it does not do today (the proposed items)

| # | Proposed item | Unit | Needed by |
|---|---|---|---|
| P1 | **Nested virtualization as a machine setting** (`nested: true`): on amd64/kvm check the host's `kvm_intel|kvm_amd nested` and say what to set; on arm64 `virt,virtualization=on` with QEMU >= 11.1 and M3+ (else refuse with why); `validate` and `up` say when the host cannot | machines | pve-cluster (any node running guests), ci-runner for VM-building jobs |
| P2 | **Extra disks per machine** (`disks: [64G]`, Compose has no word; blank qcow2s, kept with the machine and its snapshots) | machines | Ceph OSDs (stage 2), ZFS pools, storage labs |
| P3 | **An ISO root whose installer reads its answer from the ISO** (Proxmox's `answer.toml` via `proxmox-auto-install-assistant prepare-iso`): a derived ISO cached by the answer's hash, booted as a CD, `distro: proxmox` with its own login bootstrap (`[first-boot]`) | machine-images | pve-9 (and later other appliances: VyOS, Windows' `autounattend.xml` on a second disk) |
| P4 | **Networks on macOS** (qemu's socket or stream netdevs between a project's machines, no root; or vmnet) | machines | not this lab (Linux hosts); a Mac's multi-machine projects, vyos-router on a Mac |
| P5 | **A reboot between provision steps** in a qemu build | machine-images | the `from: debian-13` fallback for pve-9 (kernel swap); any image that changes kernels |

Not gaps (they exist): multi-machine topology (`pmm.yml` projects with `depends_on`), shared L2
networks with fixed addresses (Linux, libvirt), per-machine first configuration (`provision:` steps
on a machine), moving a build between hosts (`pmm image push|pull`). Across two hosts: a project
is one host's, so a two-host cluster is two projects on a `bridged` network; a project spanning
hosts is not proposed.

**Arch:** amd64 only, on the person's amd64 hosts. **Resources:** one 32 GB SSD host, about 21 GB
for three nodes with Ceph. **Licence:** AGPL-3.0, no subscription needed. **Exercises pmm:** more
than any other candidate: a new kind of ISO root, nested virtualization, a multi-machine project
on two networks, per-machine provisioning, snapshots as test fixtures, push between hosts.

### 4.3 vyos-router: cim's router kind as a machine — **build first (third)**

**What:** VyOS, the router cim's network layer already targets (`kinds/vyos`: a router or VRRP
pair, tenant SNAT/DNAT, records/kwby7lxkjb-cim-eval.md).

**Why a VM:** a router OS: its own kernel config, several interfaces on separate L2 segments,
VRRP, NAT, firewall, DHCP relay. VyOS is shipped as an ISO or as cloud images; a container image
can be built from its rootfs but is not a supported way to run it. A router in a container on a
dev host would share the host's kernel and its netfilter: not what cim configures.

**For whom:** RWS and cim directly: with pve-cluster, it completes a lab where cim's `network` layer
applies to a real router instead of a stand-in (tenant supernets `10.<index>.0.0/16`, legs, NAT).
Also a DNS/DHCP/VPN lab for anything that assumes a real edge (WireGuard to a tenant, wildcard DNS
for anfs-40le item 5 inside a lab). LGAT and cnfs: indirect.

**Arch:** amd64 first. arm64 builds exist (the build tool takes `arm64`; a 2025 Stream post lists
an arm64 console bug, T7484: https://blog.vyos.io/vyos-stream-2025.11) but prebuilt arm64
downloads were not confirmed.
**Resources:** 1-2 vCPU, 1-2 GB, 10 GB.
**Licence:** source GPL; rolling (nightly) and Stream (quarterly LTS preview) images are free; LTS
images need a subscription, a contributor or non-profit grant, or a self-build from the stable
branch (https://vyos.net/get/, https://docs.vyos.io/en/latest/contributing/build-vyos.html,
https://blog.vyos.io/vyos-release-model-change).
**Exercises pmm:** a new distro (P3): VyOS boots from its own `install image` or a qcow2 with
cloud-init (`vyos_config_commands`), its config is a tree, not `/etc`, and pmm's finalize and login
assumptions (a `pmm` user with sudo, apt caches) do not hold. Two or three NICs on pmm networks
(P4: Linux only). `test.sh` as `show interfaces`, `show nat`, `show vrrp`. Costs pmm code; worth
it only because cim already chose VyOS.

### 4.4 ci-runner: an ephemeral CI runner VM — **next, after anfs-tt0e decides**

**What:** `debian-13` + a runner (GitLab Runner or Forgejo Runner) + podman or Docker, registered
at first boot from `user_data:` (the token), reset to the image after each job or each day.

**Why a VM (honestly: half):** the runner binary itself runs fine in a container. Jobs that
build container images need docker-in-docker (privileged) or the host's socket, which GitLab's
own docs call a breakout risk and answer with "run privileged containers only on isolated,
ephemeral VMs" (https://docs.gitlab.com/ci/docker/using_docker_build/,
https://docs.gitlab.com/runner/security/); Forgejo says the same about sharing a daemon
(https://forgejo.org/docs/latest/admin/actions/docker-access/). Jobs that build **VM images**
(pmm's own e2e, `pmm image build --test` in CI) need KVM: a VM with nested virtualization or bare
metal. Our agents run jobs unattended (anfs-f03d, anfs-xfuc), so isolation matters more than for
a person's own pushes.

**For whom:** anfs-tt0e's GitLab (if it is to run CI: its open question 1); anfs's own tests (pmm,
ppm round trips on Linux) without GitHub-hosted runners; cnfs's `ruby-ci` already covers Ruby CI
locally in a container, so cnfs gains only if CI moves to a self-hosted forge.
**Arch:** both. **Resources:** 2-4 vCPU, 4-8 GB per runner.
**Licence:** GitLab Runner MIT; Forgejo Runner GPL-3.0 (Forgejo itself GPL-3.0 since v9).
**Exercises pmm:** first-boot secrets in `user_data:` (a registration token, never in the image),
`pmm reset` as "ephemeral", nested virtualization for VM-building jobs.
**Why not first:** its value depends on which forge and whether CI moves off GitHub, both open.

### 4.5 macos-xcode: a macOS build host — **later**

**What:** a child of `anfs-test-macos`'s base (tart) with Xcode, for iOS builds and tests.
**Why a VM:** macOS cannot be containerized; Apple's licence allows macOS VMs only on Apple
hardware (two per host). **For whom:** LGAT's docs vault names a mobile app among its repos; if
it is native iOS or React Native/Expo with iOS builds, CI needs this. Nothing in the backlog asks
for it yet. **Arch:** arm64 only (Apple silicon). **Resources:** 4 vCPU, 8-16 GB, 100+ GB (Xcode).
**Licence:** macOS and Xcode terms (Apple hardware only). **Exercises pmm:** the tart backend
(already exercised by anfs-test-macos). Build when LGAT's mobile work starts.

### 4.6 k8s-node (k3s or Talos as VMs) — **later** (anfs-7f58)

**Why not now:** for app development a Kubernetes cluster runs fine in containers (k3d for k3s:
https://k3d.io; `talosctl cluster create` with its Docker provisioner:
https://docs.siderolabs.com/). VMs matter for node-level work: CNI, storage drivers that need
kernel modules (Longhorn's iSCSI, Ceph RBD), upgrades and reboots. That is anfs-7f58's question,
"later in the backlog". When it comes, k3s on `debian-13` is a small child image; Talos is a new
distro (P3) with a NoCloud image per arch (https://factory.talos.dev/), and its VMs belong
inside the pve-cluster lab anyway.

### 4.7 Storage: Ceph, ZFS, TrueNAS — **later** (fold into pve-cluster)

Ceph and ZFS need real block devices and kernel modules: VM candidates. But the place they matter
is RWS's Proxmox (cim's "storage" convergence is "to come"), so they are pve-cluster's stage 2 (Ceph) with extra disks
(P2), not images of their own. TrueNAS SCALE: amd64 only, an appliance, and no project needs a
NAS appliance. MinIO or Garage for Partitia S7 (file storage) are containers: no.

### 4.8 Windows (or another OS) as a test target — **no**

Possible (Windows 11 Arm ISO from Microsoft for VMs:
https://www.microsoft.com/software-download/windows11arm64; needs UEFI, a TPM via swtpm, an
`autounattend.xml`: P3), and a good stress test of pmm. But nothing we build targets Windows:
the toolkit is macOS and Linux, Partitia and LGAT are web apps whose browser tests run in
containers (Playwright ships Chromium, Firefox and WebKit). Frivolous by this item's own rule.
FreeBSD: same verdict.

### 4.9 Android emulator — **no**

The emulator needs hardware acceleration (KVM or HVF) and a GPU path. On Linux it runs in a
container given `/dev/kvm`; on a Mac it runs best natively in Android Studio
(https://developer.android.com/studio/run/emulator-acceleration). In a pmm VM it would need nested
virtualization for little gain. If LGAT's mobile app needs automated Android tests, a container on
a Debian amd64 host with `/dev/kvm` is the simpler route.

### 4.10 OPNsense / pfSense — **no**

FreeBSD appliances, amd64 only (official images), a new distro for pmm. cim chose VyOS; a second
router family adds nothing for our projects.

### 4.11 Identity: FreeIPA, Samba AD — **no**

Authentik (stack) covers OIDC, SAML and an LDAP outpost, which is what Partitia's iam and cognito
use. FreeIPA (Kerberos, a CA, 389-ds, many daemons) is a fair VM candidate technically, and has a
container that needs systemd (https://github.com/freeipa/freeipa-container); Samba AD runs in a
container too. No project needs Kerberos or AD. Keycloak is a container: no.

### 4.12 Mail: a real MTA — **no**

For development, Mailpit (a container) catches and shows mail (https://mailpit.axllent.org/):
Partitia S2 (invitations and email) needs that, plus a transactional provider in production. A
real MTA's hard parts (rDNS, a clean IP, SPF/DKIM/DMARC, port 25) are about the address it sends
from, not about being a VM. Add Mailpit to stack's containers when S2 starts.

### 4.13 eBPF observability agents — **no (as its own image)**

eBPF agents (Grafana's Beyla, now OpenTelemetry's eBPF instrumentation; Cilium/Hubble; Pixie)
need the host kernel and privileges: they belong on the host they observe. In our dev setup that
host is app-host (4.1) or a pve-cluster node, so it is an optional step there, not an image. On macOS the
kernel they would see is the podman machine's.

### 4.14 Databases needing kernel tuning — **no**

At development scale PostgreSQL in a container is fine. The tuning that matters in production
(huge pages, `vm.overcommit`, I/O scheduler, swap) is app-host's or a database host's sysctl, not
a separate image now. Revisit with Partitia D7's database choice (SQLite per tenant or Postgres).

### 4.15 A clean-room image for lifecycle tests — **exists**

`anfs-dev` (Debian with anfs from the host's sources), `anfs-test-macos` (vanilla macOS for
install.sh), the `-netinst` images (a real installer), and podman boxes already do this. Nothing
new; the gap, if any, is a Fedora counterpart of `anfs-dev`, a one-line `from: fedora-44` child.

### 4.16 A PXE/netboot client — **later** (metal unit)

stack's `netboot` and `dnsmasq` containers serve PXE; testing them needs a diskless VM that
network-boots. That is a machine with no image (pmm would need `boot: network`), not an image.
The metal unit's business.

## 5. Ranking

| # | Candidate | Verdict | Why |
|---|---|---|---|
| 1 | **pve-cluster** (`pve-9` image + `pve-lab` project) | build first: the person's pick | A real PVE and a real cluster for anfs-cajq, cim's cluster/network/services, metal's rehearsal, anfs-7f58 later; nothing else can stand in. One 32 GB amd64 SSD host |
| 2 | app-host | build first (alongside) | Unblocks D7 / anfs-40le and anfs-ytez's staging host; the first image anfs-cajq publishes into the lab; no pmm changes |
| 3 | vyos-router | build third | cim's chosen router, tested only against stand-ins; the lab's edge. Needs P3 (a new distro) |
| 4 | ci-runner | next, after anfs-tt0e Q1 | Isolation for container- and VM-building jobs; value depends on the forge decision |
| 5 | macos-xcode | later | Only if LGAT's mobile app builds for iOS; tart already proven |
| 6 | k8s-node | later | anfs-7f58; guests of the PVE lab when it comes |
| 7 | Ceph/ZFS disks | later | pve-cluster's stage 2, once pmm has extra disks (P2) |
| 8 | PXE client | later | metal unit; a machine without an image |
| - | Windows, Android, OPNsense, FreeIPA/Samba, MTA, eBPF image, tuned DB | no | A container does it, or no project needs it |
| - | Clean-room | exists | anfs-dev, anfs-test-macos, -netinst |

## 6. Why these first, and in this order

One path: **pve-cluster** is the destination (RWS's Proxmox, rehearsed on one host) and the
person's pick; **app-host** is what goes onto it (anfs-cajq publishes its build to the lab as a
template, cim's `cloud-vm` makes VMs of it, Kamal deploys an app to them), and is useful on its own
the day it lands; **vyos-router** puts cim's network in front. Together: a small RWS on one host,
to rehearse the first tenant before hardware. The pmm work comes in the order it pays: app-host
needs none; pve-cluster needs P1 (nested, mostly a check on amd64) and P3 (the Proxmox ISO root)
for stage 1, P2 (extra disks) for Ceph; vyos-router reuses P3's "appliance ISO" path. P4 and P5
are not on this path.

## 7. Sources

- pmm: `core/skills/pmm-images/SKILL.md`; `core/packages/pmm/home/.local/lib/pmm/qemu.sh`,
  `topics.sh`; `core/packages/pmm-network/package.yml`.
- Items: anfs-40le, anfs-ytez, anfs-tt0e, anfs-a36l, anfs-cajq, anfs-7f58, anfs-j9p7; units
  operations, metal, machine-images; records/kwby7lxkjb-cim-eval.md. Partitia ROADMAP (D7, S1-S9).
- QEMU 11.1 release: https://www.qemu.org/2026/08/11/qemu-11-1-0/
- Proxmox: https://pve.proxmox.com/wiki/Automated_Installation, https://pve.proxmox.com/wiki/Roadmap,
  https://pve.proxmox.com/wiki/Cluster_Manager, https://pve.proxmox.com/wiki/Deploy_Hyper-Converged_Ceph_Cluster,
  https://pve.proxmox.com/wiki/High_Availability, https://pve.proxmox.com/wiki/Storage_Replication,
  https://pve.proxmox.com/wiki/Install_Proxmox_VE_on_Debian_13_Trixie,
  https://pve.proxmox.com/wiki/Nested_Virtualization,
  https://forum.proxmox.com/threads/proxmox-ve-arm64.183752/,
  https://itsfoss.com/news/proxmox-virtual-environment-arm64-support/ (secondary)
- VyOS: https://vyos.net/get/, https://support.vyos.io/support/solutions/articles/103000096259-is-it-free-to-use-vyos-,
  https://docs.vyos.io/en/latest/contributing/build-vyos.html
- Kamal: https://kamal-deploy.org/docs/installation/, https://kamal-deploy.org/docs/configuration/ssh
- CI: https://docs.gitlab.com/ci/docker/docker_in_docker/, https://docs.gitlab.com/runner/security/,
  https://forgejo.org/docs/latest/admin/actions/docker-access/
- Talos: https://factory.talos.dev/ ; Windows on Arm ISO: https://learn.microsoft.com/windows/arm/iso
