---
type: item
id: anfs-hqzm
title: "The Claude Code adapter to `wsm.d/claude`, `ANFS_ENABLED` to wsm as `WSM_ANFS`"
kind: plan
state: done
unit: agents
alias: [units/agents/06-coordinator/wsm-d.md, wsm-d]
created: 2026-10-28
closed: 2026-10-28
generated: {by: claude-code, at: "2026-12-15T19:54:12+08:00"}
---

Part of [anfs-604g](anfs-604g-coordinator.md).

# Plan 06: the Claude Code adapter to `wsm.d/claude`, `ANFS_ENABLED` to wsm as `WSM_ANFS`

2026-10-28. Decided by the person after `lib-d` merged. Everything the adapter does is about a space and its coordinator role, and the contract it implements is wsm's (`WSM_SPACES_HOME`, `wsm lease`, `wsm listen --hook`, the `coordinator:` and `anfs:` values `wsm install` records). So it extends wsm, not anfs. The machine default for `anfs:` is also about spaces, so it is wsm's setting.

## The changes

1. **stack/claude:** `home/.local/lib/anfs.d/claude/{hook,settings}` move to `home/.local/lib/wsm.d/claude/`; `links: [.local/lib/wsm.d/claude/]` replaces the `anfs.d` entry. The hook finds core's libraries at `<lib>/anfs` from `<lib>/wsm.d/claude/hook` (the same fixed sibling). `settings` owns only entries whose command ends `/wsm.d/claude/hook`. README, `install.sh`, tests, stack's AGENTS.md follow.
2. **`anfs.d` goes away entirely** (nothing else contributes to it): core's AGENTS.md "Linking" keeps the rule with `ppm.d` and `wsm.d` as its examples. Core's other mentions of the adapter's path (wsm, `sh/wsm.sh`, the wsm README, AGENTS.md) and runtime's README follow.
3. **`ANFS_ENABLED` becomes `WSM_ANFS`** (`enabled` or `none`, default `enabled`; the name mirrors the `space.yml` key `anfs:` it defaults): out of core/anfs's `anfs.env`, into core/wsm's `~/.config/wsm/wsm.env` (the commented default line, with a comment saying it is the default for spaces with no `anfs:`), read with wsm's config (`wsm config get|set|unset|list`), the environment winning, then `wsm.local.env`, then `wsm.env`.
4. **`anfs_space_enabled`** keeps its contract (0 enabled, 1 none; the space's recorded `anfs.policy`, else the machine default, else `enabled`) but reads `WSM_ANFS` instead of `ANFS_ENABLED`. It stays fork-free (the status line calls it): if `paths.sh` loads only anfs's env files today, use or add a fork-free reader of wsm's two env files (config.sh's parsing rules: read, never sourced), in core's library, not in the adapter. Decide whether the function stays in `lease.sh` or moves to a wsm-specific library file in `lib/anfs/`; say which and why.
5. Search every repo in the job for `anfs.d`, `ANFS_ENABLED` and fix what refers to them (the logs and plans under `docs/units/` are history and stay).

## Rules

- No backward compatibility and no migration code: no fallback to `anfs.d` or `ANFS_ENABLED`. The by-hand steps go in the log, exact commands in order, saying which needs the old code and which the new. Expected: before the merge, the installed `~/.local/lib/anfs.d/claude/settings remove`; after it, `ppm install core/anfs core/wsm stack/claude`; `rmdir ~/.local/lib/anfs.d`; if `ANFS_ENABLED` is set in `~/.config/anfs/anfs.local.env`, move it to `wsm config set WSM_ANFS=...`; checks on `~/.claude/settings.json`; restart Claude Code sessions.
- Docs prose: one line per paragraph or bullet.
- Tests use a temp HOME and redirect every `XDG_*`, `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME`, `PPM_*_HOME` and any other state path; PATH holds only stubs and system dirs; ANFS_WORK is never set in a test; never a real claude, harness or podman. Never install, remove or implode against the real HOME, never touch the real `~/.local/lib` or `~/.claude/settings.json`. Never print secrets.
- bats: never a bare `wait`; never a mid-test bare `! cmd` (use `not`).
- Run tests with `anfs work run <job> <repo> -- ... </dev/null`.
- The existing `anfs:`/default tests move to `WSM_ANFS` (from the environment, `wsm.local.env` and `wsm.env`), and every assertion they make today is still made.

## Done when

- Core's full suite (`anfs work run <job> core -- packages/anfs/tests/all </dev/null`, last line quoted verbatim) passes; stack/claude's suite passes.
- `wsm-d-log.md` beside this plan: what moved where, the choices made, the exact by-hand steps.
