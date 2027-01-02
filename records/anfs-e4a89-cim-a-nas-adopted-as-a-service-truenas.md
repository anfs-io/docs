---
type: item
id: anfs-e4a89
title: "cim: a NAS adopted as a service (truenas) is an unknown device in cim device list"
kind: task
state: dropped
unit_id: mgjj62c0y0
name: falcon
created_at: "2026-12-17T23:00:09+08:00"
closed_at: "2026-12-29T11:22:27+08:00"
generated: {by: claude-code, at: "2026-12-17T22:59:19+08:00"}
---

# cim: a NAS adopted as a service (truenas) is an unknown device in cim device list

Found in anfs-k1ur (stack@10b1132). A tofu kind's entry records what it put on the LAN
(`lan_hosts.yml`, from its output), so `cim device list` shows those MACs as the entry's. A
playbook kind (truenas) records none: the NAS at 10.40.0.20 is a `discovered` device with NEXT
`cim device define ...`, which invites declaring it a host (role nas, os truenas: the ssh first
contact in the web UI) though the service already manages it.

The truenas playbook can write `lan_hosts.yml` from `interface.query` (the API port's MAC and
address, the storage port's), and `cim_lan_hosts` can read `runs/*/*/lan_hosts.yml` too.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-5wh0 (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
