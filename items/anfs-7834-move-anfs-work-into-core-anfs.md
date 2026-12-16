---
type: item
id: anfs-7834
title: "Move anfs work into core/anfs"
kind: task
state: ready
unit: dev-source
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T00:40:54+08:00"}
---

# Move anfs work into core/anfs

`anfs work` (jobs in their own git worktrees, `~/.local/bin/anfs-work`) moves from anfs-dev's
`packages/dev` into core's `packages/anfs`, with its tests. Behaviour and CLI unchanged.

**Decided:** 2026-12-17, by the person: dispatch is being promoted (anfs-f03d), and every rule with
a `job:` needs `anfs work` on anfsd's PATH, so it cannot live in the toolkit-dev source (anfs-dev
is inactive on most hosts). `anfs hooks`, the lifecycle tests and `ppm container|vm|user` stay in
anfs-dev/dev. The worktree workflow itself is anfs-0sn2.

## Tasks

- [ ] core/anfs ships `home/.local/bin/anfs-work` and `tests/anfs-work.bats`; README, AGENTS.md
- [ ] the upgrade path: core/anfs's install takes `~/.local/bin/anfs-work` from an installed
  anfs-dev/dev (live or dangling link, and out of dev's tracker); dev's new version drops it
- [ ] anfs-dev/dev without them, its README; both packages bumped
- [ ] checked in a temp HOME: old dev, then new core/anfs, then new dev, `ppm check` clean; the
  anfs-dev rules `ok` with no dev installed
