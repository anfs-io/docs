---
type: item
id: anfs-x5mg
title: "anfs work new takes the shared anfs_lock, not its own"
kind: bug
state: done
unit_id: 88snwjneq8
created_at: "2026-12-17T16:50:04+08:00"
closed_at: "2026-12-24T17:56:03+08:00"
generated: {by: claude-code, at: "2026-12-17T16:49:49+08:00"}
---

# anfs work new takes the shared anfs_lock, not its own

## Spec

From the ponytail audit, anfs-gvlp (anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-core.md, finding core 2; filed by the person's go, 2026-12-17). Priority P2. Read the finding in that attachment first.

## Log

### 2026-12-24

- state: ready → done (claude-code): kernel 52e148f: agm work new's job-number lock is core's anfs_lock (a dead holder's lock broken under its .break guard; a held one 75 naming the pid); test in packages/agm/tests/work.bats (four waiters on a dead holder get 1-4)
