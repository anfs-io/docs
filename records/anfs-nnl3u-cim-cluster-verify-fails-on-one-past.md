---
type: item
id: anfs-nnl3u
title: "cim cluster verify fails on one past replication failure, not only a current one"
kind: bug
state: dropped
unit_id: mgjj62c0y0
name: office
created_at: "2026-12-18T08:26:57+08:00"
closed_at: "2026-12-29T11:26:14+08:00"
generated: {by: claude-code, at: "2026-12-18T08:26:41+08:00"}
---

# cim cluster verify fails on one past replication failure, not only a current one

Found on node2's lab (2026-12-18, cim 0.12.0, the 0.11.0 checks). During pve2's reboot, pve1's
replication job 1041-0 to pve2 failed once (ssh exit 255). The next `*/5` run succeeded, but
`cim cluster verify` failed on pve1 until then: it reads the job's fail count, which a reboot of
the target always bumps.

**Fix:** fail only when the job's last run failed (its `last_sync` older than `last_try`, or
`state` not ok), or when failures repeat; report a single past failure as a warning. A test: a
stubbed `pvesr status` with `fail_count 1` and a later good sync passes verify.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-7ki6 (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
