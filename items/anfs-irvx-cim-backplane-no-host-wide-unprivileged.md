---
type: item
id: anfs-irvx
title: "cim backplane: no host-wide unprivileged_port_start=53; give the service its ports"
kind: task
state: dropped
unit_id: machine-images
name: pepper
created_at: "2026-12-17T22:08:23+08:00"
closed_at: "2026-12-29T11:24:48+08:00"
generated: {by: claude-code, at: "2026-12-17T22:08:21+08:00"}
---

# cim backplane: no host-wide unprivileged_port_start=53; give the service its ports

Found adopting rws-lab (anfs-xd44's log, 2026-12-17): `cim host apply` on the backplane writes
`/etc/sysctl.d/90-cim.conf` `net.ipv4.ip_unprivileged_port_start=53`, so any user on the
host may bind 53-1023. Name what needs it (rootless dnsmasq/netboot for DNS, DHCP, TFTP) and use
a narrower way: the container's own capability (`cap_add: NET_BIND_SERVICE` under rootless
podman's user namespace does not reach the host's ports), a port map from high ports (nftables
redirect 53 -> 1053 on the backplane's interface), or socket activation. Revert the sysctl on
node2 when it lands.

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-7i6d (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
