---
type: item
id: anfs-4tt7
title: "`anfs: enabled|none` per space, one default for the machine"
kind: plan
state: done
unit: agents
alias: [units/agents/06-coordinator/anfs-key.md, anfs-key]
created: 2026-10-28
closed: 2026-10-28
generated: {by: claude-code, at: "2026-12-15T19:54:12+08:00"}
---

Part of [anfs-604g](anfs-604g-coordinator.md).

# Plan 06: `anfs: enabled|none` per space, one default for the machine

2026-10-28. Asked by the person right after `to-stack` merged. Two changes: a per-space switch in core that every harness adapter obeys (instead of an on/off setting in one agent's package), and the removal of stack/claude's unused plugin directories.

## Why

- `to-stack` moved the status line switch into stack/claude as `CLAUDE_ANFS_STATUSLINE` (its own config group `claude-anfs`, `settings config set|unset`). A global setting in one agent's package sprawls as agents are added, and nobody needs it: the person wants the switch per space and agent-neutral.
- The person's rule: whether anfs is active in a space is the space's choice, with one machine-wide default. A harness adapter reads it; it never has a setting of its own for it.

## The design

1. **`space.yml` gets a top-level `anfs:` key: `enabled` or `none`.**
   - `enabled`: the coordinator logic runs as today (the `coordinator:` policy decides claude hooks, claude task or none), the status line shows `space: <space> role: coordinator|none`, the inbox line is printed.
   - `none`: anfs does nothing for agent sessions in this space: no claim, no listen, no takeover, no brief, no inbox line, no status line (it prints nothing, as outside the spaces).
   - Absent: the machine default below. Any other value: wsm warns (`wsm ls` and `wsm install`, as it does for a bad `coordinator:`) and takes it as `none`.
2. **The machine default: `ANFS_ENABLED` (`enabled` or `none`, default `enabled`)** in core/anfs's existing config group: `~/.config/anfs/anfs.env` (shipped, the commented default line) and `anfs.local.env` (the person's), the environment winning, through core's `lib/anfs/config.sh` (`anfs config get|set|unset|list`). Not a new file name.
3. **Precedence:** the space's `anfs:` if set, else `ANFS_ENABLED`, else `enabled`. A space below another (lgat/next under lgat) uses its own `space.yml`, the deepest space at or above the session's directory, as the hook already resolves it.
4. **Where it is read:**
   - wsm records each installed space's explicit value where it records the coordinator policy now (`$ANFS_STATE_HOME/leases/<space id>/coordinator.policy`, or a sibling file: your call, say which), at `wsm install` and `wsm install --new`, removed by `wsm remove`; editing `space.yml` takes effect at the next `wsm install`, as `coordinator:` does now (say so in AGENTS.md).
   - The adapter (stack/claude's `hook`) reads the recorded value and, when the space has none, `ANFS_ENABLED` (environment, then `anfs.local.env`, then `anfs.env`), and acts on the effective value in every entry. The statusline path stays as cheap as now: no fork, no wsm, no yq; plain bash reads of small files. If reading core's config needs a helper, put it in core's library (a fork-free reader), not in the adapter.
   - Core exposes it for every harness: a library function (e.g. `anfs_space_enabled <space dir>`) the adapter calls, so a second harness gets the same answer without copying the logic.
5. **stack/claude loses its own switch:** `CLAUDE_ANFS_STATUSLINE`, `~/.config/claude-anfs/` (the package file and the reading of a `.local.env`), and `settings config` go. `settings install` always writes our `statusLine` when the slot is free or already ours (a person's own statusLine is still never touched, and install still says how to compose); the per-space decision is the hook's at run time.
6. **`ANFS_COORDINATOR=off` and `ANFS_INBOX_HINT=off` stay** as they are: one session's environment, not settings.
7. **stack/claude's plugin directories go:** `home/.config/claude/plugins.d/` and its list, `install.sh`'s `x_install`, `REPOS`, `PLUGINS_DIR` and the `rm -rf` in `post_remove`, the `plugins.d` function in `home/.config/zsh/claude.zsh` (keep the rest of that file if anything else is in it; delete the file if nothing is), and every mention in the README. Nobody uses them.

## Rules

- No backward compatibility and no migration code; the by-hand steps go in the log (expected: `ppm install core/anfs core/wsm stack/claude`; `wsm install` of the spaces so the value is recorded; `rm -rf ~/.cache/claude/plugins` and `~/.config/claude-anfs` if left behind; restart Claude Code sessions).
- Core's AGENTS.md: `anfs:` in the "space.yml" section; `ANFS_ENABLED` where core/anfs's settings are listed; how the adapter uses it (stack's AGENTS.md / stack/claude's README too). Docs prose: one line per paragraph or bullet.
- Tests use a temp HOME and redirect every `XDG_*`, `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME` and any other state path; PATH holds only stubs and system dirs; ANFS_WORK is never set in a test; never a real claude. Never install, remove or implode against the real HOME, never touch the real `~/.claude/settings.json`. Never print secrets.
- bats: never a bare `wait`; never a mid-test bare `! cmd` (use `not`).
- Run tests with `anfs work run <job> <repo> -- ... </dev/null`.
- Tests to add: `anfs: none` silences every hook entry and the status line; absent `anfs:` follows `ANFS_ENABLED` both ways; the space's value beats the default both ways; a bad value warns and is `none`; wsm records and removes the value; settings install no longer has a switch; the plugin directories are gone.

## Known unrelated failure

`core/packages/anfs/tests/events.bats` test 17 fails until 2026-11-02 (fixture dates around "now"); it fails on main too. Do not fix it here; say in the log whether it was the only failure.

## Done when

- The above, with core's full suite (`anfs work run <job> core -- packages/anfs/tests/all </dev/null`; its last line quoted verbatim) failing at most `events.bats` 17, and stack/claude's suite (`bats packages/claude/tests`) passing.
- `anfs-key-log.md` beside this plan: what changed where, the choices made, the by-hand steps.
