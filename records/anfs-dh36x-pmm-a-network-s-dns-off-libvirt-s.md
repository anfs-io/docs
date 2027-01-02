---
type: item
id: anfs-dh36x
title: "pmm: a network's DNS off (libvirt's dnsmasq DHCP only), so the site's DNS can hold the gateway's :53"
kind: task
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-18T10:00:33+08:00"
generated: {by: claude-code, at: "2026-12-18T10:00:11+08:00"}
---

# pmm: a network's DNS off (libvirt's dnsmasq DHCP only), so the site's DNS can hold the gateway's :53

The person's direction (2026-12-18). On node2's lab, libvirt's dnsmasq for pmm-pve_mgmt answers
10.40.0.1:53 (bind-dynamic), so cim's pcm-dnsmasq (anfs-ng4d3) cannot listen on the gateway as a
real site's DNS would. This item unblocks ng4d3's lab plan.

**What libvirt and dnsmasq do** (libvirt master `bridge_driver.c`, dnsmasq `rfc2131.c`):
`<dns enable='no'/>` makes libvirt write `port=0` and none of its DNS settings (addn-hosts,
forwarders); DHCP stays. dnsmasq advertises itself as DHCP option 6 only when its port is 53, and
libvirt adds no option 6, so with DNS off the leases name no DNS server at all. `domain=` (option
15) is still written. So the option must also set what DHCP hands out:
`dhcp-option=option:dns-server,<addr>[,...]` through libvirt's dnsmasq namespace
(`xmlns:dnsmasq='http://libvirt.org/schemas/network/dnsmasq/1.0'`, `<dnsmasq:options>`, since
libvirt 5.6), defaulting to the network's host address (where the site's DNS will listen).

**Plan:** a nat or isolated network's `dns: false` (host networks.yml and a project's
`networks:`), with an optional `dns_servers:` (an address or a list; default the host address).
`pmm validate` checks it. A new network is defined with it; an installed one whose DNS differs
is redefined (its uuid, bridge MAC and DHCP reservations kept) and restarted at `pmm up` (and
`pmm network install`), only when its DNS setting changed, and not while a machine on it runs
(a restart deletes the bridge, and qemu's taps are not attached to the new one): it says which to
`pmm down` and applies at the next up. validate warns of a pending change. macOS: networks are
Linux-only already. pmm 0.20.0.

**Done when:** a second `pmm up` changes nothing; on node2, pmm-pve_mgmt has `<dns enable='no'/>`,
nothing of libvirt's holds 10.40.0.1:53, and leases name 10.40.0.1 as DNS.

## Log

### 2026-12-18

Built in core@223079c (pmm 0.20.0): `dns: false` and `dns_servers:` as planned; validate, show
(`dns`, `dns_servers`), `pmm help networks`, AGENTS.md. Tests: network.bats 18/18 (3 new) and
project.bats's init test, on macOS with the virsh stub; nothing run against a real libvirt.
**Needs the person:** on node2, `dns: false` on the pve project's `mgmt` network (`name:
pve_mgmt`) in `~/lab/pve/pmm.yml`; `pmm down` every machine on pve_mgmt (pve1-3, and the truenas
project's NAS), then `pmm up` (the first up restarts pmm-pve_mgmt); check `virsh net-dumpxml
pmm-pve_mgmt` has `<dns enable='no'/>` and `ss -lunp 'sport = 53'` shows nothing of libvirt's on
10.40.0.1.
- 2026-12-18, proven on node2: pve_mgmt `dns: false`, redefined with reservations kept;
  `<dns enable='no'/>` plus dns-server 10.40.0.1; libvirt's dnsmasq DHCP only. Finding: a
  project's network can't be applied without starting a machine (anfs-6zwvq).
