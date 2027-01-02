---
type: item
id: anfs-ng4d3
title: "pcm-dnsmasq: the site's DNS from stack's dnsmasq container, names from the inventory"
kind: plan
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-18T09:41:57+08:00"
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

## Log

### 2026-12-18

Built: stack@1879db5, cim 0.13.0. `kinds/pcm-dnsmasq` (a playbook, modelled on pcm-openbao):
`{kind: pcm-dnsmasq, host, listen, upstream?, port?, lookup?}` writes `dnsmasq.d/cim.conf` (bound
to `listen` alone, `no-resolv`, `server=` per upstream, `domain=`, `local=/<site_domain>/`, a
`host-record` per inventory host, per VM network entries put on the LAN, per router at its shared
address, per service's `listen`/`address` under its entry name and `names:`). `upstream` defaults
to `lan_dns` as it is (the plan's "new `upstream_dns`" became the entry's `upstream:`); `listen`
itself as an upstream is refused. play.sh gives this kind alone `entries.json` (in its fingerprint).
The sysctl is the hosts layer's new `roles/unprivileged_ports` (drop-in, `sysctl -p`), included by
the kind's apply. `containers/dnsmasq` 0.3.0: `restart: always`. pcm down then up on a changed config.

Deviation (node2's lab facts): libvirt's dnsmasq holds 10.40.0.1:53 and 10.41.0.1:53, so the kind
refuses, naming the holder, a `listen` whose port another process holds (plan, apply, verify; from
/proc/net, no root). The README's two ways out: another address of node2's on the LAN, or
`<dns enable='no'/>` on the pmm network (a pmm change in core, not made: a follow-up).

Tests in cim's bench (`-f pcm-dnsmasq`): 3 pass, the 2 real-play tests skip (no cim venv in the
bench, as pcm-openbao's); the playbook itself is unproven until node2 runs them
(`CIM_TEST_VENV`) or applies it on the lab. Done-when still waits on node2.
- 2026-12-18, scope (the person): this is the site's DNS, outside the cluster: the infrastructure's
  names (site host, Proxmox nodes, NAS, router, OpenBao, telemetry, authentik's admin), for cim,
  Ansible, Proxmox and the operator; it runs off the cluster, up before it. DNS inside the cluster
  (tenants' VMs and services on the router's legs) is another service with other consumers: the
  router's dnsmasq today, a later item. Never serve the site's DNS from a VM on the cluster (a cold
  start would need itself). In the lab libvirt's dnsmasq blurs the two; a real site has no libvirt.
- 2026-12-18, the lab's plan (the person: match a real site): libvirt's DNS off on pmm-pve_mgmt
  (a pmm option, in progress), pcm-dnsmasq on 10.40.0.1 with `upstream: [172.31.1.1]`, node2's
  own resolver (its uplink gateway on enp2s0; static resolv.conf, `search sg.rws.internal`), as
  a real site forwards to its ISP's or public resolvers.
- 2026-12-18, proven on node2 (cim 0.13.0, dnsmasq 0.3.0, pmm 0.20.0): pcm-dnsmasq on
  10.40.0.1:53 (udp, tcp), 10 names in lab.internal, forwarding to 172.31.1.1; plan, apply,
  replan no changes, verify. pve1-3's leases and resolv.conf name 10.40.0.1; every layer plans no
  changes and verifies. Findings: the unprivileged-port sysctl now in two files (anfs-c7p4c);
  authentik has no record, because it is not a cim service (anfs-hor0l); the NAS is
  `nas.lab.internal` (its entry name), not `truenas`.
