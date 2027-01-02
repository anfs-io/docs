---
type: item
id: anfs-j9te
title: "OpenBao in production: the key from 1Password, recovery keys, restore drill, audit"
kind: plan
state: draft
unit_id: 9s74kxc69o
blocked_by_ids: [anfs-2ee4]
tags: [security]
name: alley
created_at: "2026-12-17T21:21:10+08:00"
generated: {by: claude-code, at: "2026-12-17T21:21:09+08:00"}
---

# OpenBao in production: the key from 1Password, recovery keys, restore drill, audit

From anfs-avta (OpenBao as anfs's machine-secrets store), accepted by the person 2026-12-17
(yes to all but S3 keys, deferred); one of its slices (recommendation 12). Design there.

## Log

### 2026-12-19

- From anfs-dnae (done with its core): node2's `state/seal.key` has not been copied off the host
  (the person's step, still open), and `state/` holds root-token and snapshot-token beside it
  (whoever reads state/ owns OpenBao). The key's home off the host and whether pcm-root is revoked
  after bootstrap are this item's.
