---
type: item
id: anfs-dnae
title: "OpenBao on node2: stack/openbao, the pcm container (Raft, static seal, self-init), TLS"
kind: plan
state: ready
unit: secrets
priority: 1
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T21:21:07+08:00"}
---

# OpenBao on node2: stack/openbao, the pcm container (Raft, static seal, self-init), TLS

From anfs-avta (OpenBao as anfs's machine-secrets store), accepted by the person 2026-12-17
(yes to all but S3 keys, deferred); one of its slices (recommendation 12). Design there.

Checks: a reboot of node2 comes back unsealed; a Raft snapshot restores into a fresh container;
the daily snapshot lands on an NFS dataset on the NAS (not S3: deferred).
