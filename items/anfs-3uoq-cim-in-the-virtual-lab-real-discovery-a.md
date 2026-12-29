---
type: item
id: anfs-3uoq
title: "cim in the virtual lab: real discovery, a qemu out-of-band adapter, answers by MAC"
kind: plan
state: dropped
unit_id: machine-images
blocked_by_ids: [anfs-k1ur]
tags: [deferred, zero-to-hero]
name: landmark
created_at: "2026-12-17T19:43:40+08:00"
closed_at: "2026-12-29T10:03:35+08:00"
generated: {by: claude-code, at: "2026-12-17T19:43:27+08:00"}
---

# cim in the virtual lab: real discovery, a qemu out-of-band adapter, answers by MAC

From the person, 2026-12-17: once the lab's installs are proven on node2 (anfs-whxu, anfs-6do3,
anfs-ug4q), refactor cim (stack/cloud-infrastructure-manager) against it, so its workflows and
commands are exercised end to end in a virtual lab before real hardware. cim should build the
installers' answer files (Proxmox's answer.toml) and put them on the media, and discover devices
to provision; the person's idea for the lab: emulate nmap's results behind an adapter.

## Correction from the person (2026-12-17): from bare metal, no running VMs

The point is the whole path from a machine with no OS to a ready node: cim discovers it, powers or
reboots it over the network if it can, it PXE boots (netboot.xyz's container: TFTP and its menu)
into an installer that answers itself, and cim enrolls and clusters it. In the lab the nodes are
therefore blank VMs (empty disks, no image) that PXE boot; nothing is pre-installed. The proposal
below is rewritten for that.

## Proposal (to be agreed)

1. **Blank VMs that netboot.** A pmm machine with no image and no media whose empty disk falls
   through to its NIC's iPXE ROM (node2 already saw it: "iPXE ... Nothing to boot"). pmm today
   wants `media:` for a blank machine: allow none (or `boot: [disk, network]`), and fix the boot
   order so the disk boots once installed.
2. **DHCP as on a real site.** The site's router keeps its DHCP (in the lab: libvirt's dnsmasq on
   `mgmt`); cim's backplane adds **proxy DHCP** (dnsmasq `dhcp-range=...,proxy`) for the boot
   options and netboot.xyz for TFTP/HTTP, so cim never takes over a site's DHCP. The same in the
   lab and the rack.
3. **Discovery is real.** A powered-on blank node is a MAC on the wire (its PXE ROM's DHCP);
   cim's ARP scan (or the proxy DHCP's log, which sees MACs before any OS) finds it. No nmap
   emulation needed; the saved-output seam stays for bats.
4. **Power over the network is the adapter** (`oob:`):
   - `wol`: Wake-on-LAN, power on only (no reset, no off); what most small machines have.
   - `ipmi` / `redfish`: a BMC: on, off, reset, boot-once-from-network (servers).
   - `pikvm`: ATX control plus virtual media (today's path).
   - `none`: a person presses the button; cim waits for the MAC.
   Forcing a reboot of a machine with no BMC and no OS is not possible over the network; with an
   OS, ssh. In the lab: emulate the real protocols against pmm, not a cim-only fake: a WoL
   listener on the host (MAC → `pmm up <machine>`; libvirt-wakeonlan is the prior art), and a
   Redfish emulator (OpenStack's sushy-tools / virtualbmc do this for libvirt VMs: check whether
   a pmm driver or shim is small) for on/off/reset/boot-from-network. cim then speaks WoL and
   Redfish in both places.
5. **Answers per node.** The installer fetches its answer over HTTP from the backplane, by MAC:
   Debian's preseed (`url=`), Proxmox's auto-install (`--fetch-from http`; check how Proxmox VE
   netboots: its ISO is not a PXE image out of the box, netboot.xyz's entry or an iPXE
   ISO-in-memory route), TrueNAS (anfs-ug4q/anfs-wvhe). cim renders them (hosts.yml plus
   discovery); what pmm's image builds render is a shared library, not a copy (anfs-vkaq,
   anfs-xau0).
6. **The lab's site**: three blank Proxmox nodes (MACs pinned in pmm.yml) and TrueNAS, the backplane
   VM (proxy DHCP, netboot.xyz, the answer server, cim): `device discover` → `define` → power on
   (WoL/Redfish emulator) → PXE → unattended install → `enroll` → `cluster apply`. Reset: the
   nodes' empty-disk snapshots. A lab run is cim's e2e.
7. **Out of the lab**: PiKVM's and Ventoy's own code, a real BMC's quirks, the real router (a
   VyOS VM later).

Steps once agreed: 1 pmm blank machines that netboot; 2 the backplane VM with proxy DHCP and
netboot.xyz booting a blank VM into a Debian netinst by hand; 3 the answer server; 4 the oob
interface (pikvm first, no behaviour change), then wol and redfish with the lab's emulators;
5 Proxmox by PXE; 6 the lab site and a scripted run.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-1d0u (the person, 2026-12-29: rws/technical takes over the PXE, zero-to-hero and lab work); closed here as moved.
