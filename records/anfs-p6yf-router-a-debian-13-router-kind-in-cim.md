---
type: item
id: anfs-p6yf
title: "Router: a Debian 13 router kind in cim instead of VyOS (alternatives evaluated)"
kind: plan
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-17T20:28:24+08:00"
closed_at: "2026-12-24T17:42:30+08:00"
generated: {by: claude-code, at: "2026-12-17T20:26:27+08:00"}
---

# Router: a Debian 13 router kind in cim instead of VyOS (alternatives evaluated)

## Spec

The person, 2026-12-17: evaluate alternatives to VyOS for RWS's router/firewall. Constraints: no
paid subscriptions (everything free except Claude); the lab is small and needs something working
soon; production must be stable and maintained, with security fixes. VyOS fails this: its
maintained LTS sources and packages are subscribers'; only `rolling` is public and maintained; 1.5
is public only as an unmaintained snapshot; self-built images may not carry VyOS branding when
shared ([anfs-jcqz](anfs-jcqz-lab-vyos-as-the-lab-s-router-an.md)'s log). Recommend a lab choice
and a production choice, and what changes in cim. Focus: replace.

## Plan

The research, with every candidate, the table and sources:
[anfs-p6yf-router-a-debian-13-router-kind-in-cim.research.md](anfs-p6yf-router-a-debian-13-router-kind-in-cim.research.md).

### Verdict

Use **plain Debian 13 as the router, in the lab and in production**: nftables, keepalived (VRRP),
FRR, dnsmasq, WireGuard, built by pmm `from: debian-13` and configured by a new cim kind that
renders files into cloud-init user-data, exactly as `kinds/vyos` renders set commands today.
It is free, in Debian security support to 2028-08 and LTS to 2030-06, already pmm's base image, and
needs no privileged build. cim's router contract is small (a VRRP pair, legs, SNAT, DNAT, ssh,
syslog: about 60 lines of VyOS commands) and nothing in it but the rendering is VyOS-specific.
OPNsense is the strong second (free, patched every two weeks, an API, Ansible and tofu), but it has
no cloud-init, is a FreeBSD installer for pmm, and is mutable state behind an API, against cim's
"rebuilt, never edited". Proxmox SDN (EVPN) can later take tenant routing and SNAT, never the edge
(no DNAT, VIP, VPN). Found on the way: **the vyos kind has no firewall at all**; the new kind adds one.

### The table

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| VyOS LTS / rolling / Stream | LTS paid; rolling no stable line; Stream a preview, ISO only, no fixes (*unsure*) | cim `kinds/vyos`, anfs-jcqz | large (terms) | ignore for prod; drop for lab | fails "free and maintained" |
| OPNsense CE | BSD, 2 majors/yr, ~2-weekly fixes, API, Ansible (`oxlorg.opnsense`), tofu provider | none | medium (pmm: FreeBSD, no cloud-init) | watch (second choice) | best appliance, worst fit to cim's rebuild model |
| pfSense CE | ~1 CE release/yr, no official API | none | large | ignore | slower, less automatable OPNsense |
| OpenWrt x86-64 | only latest series fixed (policy of 2026-12-08), UCI | none | large | ignore | consumer-router OS |
| **Debian 13 + nftables/keepalived/FRR** | fixes to 2028-08, LTS 2030-06, cloud-init | `core/debian-13` (pmm), `roles/` (anfs-vkaq, anfs-xau0) | small (we write the kind) | **adopt** | free, maintained, our base, cim's model unchanged |
| Alpine | main 2 yrs, community 6 months | none | medium | ignore | same as Debian on a base we lack |
| MikroTik CHR | proprietary, free tier upload-capped | none | large | ignore | cap or payment |
| Proxmox SDN | EVPN exit nodes route and SNAT; no DNAT, VRRP, VPN | ctm VXLAN zone (anfs-8om8) | n/a | integrate later | takes tenant routing, not the edge |

### Ideas to lift

1. VyOS's model already in cim, kept: the whole config in user-data, rebuild on change (cim's
   `kinds/vyos`, now `kinds/router`).
2. OPNsense's default policy as the kind's filter: input from the LAN only, forward default drop,
   tenant-to-tenant blocked (lands in `kinds/router`; closes anfs-8om8's isolation drill).
3. Proxmox EVPN's BGP controller peering an external router: the router's FRR as that peer when
   tenants move to EVPN (anfs-8om8's "later").

### What changes in cim (research §4)

- **Stays**: `modules/cloud-vm`, the rolling apply, the gate, network.yml's entry shape and
  schema (members, image, legs, nat, syslog), the routing block and VIP, fixed MACs, VM IDs, the
  guards, the outputs, ctm's legs from `ctm tenant list --json`.
- **Added beside `kinds/vyos`**: `kinds/router/` (same `variables.tf`; renders `.link` files
  naming NICs by MAC, `nftables.conf` with NAT and a filter, `keepalived.conf`, `frr.conf`,
  optional dnsmasq and `wg0`; `commands` becomes `files`/`nft`), its ported `tofu test`, a
  `verify.sh`. A site switches with `kind: vyos` → `kind: router`.
- **A pmm image `stack/router`** (`from: debian-13`: the packages, sysctl, unattended-upgrades for
  the security suite; a shell step, then a `roles/router` role after anfs-xau0).
- **Later**: `kinds/vyos` removed once the router kind passes the lab.

### Our distinct ground, and where we are behind

Ours: one OS for everything, cim's declarative rebuild-on-change router, ctm-driven legs. Behind:
no GUI, no tested VRRP/NAT/filter templates yet (VyOS gave those as one CLI), no conntrack sync.

### Risks

We own five daemons' interplay (VIP moves while SNAT targets it): tested by `tofu test`, `verify.sh`
and anfs-k1ur's "router down" drill. Unattended upgrades flap a member: security suite only,
members staggered. Failover drops open connections without conntrackd (as today). Unsure points are
marked in the research (Stream's fix policy, OPNsense's window, package versions).

Was needed from the person: the numbered recommendations (2026-12-17: yes to all nine). "Yes to all" is a valid answer.

1. **Production router.** Debian 13 (nftables, keepalived, FRR) as cim's router; or OPNsense CE;
   or a VyOS LTS subscription. Recommendation: Debian 13.
2. **Lab router.** The same Debian router on node2's lab, one member first, then the pair; anfs-jcqz's
   VyOS build is not done. Or VyOS rolling for the lab only. Recommendation: Debian, same as
   production (faster too: no privileged build).
3. **cim.** A new kind `kinds/router` beside `kinds/vyos`, same entry schema and outputs; vyos kept
   until the router passes the lab, then removed. Or rewrite `kinds/vyos` in place.
   Recommendation: a new kind named `router`.
4. **Config model.** Per-site config rendered by the kind into cloud-init `write_files`, the VM
   rebuilt on change; the image's static part (packages, sysctl, services) by pmm, as a `roles/router`
   role once anfs-xau0 lands. Or Ansible applying the site config to running routers.
   Recommendation: rendered files, rebuild on change (cim's model).
5. **A firewall in the kind.** Input from the LAN only, forward default drop, tenant-to-tenant
   dropped, NAT'd flows allowed, extra rules as an input. Recommendation: yes (the vyos kind has none).
6. **Security updates.** unattended-upgrades for the security suite on the running routers,
   members staggered, plus an image rebuild per Debian point release with a rolling replace.
   Recommendation: both.
7. **DHCP, DNS, VPN.** v1: no DHCP (ctm gives static addresses by cloud-init), dnsmasq as a DNS
   forwarder on legs, WireGuard for admin access (anfs-k1ur point 4) as an optional input with keys
   from vsm. Recommendation: yes.
8. **Proxmox SDN.** Keep ctm's VXLAN VNets with router legs in v1; EVPN later with the router's FRR as
   the nodes' BGP peer. SDN does not replace the edge. Recommendation: yes.
9. **Items.** Mark anfs-jcqz dropped (superseded by this), reword anfs-k1ur point 4 to "the router
   (Debian)", and file the follow-ups below. Recommendation: yes.

### Follow-ups proposed (not filed)

- task, machine-images: the `stack/router` pmm image (`from: debian-13`), exported to a qcow2.
- task, deploy: cim `kinds/router` (schema of vyos, templates, filter, tests, `verify.sh`), then a
  lab run on rws-lab (after anfs-xd44).
- task, deploy: WireGuard and dnsmasq inputs of the router kind.
- idea, deploy: remove `kinds/vyos` after the router kind's lab run.
- idea, deploy: EVPN zones with the router as BGP peer (with ctm's EVPN "later").

### Follow

For anfs-pu32: "follow OPNsense: the free fallback router; watch for cloud-init or a declarative
config import". Proposed, not written there.

### Sources

In the research file's Sources (read 2026-12-17). Not verified: openwrt.org (refused the
automated fetch), MikroTik's licence page and the OPNsense forum (search excerpts only), VyOS
Stream's security-fix policy (a search excerpt), package versions in trixie.

Closed done by the coordinator (2026-12-24, triage of the ready items): a Debian 13 router kind instead of VyOS: Done: extensions c02ced0 (cim 0.9.0 kinds/router), 1500802 (images/router).

## Log

### 2026-12-24

- state: ready → done (claude-code)
