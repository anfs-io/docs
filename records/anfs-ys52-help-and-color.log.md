---
status: partial
summary: Phases 0, 1 and 2 landed (trustworthy ppm tests; the shared library; ppm as the reference) plus core AGENTS.md for what landed; phases 3, 4 and the rest of 5 are not started
started_at: "2026-12-14"
---

# 03 — Help, colour and output: log

## Where it stopped

Every phase is in: 0-2 (earlier sessions), 3 (pcm, pmm), the colour and quiet batch, 4 (anfs, psm,
wsm, iso; stack's vsm, chorus, ovm, ventoy, tsm, cim), the classic help's removal and 5 (docs).
Merged to core and stack main; no worktree is left. Status `done`, not `verified`: the named test
files pass but for failures that are on main too (each listed below, all in BACKLOG).

## Phase 0 — trustworthy ppm tests

- core `dc0a21e` ppm 0.3.3: core.sh's EXIT trap chains the one it finds (bats's), runs its
  cleanup first and keeps the exit status for the chained trap (a bare `(exit rc)` there ended the
  shell under bats's `set -e`, so a first attempt still lost failures; a helper function returns
  it). Sourced twice it does not chain itself. The suites' own `bats_exit=$(trap -p EXIT)` /
  `eval` restores (8 files) are gone. New `packages/ppm/tests/exit-trap.bats` (3 tests; it fails
  without the fix: checked).
- What it uncovered: nothing. All 16 ppm files passed after it, every test executed
  (callbacks, categories and list, the three without the restore, were green before too).
- BACKLOG: "ppm tests that source core.sh lose failures" removed.

## Phase 1 — the shared library

- core `584368d` anfs 0.7.0, pcm 0.5.1, pmm 0.2.2; stack `78348a0` chorus 0.2.3, ovm (obsidian)
  0.8.2, gem-local (ruby) 0.1.7, ventoy 0.3.3 (tests only).
- cli.sh: sections the default (`CLI_HELP_STYLE=classic` keeps the old block, see questions);
  bare / `-h` / `--help` / `<cmd> -h` / `<cmd> --help` as review H; `CLI_COMMON`,
  `CLI_DESCRIPTION` (else package.yml's `description:`); `cli_topic`, `help <topic>`, `help
  topics`; unknown command: one line, `did you mean`, `next: <tool> -h` (optimal string
  alignment distance ≤ 2); usage errors end with `next: <tool> <cmd> -h`; unknown list keys no
  longer listed inline; `-v/--verbose` global (before or after a command; a command's own `-v`
  wins); `cli_wants_help`; help wraps at 80 when the width is unknown (was 100), at most 100.
- log.sh: `anfs_color_on`, `anfs_paint`, `anfs_tone_sgr`; anfs_warn/anfs_die colour the tool's
  name (yellow/red) on a terminal, words unchanged; `anfs_next`, `anfs_die_next`,
  `anfs_fail_next`; `anfs_item`, `anfs_item_width`, `anfs_summary`; `anfs_run` (per-run log under
  `$ANFS_STATE_HOME/runs/`, `ANFS_RUNS_KEEP`=20 in anfs.env, `-v` shows it indented, failure: last
  10 lines + `log: ~/...`, `ANFS_RUN_DEFER` puts them under the next item), `anfs_run_report`.
- table.sh: the C2 tone map; on a terminal the flexible column is cut with `…` to the width
  (`ANFS_TABLE_FLEX`, `ANFS_TABLE_WIDTH` for tests; tput only on a terminal); an empty declared
  list says `<tool>: no <kind>s` on stderr (`ANFS_TABLE_EMPTY`, `ANFS_TABLE_EMPTY_NEXT`).
- pcm, pmm: no `gitsrc_update_stale` for `-h`/`--help` (BACKLOG "help can pull sources" fixed;
  its ppm show/list part kept as its own item, then fixed in phase 2); `pcm`/`pmm` alone is the
  bare overview (they turned an empty line into `help`).

Tests (all named files, temp HOME): registry 75/75, table 23/23, log 25/25, config 17/17,
isolation 9/9, events 32/32, interaction 10/10, report 43/43, onboard, push, stacks, system, cd,
rpc, work, callbacks, bash, inbox, ppm events/list/categories/confirm/callbacks, psm skills, wsm
lease/manage/skills: all pass. stack (with `ANFS_TEST_LIB` = the worktree's lib): chorus
check/chorus, claude settings, herdr shell, obsidian vaults, op opm, opencode service, ruby
gem-local, ssh wrapper, tailscale tsm, vsm cli pass; cim.bats only `--filter
'help|usage|unknown|option|-h'` (9/9; the whole file leaks ssh-agents, BACKLOG); ventoy 32/34.

Failures not caused here (same on main, checked): `iso.bats` 29 (BACKLOG already);
`settings.bats` 1, 2, 4 (`ANFS_LOG_ID`, `ANFS_RECORD_HELD`, ppm's `PPM_BY_WRITTEN` etc.,
`PMM_FILE`: BACKLOG); stack `ventoy.bats` 3 and 4 (`ventoy ls --json` rows: BACKLOG).

Expectations changed, and why:

- registry.bats: 5 (a group alone is `Usage: demo note <COMMAND>` and "Flags with no command
  go to", the sectioned forms); 12 (a usage error is 2-3 lines, the last `next: demo <cmd> -h`);
  17 (the `-i` row in sectioned `--help`); 18 (unknown command: one line, nearest, `next:`; was the
  whole help); 19-22 and the classic half of 58 (classic help now needs
  `CLI_HELP_STYLE=classic`: they test that style); 45 (sections is the default); 46 (`-h` has
  the one-line global flags, not the rows); 50 (examples are `--help`'s); 57 (the keys are no
  longer listed in the error; `next: cim device list -h`); 58 (list flags are `--help`'s, `-h`
  points there). New: the levels (4 tests), -v, cli_wants_help, did-you-mean.
- table.bats: new tone map, fit, empty-line tests. log.bats: new colour, next, item, run tests.
- interaction.bats 1, report.bats 1, events.bats 28, config.bats 14: the group/command help is
  sectioned now (`<COMMAND>`, `--cursor <FILE>`, wrapped details).
- settings.bats: the new internal switches are not settings (`ANFS_VERBOSE`, `ANFS_RUN_*`,
  `ANFS_TABLE_EMPTY*`, `ANFS_TABLE_FLEX`, `ANFS_TABLE_WIDTH`).
- stack chorus.bats 12, obsidian vaults.bats 14, ruby gem-local.bats 1, ventoy.bats 7: classic
  `<a|b|c>` usages and option synopses in help → the sectioned forms.

## Phase 2 — ppm, the reference

- core `a33d2f1` ppm 0.4.0; core `07158e2` AGENTS.md (phase 5 in part); anfs-dev `02556cf`
  dev 0.1.20 (hooks.bats 3 read the classic `Usage: anfs hooks <command>`: phase 1's change,
  found here).

Done: `CLI_DESCRIPTION`, `CLI_COMMON="list install
remove show"`, examples (`list`, `install`, `remove`, `show`, `deps`, `path`), the argument's help
for `install`; help needs no source list; `list` is what is installed (and outdated, gone) by
default, `--all` (and any pattern or filter) adds the rest, `--json` is every package always (its
readers); an empty list says `ppm: no packages installed` / `next: ppm list --all`; `show` says
list's word (`Status: outdated (v0.9.0)`) and leaves the file list and `home/` tree to `--files`;
`path -v` → `path -a/--all`; the `echo "Error: ..."` lines go (file.sh: `anfs_die`, same exit 1;
not found: `anfs_die_next ... next: ppm list --all '<name>*'`); install: one line of what is about
to happen, `anfs_item` per package (`installed 0.1.0`, `updated 0.1.0 → 0.2.0`, `reinstalled`,
`failed <why>`), a summary when more than one package or a failure, `next: ppm install -v <the
failed>`; brew update, brew/cask installs, mise install and the hooks through `anfs_run`; package
messages as `note <pkg>: ...` after the summary (no `=== Package Messages ===` banner).

Sizes, 80 columns, a temp HOME on the worktree (lines / widest; review limits 15 / 40 / 80; a
command 25 / 60):

| ppm | before (review) | after phase 1 | after phase 2 |
| --- | --- | --- | --- |
| bare | 33 / 106 (= -h = --help) | 8 / 77 | 10 / 69 |
| `-h` | 33 / 106 | 23 / 78 | 23 / 78 |
| `--help` | 33 / 106 | 39 / 80 | 39 / 80 |
| `bogus` | 34 lines (the help) | 2 | 2 |
| `install -h` / `--help` | 11 / 81 (identical) | 16 / 79 | 19 / 79, 39 / 80 |
| `list -h` / `--help` | | | 10 / 61, 50 / 80 |

All tools after phase 1 (bare / -h / --help lines, widest of --help): pcm 9/31/168 (113), pmm
9/32/216 (117), psm 9/21/53 (80), wsm 8/25/89 (102), anfs 9/37/54 (89), iso 7/18/29 (78), cim
8/23/54 (97), vsm 8/17/35 (87), chorus 7/18/47 (96), ovm 8/31/72 (99), ventoy 7/15/52 (102), tsm
7/17/51 (84); every bare ≤ 15 and every -h ≤ 40 lines and ≤ 80 wide; `bogus` 2 lines everywhere.
The `--help` overruns are the tools' own manuals (`cli_help_epilogue`): phases 3 and 4. Help takes
70-100 ms.

`ppm install pcm`, before (from the code): `brew update`'s output (daily), `Installing 3
package(s):` and the list, `Install <pkg>` per package with each hook's output, `Brew formulas to
install: ...` with brew's, `mise install <tools>` with mise's, `=== Package Messages ===` ...
`========================`. After (layered-deps.bats, a hook failing in the second run):

```
Installing core/app and 2 dependencies
  user/base     installed  0.1.0
  core/base     installed  0.1.0
  core/app      installed  0.1.0
Installed 3 packages in 2s

Installing core/app and 2 dependencies
  core/base     failed     its install hooks exited 3
                brew: SHA256 mismatch
                log: ~/.local/state/anfs/runs/ppm-<id>.log
  ...
Installed 2 of 3 packages
note core/base: ...
next: ppm install -v core/base
```

Tests: every ppm file (17: backup 18, brew 3, callbacks 8, categories 9, confirm 3, events 7,
exit-trap 3, extensions 3, layered-deps 17, list 12, login-shell 12, manifest 17, messages 2, move
7, plan 4, records 26), anfs stacks 38, system 8, onboard 15, registry 75, bash 10 (the bootstrap
libraries parse under bash 3.2), anfs-dev dev work 24, hooks 20, space 6: all pass.

Expectations changed, and why:

- list.bats 2 and 6: `list` is what is installed now; they read every package, so `--all`;
  7: `--sort` alone is not a filter, `--all` added; the test's own declaration gains `--all`.
  New: the default and its empty line; show's status word and `--files`.
- layered-deps.bats 2-7, 9, 10: `Install <pkg>` lines are gone; each package's line is `  <pkg>
  installed ...` (the dry-run plan's `Install` lines, test 8 and plan.bats, are unchanged). New:
  the output's shape, `updated a → b`, a failing hook's lines, `-v`.
- manifest.bats 16: the invalid package's line is `failed  invalid package.yml`, and its errors
  are a `note stack/bad: ERROR: ...`, not the `[stack/bad] ERROR:` stderr line.

## Phase 3 — pcm and pmm

- core `4f6edbd` pcm 0.6.0, pmm 0.3.0.
- pcm: the manual is in `pcm help <topic>` (new `lib/pcm/topics.sh`: services, manifest,
  dependencies, ingress, one-offs, configuration, validation); `--help` ends in one line pointing
  there. `CLI_DESCRIPTION`, `CLI_COMMON="list up down logs show"`, examples. `list`'s FROM is
  `--json` only. `up`/`down`: podman compose (and the podman machine's init/start/stop/set) run
  through `anfs_run`; a line per service and dependency (`started`, `running`, `stopped`,
  `failed`), a summary, `next: pcm logs <svc> -f` or `next: pcm up -v <failed>`; the no-service
  case is `service 'x' not found` + `next: pcm list`. Hints in parentheses → `next:` lines
  (sources, logs, provision, run, box, validate).
- pmm: `lib/pmm/topics.sh` (machines, projects, definition, networks, images, provisioners,
  builds); `CLI_DESCRIPTION`, `CLI_COMMON="list up down shell run image"`. `image list`: IMAGE
  STATUS ARCH BUILT HELD by default, `key disk backend user sshkey tested` `--json` only (the
  row's fields reordered to match). `image build`: `Building <id> (<arch>): <key>`, a line per
  step with its time; a failed step prints its exit and the last 10 lines; the installer's
  progress tail only with `-v` (on a terminal a one-line `installing, Nm` otherwise).
- core AGENTS.md: pcm list FROM, pmm image list keys, the `help <topic>` references, topics.sh.

Tests (temp HOME, `ANFS_TESTS_PMM_PCM=1`): pcm box 13, ingress 15, logs 8, machine 10,
privileges 8, provision 13, remove 3, run 24 (3 new: up's lines, the run log and `-v`, a failure,
down's line), sources 18, validate 10; pmm holds 8, image-build 11, image-sources 14, machine 16,
media 7, network 11, project 13, provision 14, qemu 8, sources 7, tart 4, template 5; registry 75.
All pass. On main too, not caused here: pcm `edges.bats` 8-13 (cloudflare-tunnel), `manifest.bats`
20, `toolkit.bats` 3 (BACKLOG); pmm `image-validate.bats` 2 (BACKLOG, added).

Expectations changed: box, logs, remove, run (the up/down lines, `next:`), sources (FROM is
`--json`'s); pmm holds (the `--json` key order), image-build (the step lines), image-sources,
machine, project, provision (`next:` lines).

## Colour and quiet (records/88snwjneq8-cli.md, "Colour and quiet")

- core `032ed15` anfs 0.8.0, ppm 0.4.1; stack `2b248e1` cim 0.3.3 (its help test).
- log.sh `anfs_color_on [fd]`: off with `NO_COLOR` (any value) or `CLICOLOR=0`; on, through a
  pipe too, with `CLICOLOR_FORCE` or `FORCE_COLOR` non-empty and not `0`; else a terminal.
  `--color=auto|always|never` (or `--color WHEN` before the command) sets those variables,
  exported, so it beats the environment and reaches a child. Only SGR 30-37, bold, dim.
  `ANFS_COLOR` is gone, no alias. Help documents `--color <WHEN>`; the globals line is `-d -v -q
  -y -i --json --color --trace`.
- `-q, --quiet` before or after the command (a command's own `-q` wins): `ANFS_QUIET`, exported.
  `anfs_info`, `anfs_item` (a failed item still prints), `anfs_summary`, `anfs_next` and (phase 4)
  `anfs_note` say nothing; errors, warnings and data print; it answers no question. ppm's
  "Installing" line and its package notes follow it.
- `ANFS_COLOR` was only in core's lib, tests and AGENTS.md and stack's cim.bats: not in core's
  ui container (`app/view.rb`, `bin/dev`), `anfs-shell.sh`, chorus's tests or anfs-dev's dev
  tests on main. Nothing to rename there.

Tests added: log.bats (the colour variables, each way; `-q` silences info/item/summary/next and
keeps a failed item, warnings, errors), registry.bats (`-q` before and after the command, `-q`
answers no question, `--color=always|never` against the environment, `--color` in help),
table.bats (sources log.sh so the colour rules are the library's). Results: log 27, table 23,
registry 77, ppm layered-deps 17, messages 2, list 12 pass; settings.bats 1, 2, 4 fail as on main.

## Phase 4 — the other tools

- core `d8779cf` anfs 0.9.0, psm 0.4.0, wsm 0.16.0, pcm 0.6.1; stack `e9d421a` vsm 0.5.0, chorus
  0.3.0, ovm (obsidian) 0.9.0, ventoy 0.4.0, tsm (tailscale) 0.2.0, cim 0.4.0.
- Every tool: `CLI_DESCRIPTION`, `CLI_COMMON`; the manual (`cli_help_epilogue`) into topics, a
  one-line pointer left (wsm: spaces, install, repositories, move, query; psm: addresses,
  records, live, harnesses; chorus: projects, documents; ovm: vaults, plugins, tasks; ventoy:
  disk, pikvm, store; tsm: join, environment; cim: sites); hints in parentheses → `next:`
  (anfs_die_next / anfs_fail_next) where the hint is one command.
- anfs: `anfs install <stack>` runs each tool with `-q` and prints a line per resource
  (`installed`, `present`, `partial`, `failed`, `started`, `cloned`) and a summary (`Installed X: N
  resources`, or `Installed k of n` + `next: anfs install -v X`); the `== <tool> ...` banners are
  gone. `anfs src install` the same, a line per tool.
- **`anfs_warn` says `<tool>: warning: <msg>`** (the person's answer): `warning:` yellow, the tool
  name plain. New `anfs_note` for what a tool is doing (no `warning:`, `-q` leaves it out): pcm's
  "starting the podman machine", "starting X (required by Y)", provision's lines, implode's and
  remove's "removing", run's "kept".
- wsm `repo list`: URL `--json`/`--columns` only. psm `list` empty: `no skills installed` + `next:
  psm ls --all`. iso: `ANFS_TABLE_FLEX=FILE`. chorus `brief`: wrapped at the terminal's width (80
  at most) with a hanging indent on a terminal, as it was through a pipe (hooks); `list`'s
  summary no longer ends in a colon (BACKLOG item removed). tsm: paths as `~` in messages and
  show/info. cim: the no-site errors shortened, `next:` lines.
- The bare help's footer keeps to 80: `topics: <tool> help topics` goes on its own line when the
  line would not fit (chorus, ventoy).
- **`CLI_HELP_STYLE=classic` is removed** (the person's answer), and `cli_help`'s classic body,
  `cli_help_commands` and its helpers. registry.bats 19-21 (classic) are gone, their checks that
  still mean something folded into "sections: the only help"; 22 and the classic half of 58 and of
  the `cli_section` test are dropped.

Sizes, 80 columns, temp HOME (lines / widest; limits: bare 15, `-h` 40, `--help` 80; a command's
`-h` 25, `--help` 60). Before = main before this phase (after phase 1 for these tools):

| tool | bare | `-h` | `--help` before | `--help` after |
| --- | --- | --- | --- | --- |
| anfs | 9/79 → 11/76 | 32/79 → 32/79 | 53/89 | 54/80 |
| iso | 7/73 → 10/79 | 18/76 → 18/76 | 33/79 | 33/79 |
| psm | 9/77 → 10/78 | 21/79 → 22/79 | 57/80 | 44/79 |
| wsm | 8/77 → 12/77 | 25/80 → 26/80 | 93/102 | 54/79 |
| vsm | 8/78 → 10/74 | 17/78 → 17/78 | 40/87 | 41/80 |
| chorus | 7/81 → 14/79 | 18/80 → 19/80 | 51/96 | 42/80 |
| ovm | 8/77 → 13/80 | 31/80 → 32/80 | 76/99 | 53/80 |
| ventoy | 7/81 → 11/72 | 15/78 → 16/78 | 56/102 | 38/79 |
| tsm | 7/74 → 10/80 | 17/80 → 18/80 | 55/84 | 42/79 |
| cim | 8/81 → 11/76 | 23/76 → 24/76 | 59/97 | 47/80 |
| pcm (phase 3) | 9/78 → 11/79 | 31/80 → 31/80 | 168/113 | 59/79 |
| pmm (phase 3) | 9/80 → 12/76 | 32/80 → 33/80 | 216/117 | 62/80 |
| ppm (phase 2) | | | | 43/80 |

`bogus` is 2 lines in every tool. pcm/pmm's after includes the colour batch's two global rows.
Topics (no limit) all fit 80: wsm spaces 33, install 29, move 31; ovm tasks 37; ventoy disk 29;
tsm join 20; cim sites 15; pcm services 25, dependencies 28; pmm images 59, definition 46.

Command help: every `<cmd> --help` of these 13 tools is ≤ 60 lines but `cim device define`
(61/80). 81-82 wide still: the list flags row `[PATTERN]…  Only rows whose <name> matches one of
these globs (node*)` in every list's `--help` (the library's row, one column too long with a long
first key), `ppm install --help`'s `<PACKAGE-SPEC>…` row, `cim site new --help`'s example (cut to
fit: 84 → 80). Open (BACKLOG).

Tests (named files, temp HOME, stack with `ANFS_TEST_LIB` = the worktree's lib): core anfs
registry 74, log 28, table 23, config 17, isolation 9, events 32, interaction 10, report,
onboard, push 10, stacks 38, system 8, cd, rpc, work, callbacks 19, bash, iso 35; every ppm file
(17); psm skills 26; every wsm file (coordinator, events, ids 8, install, lease, links,
listen-idle, listen, manage 36, move, skills); pcm run, sources, box, logs, provision, remove,
machine, validate, privileges, ingress; pmm machine, project, sources, network, holds. stack:
every vsm, chorus, obsidian file, ventoy, tsm 31, ruby, claude, herdr, op, opencode, ssh; cim.bats
`--filter 'help|usage|unknown|option|-h|site|names'` (52). anfs-dev dev hooks 20, work 24, space 6
against the new core. All pass but, on main too (checked):

- core `settings.bats` 1, 2, 4 (internal switches; 3 was `PCM_ITEMS`, phase 3's, fixed here);
  `iso.bats` 29 (SIZE `18B`). BACKLOG.
- stack `ventoy.bats` 3, 4 (`ventoy ls --json` rows). BACKLOG.
- stack cim.bats: 32 of the 52 filtered fail on macOS (`cim: ip is required (iproute2)`, `stat
  -c`): the suite is Linux-only (BACKLOG). The same set fails on main; test 1 (help) failed on
  main and passes now.

Expectations changed, and why:

- `warning:` (anfs_warn): core log.bats 2, 17, 18 and the colour test (`demo: warning: ...`,
  `warning:` yellow, not the name); config.bats 9; push.bats 1; callbacks.bats 8; wsm ids.bats 7
  (twice). stack and anfs-dev: none matched a warning's words.
- `-q` children: stacks.bats (every `<tool> install/up/repo install` line is `<tool> -q ...`; the
  stubs skip `-q`; the migration test's direct calls are unchanged); system.bats 1, 4, 7, 8.
  New: the per-resource lines and the summary in "install: the tools in kind order".
- `next:` lines: wsm ids.bats 2, vsm secret.bats 4, cim.bats 7 and 22 (and 518, 628 before).
- Topics: chorus.bats 12, obsidian docs.bats 23 and vaults.bats 14, ventoy.bats 1, cim.bats 2
  read the text where it now is (`<tool> help <topic>`).
- wsm manage.bats 10: the URL is `--json`/`--columns`'s.
- cim.bats 1: stale since phase 1 (group `-h`'s pointer, examples and list flags are `--help`'s).
- registry.bats: the classic tests (above); log.bats: new `anfs_note` test.

## Phase 5 — docs

- core AGENTS.md: `anfs_warn`'s `warning:`, `anfs_note`, no other help style (with phase 4);
  `-q`, `--color` and the colour variables (with the colour batch); pcm/pmm topics (phase 3).
- stack AGENTS.md: core's ppm is the model, not ventoy.
- The rules for `anfs tool check` (cli/07), from review.md's **[check]** marks, with how each is
  checked here and what cli/07 can reuse:
  - **H1** bare ≠ `-h` ≠ `--help`; bare ≤ 15, `-h` ≤ 40, `--help` ≤ 80 lines. registry.bats
    "levels" tests; the size script used for this log (temp HOME, `COLUMNS=80`, per level).
  - **H2** every help line ≤ 80 columns at 80. Walk `__complete` for every command and group,
    `--help` each, count visible characters (the 82-wide list-flags row above would fail it).
  - **H3** help reads no network, changes nothing, < 200 ms: `cli_wants_help` before any pull
    (pcm, pmm); time it with no network.
  - **H8** unknown command ≤ 3 lines, never the help, `next: <tool> -h`. registry.bats 18.
  - **A1** an action ≤ 1 + one per thing + 3 lines (+ one per warning), against the generator's
    fixture: ppm install (layered-deps), pcm up (run.bats), anfs install (stacks.bats) model it.
  - **L1** a typical row's default columns fit 80; long values `--json`/`--columns` only (pcm
    FROM, pmm image keys, wsm URL, ppm list's).
  - **E1** an error is one stderr line through anfs_die/anfs_fail, no `Error:`: grep for `echo
    "Error` and `echo ".*" >&2` in a tool.
  - **C1** colour only on a terminal (now: the standard variables and `--color`): no escape codes
    piped; registry/log/table tests.

## Questions and decisions taken

- **`CLI_HELP_STYLE=classic`**: kept while phases 3 and 4 checked each tool; the person: remove
  it once they are in. Removed in phase 4.
- **`anfs_warn` says `warning:`** (the person's answer): done in phase 4. Progress lines that went
  through anfs_warn are `anfs_note` now (no `warning:`, quiet with `-q`).
- **ppm install prints no `next:` on success**: ppm cannot know a package's use command. The
  person: no `next:` key in package.yml.
- **ppm list, piped, is the default too** (what is installed): L5 is about a person's lists and
  pipes are a person's; `--json` stays every package for the tools that read it (review's rule).
  A completion cache written by a default run now holds only installed rows (values for
  `--status=`); install's completion is file names and is not affected.
- **A hook that fails still writes the tracker**, as before; only the line now says `failed` (the
  person: not here; BACKLOG). A `-v` run shows a child's output live, before its package's line.
- `--color` was not added (D6), then was: records/88snwjneq8-cli.md "Colour and quiet" replaced D6.
- `ppm file`'s usage errors stay exit 1 (now on stderr, with the tool's name).
- **Open**: the list-flags row is 81-82 wide in a list's `--help` (the library's `[PATTERN]…`
  row); `cim device define --help` is 61 lines; anfs's own stack-install lines name each
  resource's kind in the singular (`package`, `container`) as the fact. BACKLOG has the first two.
