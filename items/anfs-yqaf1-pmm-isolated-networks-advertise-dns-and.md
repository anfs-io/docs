---
type: item
id: anfs-yqaf1
title: "pmm: isolated networks advertise DNS and a gateway; guests with DHCP on every NIC take them"
kind: bug
state: draft
unit_id: machine-images
name: cave
created_at: "2026-12-18T00:03:04+08:00"
generated: {by: claude-code, at: "2026-12-18T00:02:41+08:00"}
---

# pmm: isolated networks advertise DNS and a gateway; guests with DHCP on every NIC take them

Found on node2, 2026-12-17 (anfs-gw0g): pve1-3's /etc/resolv.conf had only `nameserver
10.41.0.1`, the libvirt dnsmasq of the lab's isolated storage network. pmm's rule is DHCP on every
NIC (the images, `defaults/proxmox-first-boot.sh`), and `net_xml` (core
`packages/pmm/home/.local/lib/pmm/network.sh`) gives a `kind: isolated` network the same
`<ip><dhcp>` as a nat one, so its dnsmasq answers DHCP with itself as the resolver; the last lease
wins resolv.conf, and that resolver reaches nothing (apt resolved no name). A guest can take a
default route through the isolated leg the same way, if the lease carries one.

cim now sets each host's resolvers from the site's `lan_dns` and keeps the DHCP clients off
resolv.conf (stack, cim 0.8.1), so the lab works; any other pmm guest on an isolated network still
gets this.

**Proposal** (not done here: core is someone else's now): for `kind: isolated`, `net_xml` writes
`<dns enable='no'/>` (no resolver on the network, so none is advertised) and no gateway option
(libvirt's `<dhcp>` with dnsmasq's option 3 empty, or whatever libvirt's version offers: check
what an isolated network's lease carries today with `dhcpcd -U <nic>` in a guest). An isolated
network keeps DHCP for its addresses (the reservations). Test: a guest on a nat and an isolated
network resolves and routes through the nat one only; `pmm network show` says it.
