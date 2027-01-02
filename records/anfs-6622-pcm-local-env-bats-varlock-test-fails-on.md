---
type: item
id: anfs-6622
title: "pcm-local-env.bats varlock test fails on main: varlock now prints X='local'"
kind: bug
state: draft
unit_id: v2w88ouq21
name: scarlet
created_at: "2026-12-17T15:13:07+08:00"
generated: {by: claude-code, at: "2026-12-17T15:12:57+08:00"}
---

# pcm-local-env.bats varlock test fails on main: varlock now prints X='local'

Found 2026-12-17 (anfs-qw88) on core@102ebcd, before that change: `bats -f varlock
packages/anfs/tests/pcm-local-env.bats` fails at line 77; the output is `X='local'`, which the
test's `X="local"` / `X=local` patterns do not match (varlock's quoting changed). The test should
accept the single-quoted form.
