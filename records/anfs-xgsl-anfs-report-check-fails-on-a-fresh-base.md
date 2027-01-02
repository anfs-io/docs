---
type: item
id: anfs-xgsl
title: "anfs report check fails on a fresh base install: gh is not in the base"
kind: idea
state: dropped
unit_id: rrj1q1u17g
created_at: "2026-12-16T01:55:11+08:00"
closed_at: "2026-12-24T17:45:47+08:00"
generated: {by: claude-code, at: "2026-12-16T01:55:11+08:00"}
---

# anfs report check fails on a fresh base install: gh is not in the base

## Spec

Found 2026-12-16 (the clean macOS 27 VM, `anfs-base-27`): after a successful base install,
`anfs report check` exits 1 (`gh: not on PATH (brew install gh)`, then `gh-auth`), because the
default `ANFS_REPORT_TO=github` needs gh and core/system doesn't bring it. **Needs the person:**
should the base include gh (core/system, or core/anfs `brew: [gh]`), or should a fresh machine's
default report target work without it (a file until `gh auth login`, as the check could say)?

Dropped by the person (2026-12-24, the triage of the ready items): `anfs report` deleted (agm message replaced it, kernel 698089c7+).

## Log

### 2026-12-24

- state: ready → dropped (claude-code)
