---
type: item
id: anfs-jcqz
title: "Lab: VyOS as the lab's router (an automated install, cim's vyos kind)"
kind: plan
state: dropped
unit_id: machine-images
blocked_by_ids: [anfs-xd44]
created_at: "2026-12-17T19:55:35+08:00"
closed_at: "2026-12-17T20:45:24+08:00"
generated: {by: claude-code, at: "2026-12-17T19:54:54+08:00"}
---

# Lab: VyOS as the lab's router (an automated install, cim's vyos kind)

From the person, 2026-12-17: after TrueNAS and Ceph, VyOS: the lab's router, so the cluster's
networks look like production (anfs-k1ur): the nodes' uplink through it, VLANs, NAT, firewall,
DNS forwarding. cim already has a `vyos` kind (stack/cloud-infrastructure-manager,
`kinds/vyos/*.tf`): configure it through that, so the lab exercises cim.

- The install: VyOS's own images. Check first what is available without a subscription (the
  rolling ISO, nightly builds) and whether a qcow2/cloud-init image can be built (the vyos-vm-images
  project) so pmm treats it like a cloud image; else its `install image` is interactive
  (anfs-wvhe's installer driving), or a config.boot on the ISO.
- Where: a machine in the lab's pmm.yml, between a pmm nat network (uplink) and the lab's
  networks, the nodes' default route through it.
- Done when: the nodes reach out only through VyOS, cim's vyos kind applies its config, and a
  reset from snapshot brings it back.

**Through cim** (the person, 2026-12-17; anfs-xd44): network.yml's `vyos` entry. Note cim's design:
VyOS runs as VMs on the cluster's members (`kinds/vyos/*.tf`, `image: {file_id:
"local:import/vyos.qcow2"}`, members on nodes), not as a pmm machine beside them. So the work is:
a VyOS qcow2 cim can import (built how: see the install note above; a pmm image exported is one
route), cim's vyos kind applied on rws-lab (`cim network plan/apply/verify`), and the lab's
networks routed through it. Revise "Where" above to match, or argue for the pmm machine.

**The image (the person, 2026-12-17):** VyOS's source is open (GPL, github.com/vyos), but the
stable LTS images are for subscribers; the free downloads are the rolling nightlies and VyOS
Stream. So the lab builds its own from source: `vyos-build` (its own build container,
privileged: loop devices, chroot), `build-vyos-image` with a flavor that gives a qcow2 if one
does (else the ISO to a qcow2 through a pmm image or vyos-vm-images). Built on node2 (amd64,
Linux, where the lab's images are built), after TrueNAS. To check before building: the branch
(the current LTS line vs current/rolling), the qcow2 route, cloud-init support (so pmm and cim
treat it like a cloud image), and VyOS's trademark/redistribution terms for a self-built image
(private use in the lab is fine as far as known; RWS production use and any sharing need the
terms read). As a pmm image definition (`stack/vyos`) if the build fits pmm's shape, so it is
rebuilt like any image; the qcow2 is what cim's vyos kind imports into Proxmox.

## Log

### 2026-12-17

- state: ready → dropped (claude-code)

- 2026-12-17, node2 probe (vyos-build rolling @ bf73ac8): only `rolling` is public and
  maintained; LTS sources and packages are subscribers' ("Starting with VyOS 1.4, only source code
  and Debian package repositories of the rolling release ... are publicly available");
  sagitta/circinus exist only as `*-public-unmaintained`. One flavor ships (`generic`, ISO); a local
  flavor with `image_format = ["iso","qcow2"]` builds raw then `qemu-img convert` (loop devices);
  no cloud-init flavor. The container (vyos/vyos-build:rolling, 2.2 GB) needs `--privileged` and
  **real root**: rootless podman fails at losetup, `mount -o loop` and mknod. Terms
  (LICENSE.artwork): self-built images "can be freely distributed, but only if you replace the
  branding with your own"; the rolling image's text: no right to the VyOS trademarks in derivative
  works. Nothing built.

**Needs the person:**
1. Where to build (it needs root): (a) inside a pmm VM on node2 (a Debian machine, root in the
   guest, rootful podman there; no root on the host, reproducible as a builder image: recommended);
   (b) rootful podman on node2's host with sudo.
2. Which VyOS for RWS production: rolling built ourselves (unbranded for anything shared), VyOS
   Stream if its terms fit, or an LTS subscription. The lab can use rolling either way; this is
   anfs-k1ur's network point.
- 2026-12-17, the person: the current LTS line; cloud-init yes; `stack/vyos` yes; the qcow2 route
  left to us: a local build flavor with `image_format = ["iso", "qcow2"]` and cloud-init's
  packages and NoCloud datasource (one build, no ISO-to-qcow2 conversion step). Open: the LTS
  line's sources are subscribers' (the probe's quote); public are only `circinus-public-unmaintained`
  (1.5, no fixes) and `rolling`. Asked the person: a subscription, the unmaintained snapshot,
  or rolling for now. Build place: a pmm VM on node2 (root in the guest), unless the person says
  otherwise.
- 2026-12-17, alternatives evaluated (Debian 13 router recommended for lab and production): [anfs-p6yf](anfs-p6yf-router-a-debian-13-router-kind-in-cim.md).

Dropped 2026-12-17: superseded by anfs-p6yf (a Debian 13 router; the person's yes to all nine).
