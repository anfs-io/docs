---
type: item
id: anfs-ng4d3
title: "pcm-dnsmasq: the site's DNS from stack's dnsmasq container, names from the inventory"
kind: plan
state: draft
unit: deploy
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T09:41:53+08:00"}
---

# pcm-dnsmasq: the site's DNS from stack's dnsmasq container, names from the inventory

The person's direction (2026-12-18). Three dnsmasqs today, none of them the site's DNS by design:

| Which | Where | Does |
|---|---|---|
| `containers/dnsmasq` 0.2.0 (stack) | no cim kind runs it | built for the site's names and proxy DHCP, config written by cim into `dnsmasq.d/` |
| the router image's dnsmasq | `kinds/router` with `dnsmasq: true` | the legs' DNS forwarder to `lan.dns`, no DHCP |
| libvirt's (pmm-network) | the lab's pmm networks | DHCP and DNS for those networks |

The hosts' resolvers role points every Debian/Proxmox host at `lan_dns` (group_vars).

**Plan:**
1. A cim kind `pcm-dnsmasq` (like `pcm-openbao`): `{kind: pcm-dnsmasq, host: <site host>, listen:
   <address>}`. It writes `dnsmasq.d/cim.conf` from the inventory: an A record per host
   (`<name>.<site_domain>` -> `target_ip`), the services' names (a service's `names:`/`listen:`,
   the NAS, the router's shared address), `server=` the upstream forwarders (a new `upstream_dns`,
   or the site's current `lan_dns` before it), `domain`, `local=/<site_domain>/`, bound to
   `listen:` only. Sets `DNSMASQ_DNS_PORT=53` and the unprivileged-port sysctl through the hosts
   layer (declared, not by hand); restart policy `always` (anfs-m8dwu).
2. Plan/apply/verify: verify asks it for every host's name and an outside name.
3. `lan_dns` then names it; the router's dnsmasq keeps forwarding, now to it; libvirt's dnsmasq
   stays the pmm networks' DHCP only.
4. Proxy DHCP and PXE (netboot) stay off; a later item.

*Unsure:* whether the lab's `lan_dns` today is libvirt's 10.40.0.1 (asked node2); a second
instance for HA (two hosts, both in `lan_dns`).

**Done when:** on node2's lab, `cim service apply dnsmasq`, then `lan_dns` pointed at it and
`cim host apply`: every host resolves every other by its FQDN, and outside names still resolve.
