---
type: item
id: anfs-vuxkp
title: "cim: a cim upgrade alone marks every host changed, blocking the cluster layer"
kind: bug
state: dropped
unit_id: mgjj62c0y0
name: toast
created_at: "2026-12-18T00:31:41+08:00"
closed_at: "2026-12-29T11:30:23+08:00"
generated: {by: claude-code, at: "2026-12-18T00:31:40+08:00"}
---

# cim: a cim upgrade alone marks every host changed, blocking the cluster layer

Found on node2 (2026-12-18, cim 0.8.3 → 0.8.4): `cim cluster apply` exited 75, "cluster is
blocked ... host pveN/node2 changed: cim host plan", though `cim host plan` showed no changes; a
`cim host apply` (changed=0 everywhere) re-recorded them. The hosts' fingerprint includes cim's
version (or its role files), so any upgrade blocks the layers above until hosts are re-applied.
Fingerprint what a host's apply depends on (its declared config and the role content that would
change it), or let `cim host plan` with no changes re-record the hosts itself.

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-ky18 (the person, 2026-12-29: rws/technical owns cim); closed here as moved.

### 2026-12-18

- stack@81af20d (cim 0.11.0, on main, not pushed): a host's fingerprint is its entry, group_vars,
  host_vars, cim's plays and roles and its telemetry, no longer cim's version; and a host plan whose
  check run finds nothing to change on a host recorded `changed` records its apply again with the
  fingerprint now (a note, and an event in its log), so the cluster layer is not blocked. A failed
  or never-applied host is left alone. Tests: records, gate, host ls/log, plan, 29/29 in cim's
  Linux bench. (claude-code)
- node2 proves it: after upgrading cim, `cim host plan` then `cim cluster plan` (no "blocked").
