---
type: item
id: anfs-q58r
title: "cim site benchmark: fio for disks and pools, iperf3 between nodes on each network, one report"
kind: plan
state: dropped
unit_id: machine-images
name: sandbar
created_at: "2026-12-17T21:58:41+08:00"
closed_at: "2026-12-29T11:28:00+08:00"
generated: {by: claude-code, at: "2026-12-17T21:58:40+08:00"}
---

# cim site benchmark: fio for disks and pools, iperf3 between nodes on each network, one report

The person, 2026-12-17 (anfs-k1ur point 2): measure storage and networks with cim's own command,
so nobody needs to know how another tool works. `cim site benchmark [--hosts ...] [--storage
<pool>] [--network compute|storage]`: fio profiles (4k random read/write, sync writes, 1M
sequential) on each node's local pool and each shared store (NFS from TrueNAS), iperf3 between
every pair of nodes on each network, latency; one report (text and `--json`) kept in cim's state
per run, so a site's numbers compare across changes (lab against metal, before and after).
Read-only to guests: runs on scratch volumes, cleans up. The lab's numbers prove it runs, not
performance (every disk is a file on node2's drive).

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-0obr (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
