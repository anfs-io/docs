---
type: item
id: anfs-fv7k
title: "stack/router: a pmm image from debian-13 (nftables, keepalived, FRR), exported qcow2"
kind: task
state: done
unit_id: machine-images
created_at: "2026-12-17T20:45:23+08:00"
closed_at: "2026-12-17T22:26:51+08:00"
generated: {by: claude-code, at: "2026-12-17T20:45:20+08:00"}
---

# stack/router: a pmm image from debian-13 (nftables, keepalived, FRR), exported qcow2

From anfs-p6yf (a Debian 13 router instead of VyOS), the person's yes to all nine
recommendations, 2026-12-17: the design and research are there. Router legs come from
`cim network leg` (anfs-vkl9), not from ctm.

## Log

### 2026-12-17

- state: ready → done (claude-code)
stack@1500802: `images/router` (`from: debian-13`), the static part. `pmm image validate router`
passes (0 errors, 0 warnings); not built or booted here: node2 builds it (`pmm image build --test
router`, then `pmm image export -c router`).

- **Steps**, one concern each (each becomes a task of `roles/router` after anfs-xau0, `files/` its
  files): `10-packages` (nftables keepalived frr dnsmasq wireguard-tools conntrack
  unattended-upgrades, nothing started during the build), `20-sysctl` (forwarding v4/v6,
  `rp_filter` 2, `ip_nonlocal_bind`), `30-nftables` (default ruleset: input drop but established,
  lo, ICMP, DHCP replies, ssh; forward drop), `40-unattended-upgrades` (origins cleared to
  Debian-Security, no automatic reboot), `50-services` (nftables, keepalived, frr,
  unattended-upgrades, apt timers enabled).
- **dnsmasq is disabled**, not enabled: with no config it answers DNS on every interface, and it
  is optional per site. cim's kind enables it when an entry asks (as `wg-quick@wg0`).
- **For anfs-ak26**: `write_files` lands after nftables (and possibly frr) started at boot, so the
  kind reloads them (`nft -f`, `systemctl restart frr`) in `runcmd`; `.link` renames take effect
  only at the next boot (or name NICs in cloud-init's network-config by MAC); the members'
  `apt-daily-upgrade.timer` stagger is the kind's drop-in; the kind's nftables.conf replaces the
  image's whole, so it must keep ssh from the LAN.

## Log: built and tested on node2 (2026-12-17)

core 9a924c3, stack 6384579. `pmm image validate stack/router`: 0 errors, 0 warnings. `pmm image
build stack/router --test`: 104 s wall (debian-13's base 62 s, the router 27 s); test 31 ok, 0
failed (nftables 1.1.3, keepalived 2.3.3, FRR 10.3, dnsmasq 2.91 not enabled, wireguard-tools,
conntrack; the sysctls; input and forward policy drop, ssh accepted; unattended-upgrades security
only, no auto reboot). Exported: `router-amd64-171ab4a72356b26d.qcow2`, 1.6 GB, with its manifest,
for cim's router kind (anfs-ak26). Memory stayed well under the limit (8 GB in use on node2).
