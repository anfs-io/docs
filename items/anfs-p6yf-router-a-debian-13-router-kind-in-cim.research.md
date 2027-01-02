---
type: document
kind: research
created_at: "2026-12-17T20:28:24+08:00"
---

# anfs-p6yf: the router, alternatives to VyOS (research)

Item: [anfs-p6yf](anfs-p6yf-router-a-debian-13-router-kind-in-cim.md). Written 2026-12-17.

Baseline: [anfs-jcqz](anfs-jcqz-lab-vyos-as-the-lab-s-router-an.md) (VyOS, node2's probe log),
[anfs-whxu research §4.3 and §4.10](anfs-whxu-dev-service-vm-candidates.research.md) (the router
is a VM; OPNsense/pfSense "no" because "cim chose VyOS"), [anfs-8om8's research §3, §4.1](anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.research.md)
(tenants as VXLAN VNets, router legs from `ctm tenant list --json`), [anfs-k1ur](anfs-k1ur-rws-production-cluster-what-the-lab-must.md)
point 4, [anfs-vkaq](anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.md) (the `roles/` kind),
and cim's `kinds/vyos/*.tf` (stack/packages/cloud-infrastructure-manager 0.5.0).

What changed since the baseline: anfs-whxu dismissed the alternatives only because cim had chosen
VyOS. VyOS now fails the person's constraint (2026-12-17): no paid subscriptions, production must
be maintained with security fixes. Only VyOS `rolling` is public and maintained; LTS is
subscribers'; 1.5 is public only as an unmaintained snapshot (anfs-jcqz's log).

## 1. What cim's router kind actually does (the contract any replacement meets)

Read from `kinds/vyos/main.tf`, `variables.tf`, `outputs.tf`, `templates/user-data.tftpl`,
`kinds/modules/cloud-vm/main.tf`, `skel/site/network.yml`:

- **Shape**: one VM or a VRRP pair (`members: {vyos1: {node}, vyos2: {node}}`), on two nodes
  (a guard refuses a pair on one node), from a qcow2 already imported (`file_id`) or downloaded
  (`url`), through the shared `modules/cloud-vm` (bpg/proxmox).
- **Config model**: the whole configuration is cloud-init user-data (`vyos_config_commands`). A
  change is a new user-data, so a **new VM**: cim rebuilds members one at a time and the pair holds
  the VIP meanwhile. Nothing is edited in place.
- **Addresses**: the LAN's routing block (`.40` VIP, `.41`/`.42` members), fixed MACs derived from
  site/name/NIC, VM IDs from the address.
- **eth0 (LAN)**: address, MTU, VRRP group `LAN` (priority 200/100, unicast to the peer in a pair)
  holding the VIP **and every exposed address**.
- **eth1.. (legs)**: one per tenant network or SDN transit: address, MTU (default `tenant_mtu`
  1450), its own VRRP group and VIP, static routes. All groups in one sync group.
- **NAT**: SNAT of the tenant supernet (or `nat.source`) out eth0 to the VIP; DNAT of exposed-block
  addresses (optionally per port) to tenant addresses.
- **System**: domain, name servers, default route, ssh keys-only for the automation user, remote
  syslog. A free-form `commands` list appended.
- **Outputs**: `gateway`, `members`, `lan_hosts`, `legs`, `exposed`, `commands`.
- **Not there**: any **firewall** (no filter rules at all: tenant-to-tenant traffic is routed
  freely, which anfs-8om8's isolation drill "lgat's guests cannot reach acme's (the router's
  firewall)" needs), DHCP, a DNS forwarder for tenants, WireGuard, BGP. So "replace VyOS" means
  replace ~60 lines of set commands, not a large surface.

Nothing in this contract is VyOS-specific except the rendering of the config (set commands) and
the image. That is the main finding: the kind's schema, guards, outputs, the cloud-vm module and
cim's rolling apply all carry over.

## 2. The candidates

Sources were read 2026-12-17. *Unsure* marks what could not be read from a primary source.

### 2.1 VyOS (rolling, Stream, LTS): the baseline

- Licence: GPL source; LTS images for subscribers, contributors and "VyOS for Good"; self-builds
  "can be freely distributed, but only if you replace the branding" (LICENSE.artwork, anfs-jcqz).
- Rolling: nightly, public, maintained, no stability promise. The 2018 release-model post calls
  rolling fit for "non-critical production use".
- **Stream**: "a technology preview and a quality gate for the upcoming LTS release", quarterly
  "while a new LTS branch is in active development" (vyos.net/get/stream). Latest listed: 2026.11.
  Download: a generic amd64 ISO only, no qcow2, no cloud-init image. No statement of security
  fixes on the page; a search excerpt attributed to the VyOS blog says "We do not provide
  emergency bug fixes or security patches for it" (*unsure*: the post itself not located). No
  licence or use terms on the page. 1.5 LTS went GA 2026-03-31 (docs history page, via search).
- Automation: excellent (cloud-init `vyos_config_commands`, an HTTP API, Ansible `vyos.vyos`).
- **Verdict: fails the constraint for production.** Stream is a preview without fixes; rolling has
  no stable line; LTS costs. Building the 1.5 snapshot gets no fixes. Lab-only at best, and even
  there it costs a privileged build (anfs-jcqz) the Debian route does not.

### 2.2 OPNsense (Community Edition)

- Licence: BSD-2-Clause, free. Deciso sells a Business Edition (26.10 BE is based on 26.7.7 CE).
- Cadence: two majors a year, January and July, "firm release dates" (roadmap); 26.7 on FreeBSD
  15.1 (2026-07-15), then 26.7.1-26.7.11 between 2026-07-21 and 2026-12-08, about every two weeks,
  most carrying OPNsense and FreeBSD security advisories (CE_26.7 notes). Only the current series
  is maintained: 25.1's last minor was its EoL before 25.7 (heise, via search). So an upgrade to a
  new major every six months is mandatory. Official support window per series: *unsure* (not stated
  on the pages read).
- Automation: a REST API for most of the GUI; Ansible collection `oxlorg.opnsense`
  (github.com/O-X-L/ansible-opnsense, GPL-3.0, 519 stars, release 26.7.11 on 2026-12-16, read from
  the GitHub API); OpenTofu/Terraform provider `browningluke/opnsense` (MPL-2.0, pushed
  2026-12-16; its coverage of NAT/CARP not checked, *unsure*).
- Install: ISO/img installers, amd64 only. **No cloud-init**; the forum's answers are "import
  config.xml during the interactive install" or a home-made service replacing `/conf/config.xml`
  (forum.opnsense.org topics 47386, 42517). For pmm this is a new distro (FreeBSD) driven through
  the installer (anfs-wvhe) plus a config import: real pmm work.
- Features: CARP (its VRRP), pf NAT, a strong firewall and GUI, FRR plugin (`os-frr`: BGP, OSPF;
  EVPN type-5 *unsure*), WireGuard built in, Unbound, Dnsmasq and Kea.
- Resources: about 2 vCPU, 4 GB, 20 GB recommended (*unsure*, from memory).
- Fit: the best free appliance, and a GUI helps a small team. But its configuration is mutable
  state behind an API, which breaks cim's "rebuilt, never edited" model, and the image is the
  hardest of all candidates to build unattended.
- **Verdict: second choice**, if the person wants a GUI firewall more than one OS for everything.

### 2.3 pfSense CE

- Licence: Apache-2.0 source (*unsure*, from memory); Netgate steers features to Plus.
- Cadence: CE 2.8.1 (2025-09-04), then nothing until 2.9.0 (2026-08-20), 2.9.1 and 2.9.2
  (2026-11); "Supported" only for 2.9.x; no stated CE support window or schedule (Netgate's versions
  page). About one CE release a year.
- Automation: no official REST API in CE (a third-party package, pfrest); no cloud-init.
- **Verdict: ignore.** Slower, less automatable OPNsense with a vendor upsell.

### 2.4 OpenWrt x86-64

- Licence: GPL-2.0, free. Stable 25.12.6 (2026-10-18), old-stable 24.10.8 (downloads.openwrt.org).
- **Policy change 2026-12-08**: only one stable series is maintained, fixes until the next major
  (expected 2027-02); before, at least a year or six months past the next (ghacks, linuxiac,
  reporting the maintainer's announcement; openwrt.org refused the automated fetch, *unsure* of
  exact wording).
- Automation: UCI config, ubus/rpcd; Ansible community roles only; no cloud-init image (*unsure*).
  keepalived and FRR exist as packages.
- Fit: a consumer-router OS; a datacenter VRRP pair with BGP is off its main road.
- **Verdict: ignore.**

### 2.5 Debian 13 with nftables, keepalived, FRR, dnsmasq/Kea, WireGuard

- Licence: all free (DFSG). Every component is a Debian package in main (*unsure* of the exact
  trixie versions; not checked), so the Debian security team covers it.
- Support: Debian 13 released 2025-08-09, 13.8 on 2026-11-21; full security support until
  **2028-08-09**, LTS until **2030-06-30** (debian.org/releases/trixie). Then Debian 14, an
  in-place `apt` upgrade or, in cim's model, a new image.
- Automation: cloud-init native; `core/debian-13` (Debian's generic cloud image, cloud-init built
  in) is already pmm's base image, arm64 and amd64. Every config file is plain text, so cim's kind
  renders them (`write_files`) exactly as it renders VyOS's set commands today. Ansible roles for
  the image's static part fit `roles/` (anfs-vkaq, slice anfs-xau0).
- Features: nftables (filter, SNAT/masquerade, DNAT, sets), keepalived (VRRP with unicast peers,
  sync groups, notify scripts), FRR (BGP incl. EVPN, OSPF, BFD), dnsmasq or Kea (DHCP), dnsmasq or
  Unbound (DNS), WireGuard in the kernel, conntrackd for stateful failover if wanted.
- Resources: smaller than VyOS: 1 vCPU, 512 MB-1 GB, 4-8 GB disk.
- Fit: one OS for everything anfs builds; no appliance to learn; the cost is that **we** own the
  integration (a template per daemon, tested in cim's `tofu test` and the lab) instead of a vendor's
  CLI tree. No GUI.
- **Verdict: adopt, lab and production.**

### 2.6 Alpine

- Two releases a year; **main** supported two years, **community** only until the next stable
  (alpinelinux.org/releases; 3.25 to 2028-11-01). FRR and keepalived's repo placement not checked
  (*unsure*); if community, six months of fixes.
- musl, OpenRC, a base pmm does not ship. Smaller than Debian, nothing else it adds.
- **Verdict: ignore** (Debian does the same on a base we already have).

### 2.7 MikroTik CHR

- Proprietary RouterOS. Free licence: unlimited time, all features, **upload capped per
  interface** at 1 Mbit/s (MikroTik's licence page, via search; a 2026 forum thread title says 10
  Mbit/s, *unsure*). Paid tiers lift it.
- **Verdict: ignore** (a cap or a payment; not open).

### 2.8 Proxmox VE's own SDN (how much of the router it replaces)

From the SDN chapter (pve-docs, read 2026-12-17):

- **Simple zone**: a bridge "local to each node", with SNAT and a gateway and dnsmasq DHCP: useless
  for a tenant spread over nodes (anfs-8om8 §3).
- **VXLAN zone** (ctm's v1): L2 only; the docs show no gateway and no SNAT for it. A router leg is
  needed, which is what cim's kind gives.
- **EVPN zone**: VXLAN plus BGP (FRR on every node), a VRF per zone, the gateway on every node
  (anycast), **exit nodes** that route out and do SNAT (a "primary exit node" is "necessary if you
  want to use SNAT"); a BGP controller "can also be used to export EVPN routes to an external BGP
  peer". With several exit nodes, rp_filter must be off.
- **Missing**: no DNAT or port forwarding anywhere in the chapter; no VRRP-held edge address; no
  WireGuard; DHCP "currently only Simple Zones". The nftables firewall keeps zones apart.
- **So**: EVPN can take tenant routing, inter-tenant isolation (a VRF each) and SNAT off a router,
  at the cost of FRR on every node and more moving parts. It cannot take the edge: the exposed
  block's DNAT, the LAN VIP, admin VPN, DNS. A small edge router stays in every design, and with
  EVPN it becomes the nodes' external BGP peer (FRR, which the Debian router has).
- **Verdict: integrate later** (EVPN with the router as a BGP peer, anfs-8om8's "later"); v1 keeps
  VXLAN VNets with router legs.

## 3. The comparison

| | Free | Fixes for a release | Automation for cim | Image for pmm | VRRP | NAT | FW | BGP/EVPN | WG | DHCP/DNS | Size |
|---|---|---|---|---|---|---|---|---|---|---|---|
| VyOS LTS | no (subscription) | 2+ years | cloud-init, API, Ansible | build (privileged) | yes | yes | yes | yes | yes | yes | 2 GB |
| VyOS rolling | yes | nightly, no stable line | as above | build, rebrand to share | yes | yes | yes | yes | yes | yes | 2 GB |
| VyOS Stream | yes | preview, no fixes (*unsure*) | as above | ISO only | yes | yes | yes | yes | yes | yes | 2 GB |
| OPNsense CE | yes | current series, ~2-weekly; major every 6 months | API, Ansible, tofu provider; mutable | installer + config.xml, FreeBSD | CARP | yes | best | FRR plugin | yes | yes | ~4 GB |
| pfSense CE | yes | ~1 release/yr, latest only | third-party API | installer, FreeBSD | CARP | yes | yes | FRR pkg | yes | yes | ~2 GB |
| OpenWrt | yes | latest series only (new, 2026-12) | UCI, community Ansible | combined image, no cloud-init (*unsure*) | pkg | yes | yes | pkg | yes | yes | tiny |
| **Debian 13** | yes | **to 2028-08, LTS 2030-06** | **cloud-init, files, roles/** | **`from: debian-13`** | keepalived | nftables | nftables | FRR | kernel | dnsmasq/Kea | **≤1 GB** |
| Alpine | yes | main 2 yrs, community 6 mo | cloud-init | new base | keepalived | nftables | nftables | FRR | kernel | yes | tiny |
| MikroTik CHR | capped | vendor | API, tofu provider | CHR image | yes | yes | yes | yes | yes | yes | small |
| PVE SDN | yes | with PVE | bpg/proxmox already | none | no | SNAT only | zones | EVPN | no | Simple only | none |

## 4. What changes in cim

Kept as is: `modules/cloud-vm`, the rolling one-member-at-a-time apply, the gate, network.yml's
entry shape, the routing block and VIP, fixed MACs, VM IDs, the guards, ctm's legs
(`ctm tenant list --json`, anfs-8om8 rec. 10), the outputs `cim network show <entry> --json`
publishes.

New, beside `kinds/vyos`:

1. **`kinds/router/`** (name to confirm; `debian-router` if the person wants the OS in it): the same
   `variables.tf` entry (members, image, legs, nat, syslog), so `network.yml` changes one word,
   `kind: vyos` → `kind: router`. `commands` becomes `files` (extra `write_files` entries) and
   `nft` (extra nftables rule text). Templates render:
   - `/etc/systemd/network/10-<name>.link`: names NICs `lan`, `leg1`… by the fixed MACs (the
     cloud image's names are `ens18`…; renaming by MAC keeps rules readable and stable);
   - `/etc/nftables.conf`: the SNAT and DNAT rules of today, **plus a filter**: input only ssh from
     the LAN, VRRP from the peer; forward default drop, tenant→out and established allowed,
     tenant→tenant dropped, DNAT'd flows allowed;
   - `/etc/keepalived/keepalived.conf`: one instance per interface, unicast peers, one sync group,
     the VIP and exposed addresses on `lan`;
   - `/etc/frr/frr.conf`: static routes from `legs[].routes` now; BGP later (EVPN peer);
   - optional `dnsmasq` (DNS forwarder on legs; DHCP off in v1) and `wg0` (admin peers, keys from
     vsm), each off unless the entry asks.
2. **`kinds/router/tests/router.tftest.hcl`**: vyos's test ported (pair, guards, NAT, legs), plus
   the filter's rules; a `verify.sh` that checks `nft list ruleset`, keepalived state and the VIP.
3. **The image `stack/router`** (a pmm image, `from: debian-13`): installs nftables, keepalived,
   frr, dnsmasq, wireguard-tools, conntrack, unattended-upgrades; sysctl forwarding on, rp_filter
   loose; services enabled; no config. A shell step now, a `roles/router` role once anfs-xau0
   lands. Exported qcow2 → `local:import/router.qcow2`.
4. `skel/site/network.yml`'s example and the README's network row name `router`; `cim kinds`
   lists both until vyos goes.
5. **Updates**: unattended-upgrades applies Debian-security in place (a router cannot wait for a
   rebuild); the image is rebuilt per Debian point release and cim replaces members one at a time.

`kinds/vyos` stays untouched until the router kind passes the lab (anfs-xd44), then is removed in a
later cim release (or kept for a site that pays for VyOS LTS).

## 5. Risks

- **We own the integration**: five daemons' templates and their interplay (keepalived moving the
  VIP while nftables SNATs to it; DNAT addresses held by VRRP). Mitigation: the kind's `tofu test`,
  `verify.sh` and the lab's failure drill (anfs-k1ur point 10: "the router down").
- **Stateful failover**: without conntrackd, a failover drops tenants' open connections (same as
  the vyos kind today). Acceptable for v1.
- **Unattended upgrades on a router**: a restart of keepalived or frr flaps the pair. Restrict to
  the security suite and stagger the two members (different `OnCalendar` times).
- **No GUI**: operators read `nft`, `ip`, `vtysh`. For a CLI-first small team, fine.
- **Interface naming**: if `.link` renaming misbehaves on first boot, fall back to matching by MAC
  in nftables via `iifname` of whatever name the kernel gave (the kind knows the MACs).

## Sources (read 2026-12-17)

- cim: `~/.local/share/anfs/sources/stack/packages/cloud-infrastructure-manager/` (README.md,
  `home/.local/lib/cim/kinds/vyos/*`, `kinds/modules/cloud-vm/main.tf`, `skel/site/network.yml`).
- VyOS: https://vyos.net/get/stream/ ; https://blog.vyos.io/vyos-stream-2025.11 ;
  https://blog.vyos.io/vyos-release-model-change ; anfs-jcqz's log (vyos-build, LICENSE.artwork).
- OPNsense: https://opnsense.org/about/road-map/ ; https://docs.opnsense.org/releases/CE_26.7.html ;
  https://api.github.com/repos/O-X-L/ansible-opnsense (and its releases) ;
  https://api.github.com/repos/browningluke/terraform-provider-opnsense ;
  forum.opnsense.org topics 47386 and 42517 (search results only).
- pfSense: https://docs.netgate.com/pfsense/en/latest/releases/versions.html
- OpenWrt: https://downloads.openwrt.org/ ; https://www.ghacks.net/2026/12/09/openwrt-cuts-security-support-to-one-stable-release-at-a-time/
  and https://linuxiac.com/openwrt-limits-security-support-to-its-latest-stable-release/ (openwrt.org
  refused the fetch: bot protection).
- Debian: https://www.debian.org/releases/trixie/
- Alpine: https://alpinelinux.org/releases/
- MikroTik: help.mikrotik.com "License Levels" (search results only; not fetched).
- Proxmox SDN: https://pve.proxmox.com/pve-docs/chapter-pvesdn.html
- The GitHub API's anonymous limit ran out after two repos; other repo figures (FRR, keepalived,
  pfrest, OpenWrt) were not read.
