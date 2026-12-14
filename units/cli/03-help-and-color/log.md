---
status: partial
summary: Phases 0, 1 and 2 landed (trustworthy ppm tests; the shared library; ppm as the reference) plus core AGENTS.md for what landed; phases 3, 4 and the rest of 5 are not started
started_at: "2026-12-14"
---

# 03 — Help, colour and output: log

## Where it stopped

Phases 0, 1 and 2 are merged (core, stack). Phase 5 is partly done: core AGENTS.md describes what
landed (help levels, errors, -v, colour, lists that fit, an action's output, anfs_run). **Not
started**: phase 3 (pcm and pmm: manuals into `help <topic>`, podman compose and the build log
through `anfs_run`, fewer default list columns), phase 4 (anfs, psm, wsm, iso; stack's vsm, chorus,
ovm, ventoy, tsm, cim), the rest of phase 5 (the rules marked for `anfs tool check` listed for
cli/07; stack AGENTS.md naming ppm the reference). The next session starts at phase 3 from core
main; nothing is half-merged and no worktree is left.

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

## Questions and decisions taken

- **`CLI_HELP_STYLE=classic` is kept** as a way back while phases 3 and 4 check each tool;
  registry.bats tests it. Remove it (and `cli_help`'s classic body) once every tool is checked?
- **`anfs_warn` does not say `warning:`** (the review's library list has it): it would change the
  words of every warning in every tool and many tests' expectations across three repos. Only the
  colour (yellow tool name, red for errors) is in. Decide in phase 4, or keep.
- **ppm install prints no `next:` on success**: ppm cannot know a package's use command (the
  review's `next: pcm list`). A package.yml key (`next:`) would give it; not invented here.
- **ppm list, piped, is the default too** (what is installed): L5 is about a person's lists and
  pipes are a person's; `--json` stays every package for the tools that read it (review's rule).
  A completion cache written by a default run now holds only installed rows (values for
  `--status=`); install's completion is file names and is not affected.
- **A hook that fails still writes the tracker**, as before; only the line now says `failed`. A
  `-v` run shows a child's output live, before its package's line (not under it).
- `--color` is not added (D6: no).
- `ppm file`'s usage errors stay exit 1 (now on stderr, with the tool's name).
