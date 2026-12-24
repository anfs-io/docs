---
type: item
id: anfs-ig07
title: "The Claude Code adapter moves to stack/claude"
kind: plan
state: done
unit: agents
alias: [units/agents/06-coordinator/to-stack.md, claude-to-stack]
created: 2026-10-27
closed: 2026-10-27
generated: {by: claude-code, at: "2026-12-15T19:54:11+08:00"}
---

Part of [anfs-604g](anfs-604g-coordinator.md).

# Plan 06: the Claude Code adapter moves to stack/claude

2026-10-27. Asked by the person after a review of where the coordinator's Claude Code code lives. A relocation: no behaviour changes, except where this plan says.

## Why

- **The principle (new, recorded here first, an ADR later):** core does not depend on any one coding agent. Core owns what every harness uses: leases (`lib/anfs/lease.sh`), events, `wsm listen --hook`, the space's coordinator policy, the inbox summary. The glue for one harness lives in that harness's package, `stack/<harness>`; a second harness later (Codex, OpenCode, Gemini) is a new `stack/<harness>` with no change in core.
- **Today it is in core:** the adapter `core/packages/anfs/home/.local/lib/anfs/claude/hook` (every entry: session-start, listen, prompt, session-end, statusline), and wsm's Claude Code settings writer (`core/packages/wsm/home/.local/bin/wsm`, the section "Claude Code: the coordinator's hooks and each space's policy", about lines 1546-1840: `_claude_want`, `_claude_statusline`, `_claude_merged`, `_claude_state`, `_claude_why`, `_claude_install`, `_claude_remove`, `anfs_config_changed`'s `WSM_CLAUDE_STATUSLINE`, `cmd___claude`; and the doctor check near line 2839). `stack/packages/claude` only installs the CLI and clones plugin marketplaces.
- The agents/06 plan (`plan.md:209`) put the adapter in core/anfs beside the libraries it sources, for speed. The speed reason still holds after the move: a stack package may source core's libraries (the layering rule; `stack/packages/firstmate` already sources `~/.local/lib/anfs/work.sh`).

## What moves, what stays

1. **Moves to `stack/packages/claude`:**
   - The adapter script, all its entries unchanged, at `home/.local/lib/claude/anfs/hook` (installed `~/.local/lib/claude/anfs/hook`). It keeps sourcing core's `~/.local/lib/anfs/*.sh`.
   - The settings writer: what wsm's `_claude_*` functions do (merge our hooks and the statusLine into `~/.claude/settings.json`, sha-guarded, refuse a link, take ours out on remove, keep a statusLine that is someone else's). It becomes a script in the same directory, `settings install|remove|status`, run by stack/claude's `install.sh` (`x_install`, and `post_remove`). Keep the merge's ownership test: our handlers are the ones whose command is our hook's path (now the new path).
   - The statusline switch: `WSM_CLAUDE_STATUSLINE` gets a stack/claude name (`CLAUDE_ANFS_STATUSLINE`, on|off). Where it is read from is your call (an env var at install time, a config file, the toolkit's `config.sh` if a stack package can use it); say in the log what you chose and why. Changing it rewrites the file (as `wsm config set` does now) or tells the person the one command that does.
   - The doctor check (the hooks outdated, invalid or refused) moves out of wsm into `settings status` (and whatever doctor hook stack packages have, if any).
   - Tests: `core/packages/anfs/tests/claude-hook.bats` and `core/packages/wsm/tests/claude-settings.bats` move to `stack/packages/claude/tests/`, adapted. Every assertion they make today must still be made.
2. **Stays in core, and stops saying "Claude" where it is not about Claude:** leases, `wsm lease`, `wsm listen --hook` (its help may name Claude Code as an example), the space's `coordinator:` policy and its `harness: claude` value (data, not code), `coordinator.policy` written by wsm install, the lease kinds list (`claude, herdr, firstmate, shell`), runtime's inbox summary. After the move, `git grep -i claude -- packages` in core shows only data values, help examples and comments that name it as an example; list what is left in the log.
3. **Nothing else changes:** same hook entries, same behaviour, same output, same JSON shapes. Not in this plan: making it a Claude Code plugin (hooks from a plugin merge without touching settings.json, but `asyncRewake` from a plugin is unverified and a plugin cannot set `statusLine`; a later plan), and the `--root` idea for the statusline.

## Rules

- No backward compatibility and no migration code: the old path is deleted, not aliased. The by-hand steps after merge go in the log (expected: `ppm install core/anfs core/wsm stack/claude`, then check `~/.claude/settings.json` has the new path and not the old; open sessions keep the old command until restarted).
- Core's AGENTS.md: the "Claude Code settings" section says what moved and points to stack/claude; stack's AGENTS.md (or the package's README) describes the adapter. Docs prose: one line per paragraph or bullet.
- Tests use a temp HOME and redirect every `XDG_*`, `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME` and any other state path; PATH holds only stubs and system dirs; ANFS_WORK is never set in a test; never a real claude. Never install, remove or implode against the real HOME. Never print secrets.
- bats: never a bare `wait`; never a mid-test bare `! cmd` (use `not`).
- Run tests with `anfs work run <job> <repo> -- ... </dev/null`.

## Done when

- The adapter and the settings writer live only in stack/claude; core's `claude-hook.bats` and `claude-settings.bats` are gone and their equivalents pass in stack (`bats packages/claude/tests </dev/null`).
- Core's full suite passes: `anfs work run <job> core -- packages/anfs/tests/all </dev/null`, its last line quoted verbatim.
- `to-stack-log.md` beside this plan: what moved where, the choices made, what "claude" is left in core and why, the by-hand steps.
