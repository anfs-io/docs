---
plan: agents/06-coordinator (anfs-key)
job: anfs-key
created_at: "2026-10-28T14:00:00+08:00"
---

# Log: `anfs: enabled|none` per space, `ANFS_ENABLED` for the machine

The plan is `anfs-key.md`. Built on core `bf98e63`, stack `bf7f6f6`, docs `870fc4b`.

## What changed where

| Where | What |
| --- | --- |
| core `lib/anfs/lease.sh` | `anfs_space_enabled <space id>`: the space's recorded `anfs:` (`$ANFS_LEASES_HOME/<id>/anfs.policy`), else `ANFS_ENABLED`, else `enabled`; anything but `enabled` is `none`; 0 enabled, 1 none, the value in `REPLY`. Plain reads, no fork. The header lists the two policy files beside the lease. |
| core `~/.config/anfs/anfs.env` | `#ANFS_ENABLED=enabled`, with its comment, in a new "coding-agent sessions" group (so `anfs config get|set|unset|list` has it and `settings.bats` holds it). |
| core `wsm` | `_coord_load`'s one yq now also reads `anfs:` (its YAML tag and its value when a string); `_anfs_parse`; `_coord_record` writes or deletes one policy file; `_space_coordinator` records `coordinator.policy` and `anfs.policy` (install, install `-n`, `id --new`); `_coord_state` compares both, so `wsm ls`'s `coordinator outdated` covers `anfs:`; `_coord_unset` (remove) deletes both; `wsm ls` warns on a bad `anfs:`. |
| core `AGENTS.md` | a `space.yml`'s `anfs:` bullet in "wsm: spaces" (values, precedence, the record, takes effect at the next `wsm install`, `ANFS_COORDINATOR`/`ANFS_INBOX_HINT` unchanged); `ANFS_ENABLED` under "Configuration" beside anfs's own settings; the Claude Code settings bullet loses `CLAUDE_ANFS_STATUSLINE`; the Leases section's adapter bullet says every entry asks `anfs_space_enabled` first. |
| core `wsm/README.md` | the coordinator row names `anfs:`, `ANFS_ENABLED` and `anfs.policy`. |
| core tests | `wsm/tests/coordinator.bats` +4: install records, absent records nothing (and deletes a stale record), ls outdated, dry run, remove; bad values warn in install and ls and are `none`; `id --new` records it; `anfs_space_enabled` precedence both ways (env, `anfs.local.env`, the shipped `anfs.env`, the record). `helper.bash` unsets `ANFS_ENABLED`. |
| stack `claude/.../hook` | right after the space is found: `anfs_space_enabled "$HOOK_SID" \|\| exit 0`, before the status line and every other entry. Its header says so. |
| stack `claude/.../settings` | no `config` group, no `anfs_tool_paths claude-anfs`, no `config.sh`, no `CLAUDE_ANFS_STATUSLINE`, no `anfs_config_changed`; `_statusline` always returns ours; install writes it when the slot is free or ours. Still `CLI_TOOL=claude-anfs` (its messages and help name). |
| stack `claude` package | deleted `home/.config/claude-anfs/` and `home/.config/claude/plugins.d/`; `install.sh` loses `PLUGINS_DIR`, `REPOS`, `x_install` and the `rm -rf`; `claude.zsh` loses `_claude_plugin_dirs` and the `--plugin-dir` flags (the `cc` aliases stay; `_invoke_claude` is now `claude "$@"`); `package.yml`'s description drops "its plugin marketplaces". |
| stack docs | `claude/README.md`: a paragraph on `anfs:`/`ANFS_ENABLED`, the settings table's `claude-anfs.env` row gone, the status line section (always written; hide it with `anfs: none` or `ANFS_ENABLED=none`), the hook's exit list, the tests; `AGENTS.md`'s "Harness adapters": no on/off setting in an adapter, `anfs_space_enabled` for every harness. |
| stack tests | `hook.bats` +4: `anfs: none` silences every entry and the status line (and a nested space's own `anfs:` decides there); absent follows `ANFS_ENABLED` both ways (file and environment; a space with no id too); the space's value beats the default both ways; a bad value is silent. `settings.bats`: the off/maybe and `settings config` tests replaced by "no switch: no settings config, no claude-anfs file, the old variable ignored; no plugin directories". `helper.bash`: no claude-anfs home or link, unsets `ANFS_ENABLED`. |

## Choices the plan left to me

1. **A sibling file, `$ANFS_STATE_HOME/leases/<space id>/anfs.policy`**, not a field in `coordinator.policy`. One line, `enabled` or `none`; no file when the space says nothing (install deletes one left from before, saying `anfs: unset (the machine's ANFS_ENABLED)`). Why: "absent" must be visible to the reader (a missing file), `coordinator.policy`'s readers stay as they are, and the adapter reads it with one `read`.
2. **`anfs_space_enabled` takes the space id, not the directory.** The record is keyed by id, and every adapter already has the id from `anfs_events_space_at` (the deepest space at or above its directory). A space with no id has no record: the machine's default applies to it (only the status line runs there anyway).
3. **It lives in `lease.sh`**, beside the lease files it reads, which every adapter sources already. No new reader for core's config: `paths.sh` already loads `anfs.env`/`anfs.local.env` fork-free with the environment winning, so the function reads `${ANFS_ENABLED:-enabled}`.
4. **A bad `ANFS_ENABLED` is `none` too**, like a bad `anfs:` (the plan names only the latter). Nothing warns about it: it is read on the status line path.
5. **`wsm ls`'s `coordinator outdated` covers `anfs:`** (and `--json`'s `coordinator`), instead of a new `anfs outdated` note: no new note for the ui's `kinds.rb` help or AGENTS.md's keys table, and its help text ("the coordinator policy recorded at install is not what space.yml says now: wsm install") is still right.
6. **`wsm ls` warns about a bad `anfs:`** as the plan asks. It did not, and still does not, warn about a bad `coordinator:` (only install does, contrary to the plan's "as it does"); I left that alone.
7. **`_invoke_claude`'s `--debug`** only printed the plugin flags, so it went with them: `cc --debug` now reaches Claude Code's own `--debug`.
8. One commit per repo.

## Tests

- core, `bats packages/wsm/tests/coordinator.bats` (while working): 10 tests, 0 failures.
- core, `packages/anfs/tests/all` (after the core commit): `885 passed, 1 failed, 63 files (pmm and pcm off), 8 at a time, 81s` (wall 1:23.90). The one failure is `events.bats` 17 ("anfs events ls: --type ..., --after"), the known date-dependent one; nothing else failed.
- stack, `bats packages/claude/tests` (after the stack commit): 30 tests, 0 failures, 40.8 s wall (`hook.bats` 21, `settings.bats` 9). The `Killed: 9` lines are the teardown of the fake sessions, as before.
- The four new hook tests were checked to fail with the hook's `anfs_space_enabled` line replaced by `true`.
- Not run: a real Claude Code session, Linux, any install against the real HOME.

## By hand after merge (no migration code)

stack/claude's hook now calls core's `anfs_space_enabled`: with an older core the call fails and the hook does nothing anywhere, so core goes in first (one `ppm install` below does both, in order).

1. Merge `anfs-key` (core, stack, docs); rebase first if main moved.
2. `anfs src update core stack`, then `ppm install core/anfs core/wsm stack/claude`. stack/claude's install writes our `statusLine` again if you had turned it off (unless you have one of your own).
3. If you had `CLAUDE_ANFS_STATUSLINE=off`: it is ignored now; set `anfs: none` in the spaces that should show nothing, or `anfs config set ANFS_ENABLED=none` for the machine (spaces saying `anfs: enabled` still act).
4. `wsm install` the installed spaces (e.g. `wsm install anfs-dev/` and each other source's root spec) so each explicit `anfs:` is recorded; `wsm ls` says `coordinator outdated` for a space whose `space.yml` has an `anfs:` not yet recorded.
5. `rm -rf ~/.config/claude-anfs ~/.cache/claude/plugins ~/.config/claude/plugins.d` if left behind (a dangling link or an empty directory where the package's files were), then `rmdir ~/.config/claude` if it is empty.
6. Restart Claude Code sessions (and open a new shell for `cc`, whose function changed). A space switched to `none` while a session holds its coordinator lease: that session's hooks stop, so the lease is not released and expires or dies with the session; nothing else is needed.

## Open questions

1. **`wsm ls` does not warn about a bad `coordinator:`** while it now warns about a bad `anfs:`. **Recommendation:** make it warn for both (one line in `cmd_ls`, beside the `anfs:` one) in a later polish, if wanted.
2. **A space with no id ignores its `anfs:`** (there is nowhere to record it; the machine's default applies). Only its status line ever showed anything. **Recommendation:** accept; `wsm ls` already says `no id`.
3. **`settings help` still says `claude-anfs`** though the tool has no settings now. **Recommendation:** accept (it is the messages' prefix); rename only if a `~/.local/bin` command is ever made.
