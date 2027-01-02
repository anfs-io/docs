---
type: item
id: anfs-2vb8x
title: "Core's pre-commit piece is logic in a hook: its band check and ratchets as anfs git check"
kind: task
state: draft
unit_id: i1bzyccu4i
name: iron
created_at: "2026-12-29T15:28:41+08:00"
generated: {by: claude, at: "2026-12-29T15:28:42+08:00"}
---

# Core's pre-commit piece is logic in a hook: its band check and ratchets as anfs git check

The hook runner (`distro/lib/anfs/git-hooks/run`) only calls commands (`<tool> git check <hook>`)
and packages' pieces. Core's own piece, `~/.local/lib/anfs.d/anfs/hooks/pre-commit` (123 lines of
bash), is logic in a hook: the shell snippets' band check and the three ratchets (layering,
ownership, calls, each a tests/*.sh with its allowlist and its anfs.<name> warn/refuse setting).
The person, 2026-12-29: a hook runs commands, never its own logic. Make them core's git checks
(`anfs git check pre-commit`, listed in core's package.yml `meta: {git: {checks: [pre-commit]}}`),
the piece removed, the same refusals and settings, with tests.
