---
type: item
id: anfs-ug4q
title: "Lab: a TrueNAS SCALE VM as the lab's NAS (shared storage for migration)"
kind: plan
state: ready
unit_id: machine-images
priority: 1
blocked_by_ids: [anfs-whxu]
name: hourglass
created_at: "2026-12-17T19:38:17+08:00"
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

## Log

- 2026-12-17, node2 probe: TrueNAS 27.0.1 (SCALE is just "TrueNAS" since 26; last SCALE-named
  25.10.9), https://download.truenas.com/TrueNAS-27/27.0.1/TrueNAS-27.0.1.iso, sha256
  d12b027bd75e93bed0bd98b4f3d7baec2e23a5a7c1780430fe28c5dd58de4502. A blank pmm machine with it as
  media boots (SeaBIOS; vda bootindex 0, the CD 1); GRUB on VGA and serial, a "115200 baud" entry,
  15 s; the text installer on serial too. The installer API (anfs-wvhe): `python3 -m
  truenas_installer --server`, aiohttp 0.0.0.0:8080 `/ws`, JSON-RPC 2.0, DHCP on every NIC (10.40.0.2
  on pve_mgmt). Methods: is_adopted, adopt (returns a key; then authenticate(key) for all but
  is_adopted/authenticate), system_info, list_disks (vda, vdb, vdc; serials only in lsblk),
  list_network_interfaces, install {disks[], set_pmbr, authentication {username truenas_admin|root,
  password ≥6} | null, wipe_disks[]?, post_install.network_interfaces[]?} with
  `installation_progress` notifications, power. Under BIOS set_pmbr is the "Legacy Boot" question.
  No answer file, no preseed, no env.
- 2026-12-17, node2: installed through the API (a stdlib websocket client; adopt, authenticate,
  install {disks [vda], set_pmbr false, truenas_admin, enp0s3 dhcp}) in 74.5 s; `reboot` rebooted
  (a project machine has no -no-reboot), the disk booted before the CD; web UI and
  `/api/versions` (v25.04.0..v27.0.0) at 10.40.0.2 ~60 s after boot. The admin password is
  node2's `~/lab/truenas/admin-password` (0600, never printed). Snapshot `installed`. Notes: .2 is
  pmm's lowest free reservation on pve_mgmt (pin `ipv4_address: 10.40.0.20` in pmm.yml when it
  joins the lab's file); `pmm down` took 62 s (TrueNAS's shutdown); the web UI login itself not
  yet tried. Step 3 done by hand; anfs-wvhe's `truenas` installer kind makes it an image.
