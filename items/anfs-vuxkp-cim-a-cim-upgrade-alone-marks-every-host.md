---
type: item
id: anfs-vuxkp
title: "cim: a cim upgrade alone marks every host changed, blocking the cluster layer"
kind: bug
state: ready
unit: deploy
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T00:31:40+08:00"}
---

# cim: a cim upgrade alone marks every host changed, blocking the cluster layer

Found on node2 (2026-12-18, cim 0.8.3 → 0.8.4): `cim cluster apply` exited 75, "cluster is
blocked ... host pveN/node2 changed: cim host plan", though `cim host plan` showed no changes; a
`cim host apply` (changed=0 everywhere) re-recorded them. The hosts' fingerprint includes cim's
version (or its role files), so any upgrade blocks the layers above until hosts are re-applied.
Fingerprint what a host's apply depends on (its declared config and the role content that would
change it), or let `cim host plan` with no changes re-record the hosts itself.
