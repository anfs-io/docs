---
type: item
id: anfs-7834
title: "Move anfs work into core/anfs"
kind: task
state: done
unit_id: n4ok7gfm9t
created_at: "2026-12-17T00:41:10+08:00"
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

- [x] core/anfs ships `home/.local/bin/anfs-work` and `tests/anfs-work.bats`; README, AGENTS.md
- [x] the upgrade path: core/anfs's install takes `~/.local/bin/anfs-work` from an installed
  anfs-dev/dev (live or dangling link, and out of dev's tracker); dev's new version drops it
- [x] anfs-dev/dev without them, its README; both packages bumped
- [x] checked in a temp HOME: old dev, then new core/anfs, then new dev, `ppm check` clean; the
  anfs-dev rules `ok` with no dev installed

## Log

### 2026-12-17

Landed (fast-forward, not pushed): core@a2ec2cb (core/anfs 0.41.0, core/ppm 0.15.0),
anfs-dev@ef0175b (anfs-dev/dev 0.2.0).

- `anfs-work` and its 25 tests (`packages/anfs/tests/anfs-work.bats`) are core/anfs's, unchanged
  but for comments; the job docs moved to core/anfs's README, "Jobs: anfs work".
- **Decided:** the upgrade path is a ppm key, `replaces: [<name> | <source>/<name>]`, not a hook
  of core/anfs: install.sh's rerun links core/anfs with `stow_base`, which runs no hook. A live
  link of the named package at the same path is taken over with no `-f`, and off its tracker
  (core/anfs: `replaces: [dev]`). Tests: ppm `backup.bats` (3), core/anfs
  `upgrade-leftovers.bats` (2: `ppm install core/anfs`, install.sh's rerun).
- Checked in a temp HOME with the real versions: anfs-dev/dev 0.1.34 on core/anfs 0.40.1, then
  core at a2ec2cb (`ppm upgrade`: core/anfs 0.41.0 takes `anfs-work`, off dev's tracker; `ppm
  check` 38 ok), then anfs-dev at ef0175b (`ppm upgrade`: dev 0.2.0; one `anfs-work`, core's;
  `ppm check` 38 ok; `anfs work list` 0).
- With no anfs-dev/dev (temp HOME, install.sh of core a2ec2cb): `anfsd rules
  ~/spaces/anfs-dev/space.yml` (anfsd dev build, runtime 46a7ae4) says both rules `ok`; core
  main before it, `unavailable`. `anfs agents rules` and `anfs bus status` read the same.
- Follow-ups: anfs-7vre (anfsd's reason still names anfs-dev/dev), anfs-dmui (isolation.bats
  fails on ppm's check.bats, from before this).
