---
type: item
id: anfs-whxu
title: "Survey: dev-service VM images that don't containerize well (exercise pmm images usefully)"
kind: plan
state: draft
unit_id: machine-images
name: butler
created_at: "2026-12-17T11:11:50+08:00"
generated: {by: claude-code, at: "2026-12-17T11:11:49+08:00"}
---

# Survey: dev-service VM images that don't containerize well (exercise pmm images usefully)

## Spec

The person, 2026-12-17: given the ambitions (LGAT, CNFS with Partitia, a self-hosted GitLab, GlitchTip as a Sentry stand-in), which services that help our development projects are **not easily containerized**, and so are good candidates for pmm machine images? Not frivolous additions: exercise pmm images with something useful and relevant to the development process. Candidates with reasons, ranked.

## Findings

The research, with sources: [the research](anfs-whxu-dev-service-vm-candidates.research.md)
(pmm's capabilities and gaps; every candidate with why-a-VM, projects served, arch, resources,
licence and what it exercises in pmm; section 4.2 is the Proxmox cluster in full).

The ranked shortlist:

| # | Image | Verdict | Why a VM, and for whom |
|---|---|---|---|
| 1 | **pve-cluster**: a `pve-9` image from Proxmox's ISO (`answer.toml`, `proxmox-auto-install-assistant`) and a three-node `pmm.yml` (`pvecm`, ZFS replication or NFS, then Ceph; HA; live migration) | build first: the person's pick | A hypervisor: nothing else stands in. A real PVE for anfs-cajq's provider, a real cluster for cim's cluster/network/services layers (stand-ins only today), the metal unit's rehearsal, anfs-7f58's Kubernetes later. amd64, one 32 GB SSD host with nested KVM: about 7 GB a node with Ceph |
| 2 | **app-host** (`from: debian-13`: Docker Engine, deploy user, nftables, OTel collector) | build first (alongside) | Kamal's footprint is a host over ssh with dockerd, systemd, firewall, reboots. cnfs D7 and anfs-40le, anfs-ytez's staging host, the first template published into the lab. arm64 and amd64, 2-4 GB. No pmm changes |
| 3 | **vyos-router** | build third | A router OS with several legs, VRRP, NAT: cim's `vyos` kind, never applied for real; the lab's edge. Free rolling/Stream images; LTS needs a subscription or a self-build |
| 4 | ci-runner (GitLab or Forgejo runner, ephemeral) | next, after anfs-tt0e | Container- and VM-building jobs need privileged dind or KVM; GitLab's own advice is ephemeral VMs |
| 5 | macos-xcode (tart) | later | Only if LGAT's mobile app builds for iOS |
| 6 | k8s-node (k3s, Talos) | later | anfs-7f58; guests of the PVE lab |
| 7 | Ceph/ZFS disks | later | pve-cluster's stage 2, once pmm has extra disks |
| 8 | PXE client | later | metal unit; a machine with no image |
| - | Windows, Android emulator, OPNsense, FreeIPA/Samba AD, a real MTA, an eBPF image, a tuned DB | no | No project needs it, or a container does it (Mailpit, Authentik, Postgres) |
| - | clean-room | exists | anfs-dev, anfs-test-macos, the -netinst images |

**Recommendation:** pve-cluster first, with app-host beside it (no pmm work, and it is what the
lab is for: anfs-cajq publishes it, cim makes VMs of it, Kamal deploys to them), then
vyos-router. Images in stack's `machines/images/` (`pve-9`, `app-host`, `vyos`); the lab's
`pmm.yml` in rws's source. One host of about 32 GB with an SSD and nested KVM runs three nodes
with Ceph (about 21 GB) and a router; a second host only later, for host-failure tests, on the same
switch (a `bridged` network; never across the tailnet). Not on the Macs (and this one, an M1 Pro,
has no hvf nested virtualization; M3+ only) nor the Pis (no PVE, no nested virtualization).

**What pmm lacks, proposed as items** (none filed; the person decides):

- **P1** (machines): nested virtualization as a machine setting, checked on the host
  (`kvm_intel|kvm_amd nested`; arm64 `virtualization=on`, QEMU >= 11.1, M3+).
- **P2** (machines): extra disks per machine, for Ceph OSDs and ZFS pools.
- **P3** (machine-images): an ISO root whose installer reads its answer from the ISO (Proxmox's
  `prepare-iso`, a derived ISO cached by the answer's hash, booted as a CD), `distro: proxmox`.
- **P4** (machines, later): networks on macOS. Not needed for the lab.
- **P5** (machine-images, later): a reboot between provision steps (the `from: debian-13` PVE
  fallback; any kernel swap).

Multi-machine projects, shared L2 networks with fixed addresses (Linux) and per-machine
`provision:` steps exist already: three pmm machines on one `isolated` or `nat` network share a
libvirt bridge, which is all corosync (kronosnet, unicast) needs.

**Decided:** (the person, 2026-12-17: yes to all seven; see the log)

1. The lab host: which amd64 machine (about 32 GB, SSD, Debian 13), and may it run nested KVM
   (`/sys/module/kvm_intel/parameters/nested` = Y) and libvirt (core/pmm-network) while it is on
   the agent network? Recommend one host for now, a second later on the same switch.
2. pve-9's build: Proxmox's ISO with `answer.toml` (needs P3: the vendor's route and the one
   real nodes take) or the `from: debian-13` apt route (no pmm code, needs P5 or a workaround)?
   Recommend the ISO route, P3 first.
3. Storage, in order: stage 1 ZFS replication (or an NFS machine) with no new pmm features, then
   Ceph once P2 lands? Recommend yes, in that order.
4. app-host's runtime: Docker Engine (what Kamal drives; the one place anfs would ship Docker),
   inside the VM only? Recommend yes.
5. VyOS images: Stream (quarterly, free, pinned and mirrored), a self-built LTS, or a subscription?
   Recommend Stream.
6. File P1-P3 as items now (P4, P5 as ideas)? Recommend yes: P1 and P3 under the plan that builds
   pve-9, P2 before Ceph.
7. ci-runner: wait for anfs-tt0e's question 1 (what GitLab is for)? Recommend wait.
- 2026-12-17: **the lab hosts are Ryzen 7 boxes** (the person; not reachable yet). Every Ryzen has
  AMD-V (SVM) and KVM's nested virtualization for AMD is on by default; the usual catch is SVM
  disabled in the BIOS. **Before building the lab, run on the chosen box:**

  ```bash
  lscpu | grep -i virtualization                  # want: AMD-V
  grep -c svm /proc/cpuinfo                       # want: > 0 (0 = SVM off in the BIOS)
  cat /sys/module/kvm_amd/parameters/nested       # want: 1 or Y
  ls -l /dev/kvm                                  # want: present
  ```

  If the `svm` count is 0: enable **SVM Mode** in the BIOS (usually Advanced → CPU
  Configuration). If `nested` is 0: `echo 'options kvm_amd nested=1' | sudo tee
  /etc/modprobe.d/kvm.conf`, then reboot (or reload kvm_amd with no VMs running). The Proxmox VMs
  also need the host CPU passed through (QEMU `-cpu host`): proposed pmm addition P1.
- 2026-12-17, **Decided:** (the person) yes to all seven: (1) one Ryzen 7 amd64 host (about 32 GB,
  SSDs), chosen when the lab starts, after the nested-KVM checks above; (2) pve-9 from Proxmox's
  ISO with its answer file (pmm support first); (3) ZFS replication or NFS first, Ceph once extra
  disks land; (4) Docker Engine inside app-host; (5) VyOS: the free Stream release, pinned;
  (6) the pmm additions filed: anfs-mh3b (nested virtualization), anfs-0hby (extra disks), anfs-6do3 (ISO answer
  file); (7) ci-runner held until anfs-tt0e decides GitLab's role.

## Log

### 2026-12-17

- app-host (#2, question 4) written as anfs-470l: stack@1bfe5f9 `machines/images/app-host/`,
  `from: debian-13`, Docker Engine from Docker's apt repo, `pmm` in `docker`; validated, not yet
  built (anfs-470l holds the build commands). The firewall, unattended-upgrades and the OTel
  collector of 4.1 are left out for now (reasons in anfs-470l).

## Log: the Proxmox lab, stage 1 (2026-12-17, node2)

Done on node2 (Ryzen, 16 cpus, 27G, kvm nested): the image (anfs-6do3), then the README's 3-node
lab: `pmm up` (pve1, pve2, pve3 at 10.40.0.11-13 on pve_mgmt, ring on pve_ring), node.sh,
`pvecm create rws-lab`, two joins: Quorate, 3 nodes, link0 on ring. `pmm snapshot create pveN
clean` (instant), down and up again (49 s) and quorate. Fixes on the way: the system disk boots
before `disks:` (core 62b67d9, pmm 0.16.4), a machine's sh step gets ANFS_MACHINE_* and its
environment (b2836cb, 0.16.5), the README's joins (root keys, pve1's host key, a wait for pmxcfs;
`pvecm add` can exit 0 having failed; stack 329e452) and the libvirt group in pmm's session
(947d36b). Next: Ceph (stage 2), or TrueNAS (anfs-ug4q) in its place; then cim (anfs-3uoq).
Memory: 26G available, the lab takes 21G.
