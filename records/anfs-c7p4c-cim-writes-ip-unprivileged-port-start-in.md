---
type: item
id: anfs-c7p4c
title: "cim writes ip_unprivileged_port_start in two sysctl files: one owner"
kind: bug
state: dropped
unit_id: mgjj62c0y0
name: fairway
created_at: "2026-12-18T10:40:48+08:00"
closed_at: "2026-12-29T11:21:59+08:00"
generated: {by: claude-code, at: "2026-12-18T10:40:31+08:00"}
---

# cim writes ip_unprivileged_port_start in two sysctl files: one owner

Found on node2 (2026-12-18, anfs-ng4d3). The hosts layer writes
`net.ipv4.ip_unprivileged_port_start=53` in /etc/sysctl.d/90-cim.conf, and pcm-dnsmasq's new
`roles/unprivileged_ports` writes the same key in 60-cim-unprivileged-ports.conf. Same value,
harmless, but two owners drift. **Fix:** one role owns it (the lowest port any role asks for), the
other asks it; the old file removed on apply.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-lvln (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
