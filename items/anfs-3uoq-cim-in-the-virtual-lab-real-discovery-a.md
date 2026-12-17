---
type: item
id: anfs-3uoq
title: "cim in the virtual lab: real discovery, a qemu out-of-band adapter, answers by MAC"
kind: plan
state: draft
unit: machine-images
after: [anfs-whxu]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T19:43:27+08:00"}
---

# cim in the virtual lab: real discovery, a qemu out-of-band adapter, answers by MAC

From the person, 2026-12-17: once the lab's installs are proven on node2 (anfs-whxu, anfs-6do3,
anfs-ug4q), refactor cim (stack/cloud-infrastructure-manager) against it, so its workflows and
commands are exercised end to end in a virtual lab before real hardware. cim should build the
installers' answer files (Proxmox's answer.toml) and put them on the media, and discover devices
to provision; the person's idea for the lab: emulate nmap's results behind an adapter.

## Proposal (to be agreed)

1. **Discovery is real, not spoofed.** cim's discovery is an ARP scan of the site's LAN from a
   machine on it (`nmap -sn -PR`, discover.sh), and it already reads saved output (the test
   seam). In the lab, cim runs on a backplane VM on the lab's `mgmt` network, and the blank nodes
   are real MACs on a real bridge: nmap finds them as it would metal. The saved-output seam stays
   for bats.
2. **The adapter is out-of-band control**, which a VM cannot fake by being on the network: mount
   media, power on/off/cycle, see the screen. Today it is PiKVM (msd, kvmd) plus Ventoy. An
   interface (`oob: pikvm|qemu|ipmi|redfish`): the qemu one drives pmm (`pmm up --media`, QMP
   power and screendump; anfs-wvhe's typing). Same cim commands, the lab or the rack.
3. **Proxmox answers by MAC.** `prepare-iso --fetch-from http`: one installer ISO for every node,
   the answer served per node (matched on MAC, from hosts.yml and discovery) by the backplane. cim
   owns the per-node answer (hostname, disk, network, root key); pmm's embedded answer stays for
   image builds. What both render is a shared library (roles/ or lib/anfs), not two copies (the
   naming model, anfs-vkaq; anfs-xau0).
4. **The lab's site**: a cim site whose hosts.yml is the lab's three nodes plus TrueNAS (MACs
   pinned in pmm.yml so they are known in advance): `device discover` → `define` → `prepare`
   (media via the qemu adapter) → `enroll` → `cluster apply`, the whole path; `pmm snapshot` of
   blank nodes to reset and run it again. A lab run is cim's e2e.
5. **What stays out of the lab**: PiKVM's and Ventoy's own code paths, the real switch/router
   (network.yml's vyos: a VyOS VM is possible later). Say so in cim's README.

Steps once agreed: 1 the backplane VM in the lab's pmm.yml; 2 the oob interface with pikvm as the
first implementation (no behaviour change); 3 the qemu implementation; 4 the HTTP answer route;
5 the lab site and a scripted run.
