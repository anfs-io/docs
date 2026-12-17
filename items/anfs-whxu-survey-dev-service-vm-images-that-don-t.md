---
type: item
id: anfs-whxu
title: "Survey: dev-service VM images that don't containerize well (exercise pmm images usefully)"
kind: plan
state: draft
needs: person
unit: machine-images
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T11:11:49+08:00"}
---

# Survey: dev-service VM images that don't containerize well (exercise pmm images usefully)

## Spec

The person, 2026-12-17: given the ambitions (LGAT, CNFS with Partitia, a self-hosted GitLab, GlitchTip as a Sentry stand-in), which services that help our development projects are **not easily containerized**, and so are good candidates for pmm machine images? Not frivolous additions: exercise pmm images with something useful and relevant to the development process. Candidates with reasons, ranked.

## Findings

The research, with sources: [the research](anfs-whxu-dev-service-vm-candidates.research.md)
(pmm's capabilities and gaps, every candidate with why-a-VM, projects served, arch, resources,
licence and what it exercises in pmm).

The ranked shortlist:

| # | Image | Verdict | Why a VM, and for whom |
|---|---|---|---|
| 1 | **app-host** (`from: debian-13`: Docker Engine, deploy user, nftables, OTel collector) | build first | Kamal's footprint is a host over ssh with dockerd, systemd, firewall, reboots: a production stand-in. cnfs D7 and anfs-40le, anfs-ytez's staging host, the first image anfs-cajq publishes. arm64 and amd64, 2-4 GB. No pmm changes |
| 2 | **pve-node** (Proxmox VE 9, `from: debian-13` via PVE's apt route) | build first | A hypervisor: nothing else stands in. A real PVE for anfs-cajq, a three-node pmm project for cim's cluster, network and services layers (stand-ins only today), the metal unit's rehearsal. amd64 on a Debian KVM host (PVE 9.2 has arm64, unproven in a VM); 4-8 GB a node |
| 3 | **vyos-router** | build first (third) | A router OS with several legs, VRRP, NAT: cim's chosen `vyos` kind, never applied for real. Free rolling/Stream images; LTS needs a subscription or a self-build |
| 4 | ci-runner (GitLab or Forgejo runner, ephemeral) | next, after anfs-tt0e | Container- and VM-building jobs need privileged dind or KVM; GitLab's own advice is ephemeral VMs. Value depends on the forge decision |
| 5 | macos-xcode (tart) | later | Only if LGAT's mobile app builds for iOS |
| 6 | k8s-node (k3s, Talos) | later | anfs-7f58; k3d and Talos-in-Docker suffice until node-level work |
| 7 | Ceph/ZFS disks | later | Part of pve-node once pmm has extra disks |
| 8 | PXE client | later | metal unit; a machine with no image |
| - | Windows, Android emulator, OPNsense, FreeIPA/Samba AD, a real MTA, an eBPF image, a tuned DB | no | No project needs it, or a container does it (Mailpit, Authentik, Postgres) |
| - | clean-room | exists | anfs-dev, anfs-test-macos, the -netinst images |

**Recommendation:** build app-host, then pve-node, then vyos-router, all in stack's
`machines/images/`. One path: a production footprint locally (useful the day it lands), its real
destination (anfs-cajq publishes app-host's build to a pve-node), and cim's network in front: a
small RWS on one host, to rehearse the first tenant before hardware. Each meets one pmm gap when it
pays for itself: app-host none; pve-node nested virtualization (none on arm64 today; QEMU >= 11.1
and M3+ on a Mac), no reboot between steps (the kernel swap), and L2 networks (Linux hosts only);
vyos-router a new `distro:`. File those as pmm items when the image that needs them is planned.

**Needs the person:**

1. Which host runs the PVE and VyOS lab: a Debian amd64 host with VT-x/AMD-V, nested KVM and
   about 32 GB (three nodes plus a router)? Recommend: Sapphire or the backplane if either fits;
   the Macs only for app-host and an arm64 pve-node experiment.
2. app-host's runtime: Docker Engine (what Kamal drives; the one place anfs would ship Docker) or
   podman (anfs's, but Kamal does not support it remotely)? Recommend Docker Engine, inside the VM
   only.
3. pve-node's build: a `debian-13` child with PVE's apt repo (no pmm code) or PVE's own ISO with
   an `answer.toml` (a new answer-file kind, what the metal unit will want)? Recommend the child
   now, the ISO route with the metal unit.
4. VyOS images: free rolling/Stream pinned in the ISO catalog, a self-built LTS from the stable
   branch, or a subscription? Recommend Stream (quarterly, LTS preview), pinned and mirrored.
5. ci-runner: wait for anfs-tt0e's question 1 (what GitLab is for), or build it for anfs's own
   Linux tests now? Recommend wait.
6. Where they live: stack (beside rails-dev, cim being stack's) or rws's source (RWS's infra)?
   Recommend stack for all three; RWS's machines (the lab's `pmm.yml`) in rws's source, as
   anfs-j9p7 split images and machines.

- 2026-12-17: the person: Proxmox runs on their amd64 machines (about 32 GB RAM, SSDs), which can temporarily join the agent network; not on the Macs.
