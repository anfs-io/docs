---
type: item
id: anfs-ug4q
title: "Lab: a TrueNAS SCALE VM as the lab's NAS (shared storage for migration)"
kind: plan
state: ready
unit: machine-images
priority: 1
after: [anfs-whxu]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T19:37:54+08:00"}
---

# Lab: a TrueNAS SCALE VM as the lab's NAS (shared storage for migration)

From the person, 2026-12-17: run TrueNAS SCALE as a VM on node2 beside the 3-node Proxmox lab
(anfs-whxu, stage 1), so the lab has a NAS: ZFS on the NAS as the backing store, for testing
cim, ctm and VM migrations.

## Shape

- A fourth machine in the lab's `pmm.yml` (a sibling of the Proxmox nodes, not nested in one):
  on `mgmt` at a fixed address (10.40.0.20), 8G RAM (TrueNAS's minimum), 2 cpus, a boot disk and
  `disks:` for the pool (two 64G: a mirror; pmm gives each a serial, which TrueNAS wants).
- The nodes mount its shares as shared storage (NFS first, then iSCSI): what live migration
  between nodes needs. Proxmox's ZFS-over-iSCSI against TrueNAS used to need a third-party
  plugin: check its state now, and prefer what Proxmox does alone.
- Memory: the lab is ~21G; with TrueNAS ~29G. node2's preflight (anfs-whxu stage 1) says what
  fits; else nodes at 6G, or TrueNAS replaces Ceph as stage 2's shared storage.

## Steps

1. Check (not assume) whether TrueNAS SCALE's installer has any unattended route (an answer
   file, a preseed, a serial console it can be driven on). Record the finding here.
2. An ISO entry in stack's `isos/isos.yml` (TrueNAS SCALE, its current release, pinned sha256).
3. The machine: blank (no `image:`), the ISO as `media:`, the disks. Install it once by hand
   (`pmm up --gui`, VNC) on node2 (the person, or an agent through anfs-wvhe when that lands),
   then `pmm snapshot create truenas installed`: a reset gives a clean NAS.
4. The pool, the datasets, the NFS/iSCSI shares and an API key, through TrueNAS's API (the
   JSON-RPC websocket API; REST is deprecated in recent releases: check): ctm/cim's first real
   target. Look for an existing Ansible collection before writing calls by hand (roles/, anfs-xau0).
5. In the lab: each node adds the NFS share as storage; migrate a guest between nodes with its
   disk on the NAS (live), then with local-zfs (storage migration) for comparison.

When the installer can be driven (anfs-wvhe), the machine becomes an image (`stack/truenas`)
built like any other, and step 3's hand install goes away.

**Step 4 is cim's** (the person, 2026-12-17; anfs-xd44): the pool, datasets and shares come from
cim's cluster.yml `storage:` (what its header already plans), applied by `cim cluster apply`
through TrueNAS's API, not by an agent's calls.
