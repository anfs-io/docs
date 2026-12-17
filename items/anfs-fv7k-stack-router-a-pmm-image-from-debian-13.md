---
type: item
id: anfs-fv7k
title: "stack/router: a pmm image from debian-13 (nftables, keepalived, FRR), exported qcow2"
kind: task
state: ready
unit: machine-images
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T20:45:20+08:00"}
---

# stack/router: a pmm image from debian-13 (nftables, keepalived, FRR), exported qcow2

From anfs-p6yf (a Debian 13 router instead of VyOS), the person's yes to all nine
recommendations, 2026-12-17: the design and research are there. Router legs come from
`cim network leg` (anfs-vkl9), not from ctm.

## Log

### 2026-12-17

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
