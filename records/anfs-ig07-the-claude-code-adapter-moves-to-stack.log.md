---
plan: agents/06-coordinator (to-stack)
job: claude-to-stack
created_at: "2026-10-27T14:00:00+08:00"
---

# Log: the Claude Code adapter moves to stack/claude

The plan is `to-stack.md`. Built on core `05f4364`, stack `7a0dea9`. A relocation: the hook's entries, the JSON shapes and the outputs are unchanged, except where a message named wsm (below).

## What moved where

| From (core) | To (stack/claude) |
| --- | --- |
| `packages/anfs/home/.local/lib/anfs/claude/hook` (installed `~/.local/lib/anfs/claude/hook`) | `home/.local/lib/claude/anfs/hook` (installed `~/.local/lib/claude/anfs/hook`) |
| wsm's `_claude_want`, `_claude_statusline`, `_claude_merged`, `_claude_state`, `_claude_why`, `_claude_install`, `_claude_remove`, `cmd___claude`, `CLAUDE_HOOK_TIMEOUT` | `home/.local/lib/claude/anfs/settings install\|remove\|status` |
| wsm's `anfs_config_changed` for `WSM_CLAUDE_STATUSLINE`; `wsm.env`'s line | the same callback for `CLAUDE_ANFS_STATUSLINE`; `home/.config/claude-anfs/claude-anfs.env` |
| `wsm ls`'s stderr warning (the hooks outdated, invalid or refused) | `settings status` (warns and exits 1 for those three) |
| core/wsm `install.sh`: `post_install`/`post_remove` running `wsm __claude install\|remove` | stack/claude `install.sh`: `post_install`/`post_remove` running the package's own `settings install\|remove` |
| `anfs/tests/claude-hook.bats` (17) | `tests/hook.bats` (17), with `tests/helper.bash` |
| `wsm/tests/claude-settings.bats` (13) | `tests/settings.bats` (9) for the settings writer; core's `wsm/tests/coordinator.bats` (6) for what stays in core |
| the adapter's and the status line's prose in core AGENTS.md and the wsm README | stack/claude's `README.md`; a "Harness adapters" section in stack's AGENTS.md |

- The hook finds core's libraries as `<lib>/claude/anfs/hook` → `<lib>/anfs`, else `~/.local/lib/anfs`; nothing else in it changed. The settings script finds them the same way.
- The merge's ownership test is the new path: our handlers are those whose `command` ends `/claude/anfs/hook`, our statusLine the one whose command ends in that path (optionally quoted) and `statusline`. The written hook path is `$ANFS_LIB_ROOT/claude/anfs/hook` (`~/.local/lib/claude/anfs/hook`, absolute).
- Messages that named wsm now name the package: `stack/claude's Claude Code hooks are outdated: ppm install stack/claude writes them` (and the invalid and refused ones), `claude settings: stack/claude's hooks (and status line) taken out of ...`, the ppm_fail line (`stack/claude could not write its Claude Code hooks (above): fix that, then ppm install stack/claude`). Warnings are prefixed `claude-anfs:` instead of `wsm:`. Every `claude settings: ...` line on stdout is as it was.
- Stays in core, as the plan says: leases, `wsm lease`, `wsm listen --hook`, `coordinator:` and its recorded `coordinator.policy`, the lease kinds, anfsd's inbox summary. The wsm section is now "The coordinator: each space's policy", naming stack/claude as Claude Code's adapter. config.sh's generic `anfs_config_changed` callback stays (stack/claude's settings uses it).
- package.yml's `description:` now says the package carries anfs's coordinator hooks.

## Choices the plan left to me

1. **Where `CLAUDE_ANFS_STATUSLINE` is read from: core's config group, under the tool name `claude-anfs`.** The settings script is a small cli.sh tool (`CLI_TOOL=claude-anfs`, so its settings' prefix is exactly the plan's `CLAUDE_ANFS_`): `anfs_tool_paths claude-anfs` loads `~/.config/claude-anfs/claude-anfs.env` (shipped, `#CLAUDE_ANFS_STATUSLINE=on`) and `claude-anfs.local.env`, the environment winning, as for every tool. `settings config set|unset CLAUDE_ANFS_STATUSLINE` writes the local file and rewrites `~/.claude/settings.json` at once (as `wsm config set` did), and `anfs config list --all` shows it. Why: the same precedence and command a person already knows, nothing new in core. Rejected: an install-time environment variable (lost at the next `ppm install` unless exported, and invisible); a tool named `claude` (its messages and usage would read `claude: ...`/`claude config set`, Claude Code's own command, and `CLAUDE_CONFIG_HOME` would sit beside Claude Code's `CLAUDE_CONFIG_DIR`). The cost: `settings help` says `Usage: claude-anfs <command>`; its epilogue says that `claude-anfs` is `~/.local/lib/claude/anfs/settings`.
2. **`post_install`, not `x_install`.** The plan says `x_install`, but ppm runs no such hook: the `x_` prefix is how the package turned the marketplace clones off (`git log -S x_install` shows it since `425f33f`). So the settings go in at `post_install` (after the stow), and the clones stay off.
3. **`settings status`**: one line, `claude settings: <ok|missing|outdated|invalid|refused> (~/.claude/settings.json)`; for the last three, the warning wsm ls used to print and exit 1. ppm has no doctor hook for packages, so there is nothing else to hook into. A setting changed by hand in the file shows as `outdated` until `settings install`.
4. **The tests' core**: `ANFS_TEST_LIB` (stack's convention), else the core checkout beside this stack checkout (a job's worktrees, anfs-dev's clones), else the installed libraries' source. They need core's wsm too (spaces, `wsm listen`), found from that same checkout. stack/claude has its own `helper.bash` (core's wsm helper `load`s relative to the test file's directory, so it cannot be loaded from stack): a temp HOME linked as ppm links it, every `XDG_*`, the anfs, wsm and claude-anfs homes, `ANFSD_STATE_HOME` and `WSM_SPACES_HOME` inside the test's temp directory, `claude_guard` checking them, `ANFS_WORK`, a run's variables and `CLAUDE*` unset; PATH is the stubs, bash's, yq's and jq's directories and the system's.
5. **Every old assertion is still made.** `wsm ls`'s "says nothing" and "warns" checks are `settings status`'s `missing`/`ok` (exit 0) and the warning (exit 1). The old "another setting leaves the file alone" (`wsm config set WSM_SPACES_HOME`) has no twin, claude-anfs having one setting: a name that is not a setting is refused (64) and the file left alone instead. New: `install.sh`'s `ppm_fail` on a refused file; help and an unknown command. The core-side assertions (`sh/wsm.sh` in bash and zsh, the recorded policy and its invalid forms, no id, dry run, listen's wake set, no space `.claude/`) are in core's `wsm/tests/coordinator.bats`, plus a new test that wsm has no `__claude` (64) and `wsm ls` says nothing even of a broken `~/.claude/settings.json`.
6. **The slow tag** stays on hook.bats's SessionStart pair (and `timing` on the idle bound), as documentation: stack has no runner that filters tags, so `bats packages/claude/tests` runs them. The `slow-when:` line is gone (core's runner.bats checks only core's files), and core AGENTS.md's slow list no longer names claude-hook.bats.
7. **`ANFS_COORDINATOR` and `ANFS_INBOX_HINT`** are no longer read anywhere in core: they leave core's `settings.bats` not-settings list and the wsm test helper's unsets; stack/claude's helper unsets them.

## What "claude" is left in core's packages, and why

`git grep -i claude -- packages` after the move:

- **Data values**: `coordinator:`'s `claude` (wsm's `_coord_parse`, the recorded `claude hooks|claude task` lines, its warnings); the lease kinds (`--kind KIND: ... claude, herdr, firstmate, shell`); lease.sh's example lease (`claude:5a52e1c0`, kind `claude`); events' `--by` example glob (`claude:*`); psm's agent ids and names (`claude-code`, "Claude Code", skill.sh's mapping) and the skills directories (`.claude/skills`, wsm's and psm's lists of agent directories).
- **Help examples and comments naming it as an example**: `wsm listen --hook`'s help ("Claude Code's asyncRewake form"), wsm's coordinator section and batch comments, `sh/wsm.sh`'s, config.sh's and lease.sh's comments, the wsm README's coordinator row, AGENTS.md (the "Claude Code settings" pointer, dispatch's harness table), psm's AGENTS.md on Claude Code's skill loading, pcm's legacy README note.
- **Tests**: every suite's `unset "${!CLAUDE@}"` and isolation.bats's rule for it; actors `claude:...` in events, listen and fixture data; ids.bats's and coordinator.bats's recorded `claude hooks|claude task`.
- **Code that is about Claude Code and is not the adapter (not in this plan; flagged)**:
  - events.sh's actor detection: `CLAUDECODE=1` gives `claude:<8 of CLAUDE_CODE_SESSION_ID>` for every tool run inside a Claude Code session; interaction.sh records `CLAUDE_CODE_SESSION_ID` as an interaction's `session`.
  - anfsd's dispatch of the `claude` harness (`ANFSD_CLAUDE_BARE`, `anfs agents logs` rendering claude's stream), which lives with the other harnesses (opencode, pi, antigravity) in the runtime and core/anfsd.

## Commits (branch claude-to-stack, not pushed)

| Repo | Commit | What |
| --- | --- | --- |
| core | `bf98e63` | anfs, wsm: the adapter and the settings writer gone; wsm's coordinator section; coordinator.bats; settings.bats, the wsm helper; AGENTS.md, the wsm README, config.sh's and lease.sh's comments |
| stack | `51db8d8` | claude: `lib/claude/anfs/hook`, `lib/claude/anfs/settings`, `claude-anfs.env`, install.sh's `post_install`/`post_remove`, tests (hook.bats, settings.bats, helper.bash), README, description |
| stack | `bf7f6f6` | AGENTS.md: "Harness adapters" |
| docs | (this) | this log |

No version was bumped by hand; the pre-push hook does it.

## Tests

Every run was `anfs work run claude-to-stack <repo> -- <cmd> </dev/null`. The tests use a temp HOME with every `XDG_*`, `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME` (and stack's claude-anfs home) inside the test's temp directory; `ANFS_WORK` was never set; the fake Claude Code is bash under another name; no real claude, harness or podman ran; nothing was installed.

- stack, `bats packages/claude/tests`: **26 passing, 0 failures, 38.2 s** (hook.bats 17 alone: 34.6 s; settings.bats 9 alone: 4.2 s). Run against the job's core (the checkout beside stack). The `Killed: 9` lines bats prints are the teardown's `kill -9` of the fake sessions; the original claude-hook.bats prints the same 20 (checked on a copy of core's HEAD).
- core, `bats packages/wsm/tests/coordinator.bats`: **6 passing, 0 failures, 8.2 s**.
- core, `packages/anfs/tests/all`, first run: `880 passed, 2 failed, 63 files (pmm and pcm off), 8 at a time, 128s`.
  - `rpc.bats` 20 ("without --token (a unix socket) a first token line is read and ignored") failed under the parallel load and passed alone (rpc.bats flaked the same way in 06b2's log).
  - `events.bats` 17 ("anfs events ls: --type ..., --after") fails alone too, and fails the same on an untouched copy of core's base (`05f4364`): a date bomb in the test, not this change. `some_events` writes `h` at 2026-10-27T11:20Z and `r-2` at 2026-11-02, then `emit a.b now`; between those two dates `now` sorts between them, so `--after h` lists `now` first, not `r-2`. It passes again after 2026-11-02.
- core, `packages/anfs/tests/all`, final run (after the commit): `881 passed, 1 failed, 63 files (pmm and pcm off), 8 at a time, 77s`; the one failure is events.bats 17 above.
- Not run: a real Claude Code session, Linux, any install against the real HOME.

## By hand after merge (no migration code)

The old hook path is deleted, not aliased: nothing takes the old entries out of `~/.claude/settings.json` for you, and `~/.local/lib/anfs` is a link into core's checkout, so the old hook file is gone the moment the source updates.

1. Merge `claude-to-stack` (core, stack, docs); rebase first if main moved.
2. **Before `anfs src update`**, while the installed wsm is still the old one: `wsm __claude remove`. It takes the old hooks and status line out of `~/.claude/settings.json` (it prints `claude settings: wsm's hooks (and status line) taken out of ~/.claude/settings.json`, or nothing when they are not there).
   - Already updated? Take them out with jq: `f=~/.claude/settings.json; jq '.hooks |= (map_values(map(.hooks |= map(select((.command // "") | test("/anfs/claude/hook$") | not))) | map(select(.hooks | length > 0))) | with_entries(select(.value | length > 0))) | if ((.statusLine.command // "") | test("/anfs/claude/hook.?[[:space:]]+statusline$")) then del(.statusLine) else . end | if .hooks == {} then del(.hooks) else . end' "$f" > "$f.new" && mv "$f.new" "$f" && chmod 600 "$f"`.
3. If you had turned the status line off (`WSM_CLAUDE_STATUSLINE=off` in `~/.config/wsm/wsm.local.env`): after step 4, `wsm config unset WSM_CLAUDE_STATUSLINE` (the new wsm takes the stray line out and touches nothing else; checked) and `~/.local/lib/claude/anfs/settings config set CLAUDE_ANFS_STATUSLINE=off`. Not before the update: the old wsm would write its status line back.
4. `anfs src update core stack`, then `ppm install core/anfs core/wsm stack/claude`. Expect `claude settings: written (~/.claude/settings.json: the coordinator's hooks and the status line)` from stack/claude. If it says the file is a link or not JSON, fix that and run `ppm install stack/claude` again.
5. Check: `grep -c /claude/anfs/hook ~/.claude/settings.json` is 6 (five hooks and the status line; 5 with the status line off or yours), `grep -c /anfs/claude/hook ~/.claude/settings.json` is 0, and `~/.local/lib/claude/anfs/settings status` says `claude settings: ok (~/.claude/settings.json)`.
6. Restart open Claude Code sessions: they keep the old command until restarted, and the old hook file is gone, so their hooks fail until then. The coordinator's lease is taken over as usual (a new session at the space's root takes a dead or expired holder's).
7. anfs-dev's `runtime/README.md` (line 118) still names "core's `lib/anfs/claude/hook`" as the prompt hook: the next runtime change, or yours, should say stack/claude's `~/.local/lib/claude/anfs/hook`.

## Open questions

1. **events.sh's actor detection and interaction.sh's session read Claude Code's variables** (`CLAUDECODE`, `CLAUDE_CODE_SESSION_ID`) in core. **Recommendation:** leave them: they name who acts for every tool, and moving them would change every tool's events. If core must name no harness at all, the generic form is the existing `AI_AGENT` rule plus a per-harness environment the adapter's package sets (`ANFS_ACTOR`), a later plan.
2. **events.bats 17 is date-dependent** (above) and fails until 2026-11-02. **Recommendation:** a one-line fix in its `some_events`: put `h` and `r-2` far from the present (or set `ANFS_EVENTS_TEST_MS` for the `now` event); its own report.
3. **`settings help` says `claude-anfs`**, the tool name its settings need, while it is run as `~/.local/lib/claude/anfs/settings`. **Recommendation:** accept; if it grates, a `~/.local/bin/claude-anfs` link would make the name a command (and give `zcomp` completion).
4. **stack/claude now needs core's libraries and yq at install** (it always needed core/anfs to be installed at all; the toolkit's system stack has both). It declares no `depends:`, as no stack package depends on core's packages by name. **Recommendation:** accept.
