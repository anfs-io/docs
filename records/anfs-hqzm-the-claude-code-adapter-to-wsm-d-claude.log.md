---
plan: agents/06-coordinator (wsm-d)
job: wsm-d
created_at: "2026-10-28T14:00:00+08:00"
---

# Log: the Claude Code adapter to `wsm.d/claude`, `ANFS_ENABLED` to wsm as `WSM_ANFS`

The plan is `wsm-d.md`. Built on core `d8d7714`, stack `1bcaa2d`, runtime `092804b`, docs `7332e4c`.

## What moved where

| From | To |
| --- | --- |
| stack/claude `home/.local/lib/anfs.d/claude/{hook,settings}`, `links: [.local/lib/anfs.d/claude/]` | `home/.local/lib/wsm.d/claude/`, `links: [.local/lib/wsm.d/claude/]` (git mv, contents otherwise as they were) |
| the hook's and settings' library lookup `${BASH_SOURCE[0]%/anfs.d/claude/hook}/anfs` | `%/wsm.d/claude/hook` (and `/settings`): `<lib>/anfs` from `<lib>/wsm.d/claude/`, the same fixed sibling |
| settings' ownership: handlers and statusLine whose command ends `/anfs[.]d/claude/hook`; written hook `$ANFS_LIB_ROOT/anfs.d/claude/hook` | `/wsm[.]d/claude/hook`; `$ANFS_LIB_ROOT/wsm.d/claude/hook` |
| core/anfs `anfs.env`'s `#ANFS_ENABLED=enabled` (its "coding-agent sessions" group) | core/wsm `wsm.env`'s `#WSM_ANFS=enabled`, with a comment: the default for a space whose `space.yml` has no `anfs:` key |
| lease.sh's `anfs_space_enabled`: `${ANFS_ENABLED:-enabled}` (paths.sh had loaded anfs's files) | `anfs_conf_value wsm WSM_ANFS`, else `enabled`; contract unchanged (0 enabled, 1 none, the record first) |
| events.sh's `_anfs_ev_root`: its own loop over wsm's two files for `WSM_SPACES_HOME` | the same `anfs_conf_value wsm WSM_SPACES_HOME` |

- New in core's paths.sh: `anfs_conf_value <tool> <name>`, one setting of a tool whose settings are not loaded in this process: the environment when set and not empty, else `<tool>.local.env`'s line, else `<tool>.env`'s active line, `~` expanded (`anfs_conf_expand`), into `REPLY`; 1 and `""` when none sets it (a commented default is the caller's). config.sh's parsing rules (`_anfs_conf_parse`: read, never sourced), no fork, nothing exported.
- wsm: its coordinator comment says the adapter extends wsm from the harness's package (`~/.local/lib/wsm.d/<package>/`); `wsm install`'s message for a removed `anfs:` is `anfs: unset (the machine's WSM_ANFS)` (and `would unset ... (the machine's WSM_ANFS)` with `-n`). `wsm config get|set|unset|list` has `WSM_ANFS` because `wsm.env` declares it; nothing else in wsm changed.
- Docs: core AGENTS.md (the `anfs:` bullet, the Claude Code settings bullet, the Configuration section loses the `ANFS_ENABLED` bullet and gains one on `anfs_conf_value`, the Leases adapter bullet, Key Files' `wsm.d/<package>/`, Linking's rule with `ppm.d` and `wsm.d` as the examples and "anfs has no `anfs.d`: nothing extends it"), the wsm README's coordinator row, `sh/wsm.sh`'s comment, paths.sh's library comment. stack AGENTS.md (where a package extends a tool: stack/claude is wsm's extension; Harness adapters), stack/claude's README, `install.sh`, `package.yml`, the two scripts' headers and help epilogue. runtime README line 118.
- `git grep` for `anfs.d` and `ANFS_ENABLED` in core, stack and runtime now finds only the tests that prove the old name is not read (core `coordinator.bats`, stack `hook.bats`, stack README's test list) and stack's `settings.bats` test that an entry at the old `anfs.d/claude/hook` is not ours. Nothing else in the other installed sources (anfs-dev, rws, roteoh, lgat, user, cnfs, anfs-admin) names either, outside `units/` and `notes/` history (checked read-only).

## Choices the plan left to me

1. **`anfs_space_enabled` stays in `lease.sh`.** It reads `anfs.policy` beside the lease in `$ANFS_LEASES_HOME/<id>/`, every adapter sources `lease.sh` already, and the function is six lines: a wsm-specific file in `lib/anfs/` would hold one function and cost every adapter (and the status line) one more `source`. What is wsm's about it, the setting, is read through the generic reader.
2. **A generic reader in paths.sh, `anfs_conf_value <tool> <name>`, not a wsm-only one.** paths.sh is "the one reader of the settings files"; events.sh already had a private copy of the same loop for `WSM_SPACES_HOME`, which now uses it, so there is one reader for "a setting of a tool not loaded here".
3. **An empty value in the environment is no value** for `anfs_conf_value` (it falls to the files), as `_anfs_ev_root` did and as `${ANFS_ENABLED:-enabled}` treated an empty one. It differs from `anfs_load_conf` (where an empty exported value wins), which only matters for `WSM_ANFS=` set empty: before, that was `enabled`; now the files decide. A file line `WSM_ANFS=` (empty) is `enabled` too (the default).
4. **Nothing validates `WSM_ANFS`** in `wsm config set`, as `ANFS_ENABLED` had nothing in `anfs config set`; a bad value is `none` (lease.sh), as before.
5. **settings.bats's foreign-path test now uses the last old path**, `anfs.d/claude/hook` (it used `claude/anfs/hook`): an entry there is not ours, kept by install and remove. That is why step 1 below needs the old code.
6. **Tests**: core `coordinator.bats`'s `anfs_space_enabled` test moves to `WSM_ANFS` with every assertion kept (environment, `wsm.local.env`, the shipped `wsm.env` linked with its commented default, the record both ways, a bad value), plus an empty environment value; a new test: `wsm config get` gives `enabled`, `set WSM_ANFS=none` writes `wsm.local.env` and `anfs_space_enabled` says none, `unset` brings it back, `ANFS_ENABLED=none` in `anfs.local.env` and the environment is ignored, `anfs.env` no longer names it. core `conf.bats` +1: `anfs_conf_value` (local over shipped, a commented default is no value, `~` expanded, a missing tool is 1, nothing exported, the environment wins, empty is no value, `PCM_CONFIG_HOME` moves the files, no `$(` or backtick in the function). The wsm helper unsets `WSM_ANFS`. stack `hook.bats`: `machine` writes `WSM_ANFS` into `wsm.local.env`; the default test adds `wsm.env`'s active line and that `ANFS_ENABLED` (file and environment) is ignored; the precedence test uses `WSM_ANFS`; the gate test's copy lives at `<lib>/wsm.d/claude/hook`. stack `helper.bash` links `wsm.d/claude` and unsets `WSM_ANFS`.
7. One commit per repo.

## Commits (branch wsm-d, not pushed)

| Repo | Commit | What |
| --- | --- | --- |
| core | `9717640` | anfs, wsm: `WSM_ANFS`, `anfs_conf_value`, the docs and tests above |
| stack | `6333006` | claude: `lib/wsm.d/claude/`, ownership at `/wsm.d/claude/hook`, README, AGENTS.md, tests |
| runtime | `98479ee` | README line 118 |
| docs | (this) | this log |

No version was bumped by hand; the pre-push hook does it.

## Tests

Every run was `anfs work run wsm-d <repo> -- <cmd> </dev/null`. The tests use a temp HOME with every `XDG_*`, the anfs, wsm and anfsd homes and `WSM_SPACES_HOME` inside the test's temp directory; `ANFS_WORK` is never set in one; PATH is stubs and system directories; no real claude, harness or podman ran; nothing was installed against the real HOME.

- core, `bats packages/wsm/tests/coordinator.bats packages/anfs/tests/settings.bats packages/anfs/tests/conf.bats` (while working): 35 tests, 0 failures, 13.9 s wall; `conf.bats events.bats` after adding the `anfs_conf_value` test: 49 tests, 0 failures.
- core, `packages/anfs/tests/all`, before the commit: `891 passed, 0 failed, 64 files (pmm and pcm off), 8 at a time, 77s` (wall 79.9 s).
- core, `packages/anfs/tests/all`, after the commit, first run: `890 passed, 1 failed, 64 files (pmm and pcm off), 8 at a time, 97s` (wall 99.3 s). The failure was `listen.bats` 14 ("--max: exit 3, nothing printed; the lease working again", `until_ 5 ended 1`), a timing bound under load (listen.bats took 76 s instead of about 15); `bats packages/wsm/tests/listen.bats` alone: 15 tests, 0 failures, 14.6 s wall.
- core, `packages/anfs/tests/all`, after the commit, final: `891 passed, 0 failed, 64 files (pmm and pcm off), 8 at a time, 76s` (wall 78.2 s).
- stack, `bats packages/claude/tests` (after the commit, against the job's core beside it): 31 tests, 0 failures, 41.2 s wall (hook.bats 22, settings.bats 9). The `Killed: 9` lines are the fake sessions' teardown, as before.
- Not run: a real Claude Code session, Linux, the round trips, any install against the real HOME.

## Rehearsal of the by-hand steps

Rehearsed once in a scratch HOME (not a test, not committed), every `XDG_*` under it, run with `env -i` (no `ANFS_*`, `WSM_*` or `CLAUDE*` from this session), PATH the scratch `~/.local/bin`, Homebrew's and the system's. Sources: core and stack at their base commits (`git archive` into git repos at `sources/{core,stack}`), `lib/anfs`, `lib/ppm` and `bin/ppm` linked by hand, then `ppm install -c -s core/anfs core/ppm core/wsm stack/claude` (the old code; `-c`, so the old `settings install` was run by hand for `post_install`), a `~/.claude/settings.json` holding `{"model":"opus"}`, `anfs config set ANFS_ENABLED=none`. Then step 1, the sources replaced by the job's commits (`git archive wsm-d`, committed), and steps 3 to 6 (`-c` again, the new `settings install` by hand for `post_install`).

Results: step 1 printed `claude settings: stack/claude's hooks (and status line) taken out of ~/.claude/settings.json`, leaving `{"model": "opus"}`; after the update `anfs.d/claude` was a dangling link; the reinstall took it away (and the tracker's path) and made `wsm.d/claude` one link (`stack/claude.yml` tracks `.local/lib/wsm.d/claude`); `rmdir ~/.local/lib/anfs.d` worked; `settings install` wrote 6 entries at `/wsm.d/claude/hook`, 0 at `/anfs.d/claude/hook`, `settings status` said `ok`, the person's `model` kept; `wsm config set WSM_ANFS=none` and `anfs config unset ANFS_ENABLED` did what they say, `wsm config get WSM_ANFS` was `none`, `anfs config list` had no `ANFS_ENABLED`, and `anfs_space_enabled` answered `1:none`. No source was written to.

One side effect: the first scratch `ppm install` ran `brew update` (ppm's Homebrew cache stamp was not in the scratch HOME; `-c` does not skip it). It changes nothing of the person's but Homebrew's own index. The later runs set `PPM_BREW_UPDATE_CACHE_DURATION`.

## By hand after merge (no migration code)

Order matters: the old adapter's entries in `~/.claude/settings.json` are taken out only by the old `settings` (the new one does not own `/anfs.d/claude/hook`), and the old hook file is gone the moment stack updates. Step 1 needs the old stack checkout; steps 3 to 6 need the new code.

1. **Before the update** (the old stack/claude, still at `~/.local/lib/anfs.d/claude/`): `~/.local/lib/anfs.d/claude/settings remove`. It prints `claude settings: stack/claude's hooks (and status line) taken out of ~/.claude/settings.json` (or nothing when they are not there).
   - Already updated? Take them out with jq: `f=~/.claude/settings.json; jq '.hooks |= (map_values(map(.hooks |= map(select((.command // "") | test("/anfs[.]d/claude/hook$") | not))) | map(select(.hooks | length > 0))) | with_entries(select(.value | length > 0))) | if ((.statusLine.command // "") | test("/anfs[.]d/claude/hook.?[[:space:]]+statusline$")) then del(.statusLine) else . end | if .hooks == {} then del(.hooks) else . end' "$f" > "$f.new" && mv "$f.new" "$f" && chmod 600 "$f"`.
2. Merge `wsm-d` (core, stack, runtime, docs); rebase first if main moved. Then `anfs src update core stack`.
3. `ppm install core/anfs core/wsm stack/claude` (the new code). Expect `claude settings: written (~/.claude/settings.json: the coordinator's hooks and the status line)` from stack/claude. The reinstall takes away the dangling `~/.local/lib/anfs.d/claude` link and its tracker path, and links `~/.local/lib/wsm.d/claude`.
4. `rmdir ~/.local/lib/anfs.d` (empty after step 3).
5. Only if `grep ANFS_ENABLED ~/.config/anfs/anfs.local.env` shows a line: `wsm config set WSM_ANFS=<that value>` (`none` or `enabled`), then `anfs config unset ANFS_ENABLED`. An exported `ANFS_ENABLED` in a shell rc becomes `export WSM_ANFS=...` the same way.
6. Check: `ls -l ~/.local/lib ~/.local/lib/wsm.d` shows `wsm.d/claude` a link and no `anfs.d`; `grep -c /wsm.d/claude/hook ~/.claude/settings.json` is 6 (5 with your own statusLine); `grep -c /anfs.d/claude/hook ~/.claude/settings.json` is 0; `~/.local/lib/wsm.d/claude/settings status` says `claude settings: ok (~/.claude/settings.json)`; `wsm config get WSM_ANFS` is `enabled` (or what step 5 set).
7. Restart open Claude Code sessions: they keep the old hook command until restarted, and the old hook file is gone, so their hooks fail until then. A coordinator lease they held is taken over as usual.
8. A composed statusLine of your own that ran `~/.local/lib/anfs.d/claude/hook statusline` must now run `~/.local/lib/wsm.d/claude/hook statusline`.

## Open questions

1. **`WSM_ANFS` is declared in `wsm.env` but read by core/anfs's `lease.sh`**, not by wsm's script: settings.bats's "the code reads it" check passes for wsm only because wsm's messages and comments name it. **Recommendation:** accept; if it grates, settings.bats could count `anfs_conf_value <tool> <NAME>` calls in `lib/anfs` as reads of that tool's settings.
2. **`settings help` still says `claude-anfs`** and its messages are prefixed `claude-anfs:` though the scripts now extend wsm. **Recommendation:** accept for now (a rename touches every message and test); rename to `claude-wsm` in a later polish if wanted.
3. **The scratch rehearsal ran `brew update` once** (above). **Recommendation:** a future rehearsal sets `PPM_BREW_UPDATE_CACHE_DURATION` from the start.
