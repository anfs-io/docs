---
status: done
summary: anfs tool new (a template package that installs and passes its tests), anfs tool check (the mechanical MUSTs in a temp HOME), the anfs-tool skill, asked for by anfs-dev; the check run over today's 26 tools, two library fixes, the rest in BACKLOG
started_at: "2026-12-14"
completed_at: "2026-12-14"
---

# 07 — The tool generator, the checker and the skill: log

## What landed

- core `b29e1ef` anfs 0.10.0: `anfs tool new`, `anfs tool check`, the template, the skill, docs.
- core `727967e` anfs 0.10.1: two library fixes the check found (step 5).
- stack `117bc82`: AGENTS.md "Tools shipped by packages" names the generator, the check and the skill.
- anfs-dev `d30b4a3`: `spaces/space.yml` `skills:` asks for `core/anfs-tool`.

### 1. `anfs tool new <name> [--source S] [--description TEXT]`

`lib/anfs/tool.sh` (sourced only for `anfs tool ...`) copies `lib/anfs/tool/template/` into
`<source>/packages/<name>/`, placeholders `{{tool}}` (paths too), `{{TOOL}}`, `{{description}}`,
`{{author}}` replaced in bash (no sed: a description is data). Written into a temp directory beside
and moved into place; a leftover `{{` is refused. The source: an alias, or a directory (a listed
source's directory counts as that alias); default the person's own (`gitsrc_own_repo`). Refuses a
package that is there (73), a name not `[a-z][a-z0-9-]*` (2-24) or `anfs-*` (64), a description of
80 or more, or with `"`, `\`, `$`, a backquote (64). Warns when another source has a package of the
name. Output: one `anfs_item` line and `next: ppm install <alias>/<name>` (a directory no list
names: `next: anfs tool check <dir>`); `--json` `package`, `path`.

The tree (`anfs tool new demo --description "demo: notes kept as files, listed and shown"`):

```
demo/package.yml                         version 0.1.0, author ($USER), description quoted
demo/README.md
demo/home/.local/bin/demo                bash, paths, log, cli, table, config; anfs_tool_paths;
                                         CLI_DESCRIPTION, CLI_COMMON; list (ITEM STATUS DESCRIPTION
                                         :path, examples), show (--json: anfs_result), the config
                                         group, complete_item
demo/home/.config/demo/demo.env          #DEMO_STALE_DAYS=30, documented
demo/home/.config/sh/20-tools/demo.sh    anfs_complete demo
demo/tests/demo.bats                     8 tests: the help levels, unknown command, list piped and
                                         on a terminal at 80, --json, empty list, show, config set
```

The example items are the files in `~/.local/share/<name>/items/` (DATA), first line the
description, `stale` past `<TOOL>_STALE_DAYS` (one `find -mtime`, so the colour map's yellow
shows). Small enough to read whole; ppm stays the reference for what a person sees.

### 2. `anfs tool check <package>...`

`CHECK STATUS DETAIL` (`:package :rule` in `--json`), exit 1 on a `fail`. Statuses `ok`, `fail`,
`warn`, `skip` (`warn` added to table.sh's yellow). CHECK is `<subject> <check>` (as `anfs report
check`'s `origin core`): the package's name for package rules, the tool's for the rest, so several
packages read apart. Package rules: `package.yml` parses with a version (closes "nothing parses a
package.yml before ppm"), description quoted and under 80, `tests/*.bats`. Per executable in
`home/.local/bin`: `libraries` (bash, paths, log, cli sourced, by name or a `for _lib in ...` loop;
`cli_cmd` and `cli_dispatch` anywhere in the package's libraries, so iso's `lib/anfs/iso.sh`
counts), `settings`, `completion`, `errors` (E1); then, only for a cli.sh tool (a plain script is
never run): `help-levels` (H1 sizes, all three differ), `help-time` (H3, best of three, `warn` over
200 ms), `command-help` (every `<cmd> -h` ≤ 25, `--help` ≤ 60, a group ≤ 25; commands walked with
`__complete`, a group known by `<COMMAND>` in its `-h`), `help-width` (H2, every help output),
`unknown-command` (H8), `json` (every `list` / `<group> list`), `list-width` (L1:
`ANFS_TABLE=aligned ANFS_TABLE_WIDTH=80`; `skip` with no rows), `color` (C1: every piped output).

Runs in a temp HOME per package, every XDG dir and `XDG_RUNTIME_DIR` inside it, the package's
`home/` linked file by file, anfs's lib linked whole (unless the package is core/anfs: its own),
empty source lists (core/anfs's shipped `system.list` would name real sources), `env -i`, the
caller's `~/.local/bin` off PATH, 20 s per run. Over 26 tools it takes 76 s.

The settings rule moved from `settings.bats` into `anfs_tool_read_settings` /
`anfs_tool_not_settings` (core's per-tool exceptions, with their reasons, unchanged); settings.bats
now calls them. The generic exceptions gained `*_HOME` (AGENTS.md: a path that locates a tree is
not a setting), `_LIB`, `_BIN`, `_DEBUG`, `_IN_FNOX`, `_BASH_REEXEC` (AGENTS.md's list).

`anfs tool check` on the generated tool (all ok):

```
CHECK                 STATUS  DETAIL
demo package.yml      ok      parses, version 0.1.0
demo description      ok      quoted, 43 characters
demo tests            ok      1 bats file in tests/
demo libraries        ok      bash paths log cli; cli_cmd, cli_dispatch
demo settings         ok      1 in demo.env
demo completion       ok      anfs_complete demo
demo errors           ok      no Error: lines
demo help-levels      ok      lines: bare 9, -h 12, --help 27
demo help-time        ok      42 ms
demo command-help     ok      6 commands: -h ≤ 25, --help ≤ 60 lines
demo help-width       ok      17 help outputs, every line ≤ 80
demo unknown-command  ok      2 lines, exit 64, next: demo -h
demo json             ok      valid: list, config list
demo list-width       ok      1 with rows fit 80; 1 empty here
demo color            ok      none in 19 piped outputs
```

### 3. The test that keeps the template honest

`packages/anfs/tests/tool.bats` (7 tests): the real anfs and ppm of the clone in a temp HOME (all
XDG inside), a local source `user`; `anfs tool new demo`, `ppm install user/demo`, the installed
`demo list`, the generated `tests/demo.bats` run with `ANFS_TEST_LIB` = the clone's lib (8/8),
`anfs tool check user/demo` with every rule `ok`. Plus: the tree and its placeholders, the default
source and `--json`, every refusal, each rule failing what breaks it (unquoted description, an
undocumented setting, no completion, an `Error:` line, an unknown command of 6 lines), a plain
script reported and not run.

### 4. The skill

`core/skills/anfs-tool/SKILL.md`: generate, check, then MUST/SHOULD/MAY/MUST NOT in four groups
(the command line, lists and output, where things go, tests) each pointing at its AGENTS.md
section; ppm named the reference. The anfs-dev space asks for it (`core/anfs-tool`).

### 5. Today's tools

`anfs tool check` over every package with a bin in core and stack (7 + 14 packages, 26 tools), on
the sources' main after this merge (core 727967e, stack 117bc82): 339 rows, 287 ok, 43 fail, 9 skip, no
warn (every bare help 34-85 ms). Exit 1.

| tool (package) | fails |
| --- | --- |
| anfs, iso (core/anfs) | anfs: settings (`ANFS_LOG_ID`, `ANFS_RECORD_HELD`), errors (sources.sh's 5 `echo "Error:`); iso ok |
| anfs-agents, anfs-bus, anfs-inbox (core/anfsd) | description; anfs-agents settings (`ANFS_AGENTS_GRACE`, no .env) |
| pcm | description, settings (pcm.env's `PCM_TUNNEL_NAME` not read) |
| pmm | description, settings (`PMM_FILE`), command-help (`run -h` 27/25) |
| ppm | description, settings (`PPM_BY_WRITTEN PPM_CLAIM PPM_MISSING_BY PPM_REMOVE_RC PPM_RUN_LOCK`) |
| psm | ok |
| wsm | description |
| chorus | settings (`CHORUS_AGENT`, `CHORUS_NOW`; no chorus.env) |
| cim | description, settings (17 internal `CIM_*`), command-help (`device define --help` 62/60) |
| firstmate, rpi-imager | not cli.sh tools: description, tests, libraries, completion (rpi-imager settings too) |
| git-account (git) | description |
| ovm (obsidian) | description |
| opm (op) | help-width (`--help` 89) |
| pikvm | description, help-width (`--help` 94) |
| remotefs | description, settings (`REMOTEFS_CONFIG`), help-width (`--help` 106) |
| gem-local, bip39 (ruby) | description; gem-local help-width (`--help` 95); bip39 not a cli.sh tool |
| ssh-key (ssh) | description |
| tsm (tailscale) | description, settings (`TSM_CACHE`, `TSM_CONFIG`) |
| ventoy | description, settings (`VENTOY_REL`) |
| vsm | description |

Skips: lists with no rows in an empty HOME (psm, gem-local, ssh-key, anfs-agents, ...), git-account
`list` exits 69 there, anfs-bus has no list. Before the 0.10.1 fix help-width also failed anfs
(`interaction note -h` 82, `interaction list -h` 82, `events validate -h` 81), pcm (`machine
supported -h` 82), git-account (`-h` 82), and list-width remotefs (`config list` 99).

Fixed here (anfs 0.10.1, its own commit): **a command's `-h` ended in `Global flags: ... (anfs
interaction note --help)`, 81-82 wide** (anfs interaction note/list, events validate, pcm machine
supported, git-account): cli.sh puts the pointer on its own line when the line would pass the width
(registry.bats test). **`<tool> config list` cut the short TOOL column, not VALUE** (remotefs's 99
wide): config.sh sets `ANFS_TABLE_FLEX=VALUE` (config.bats test). And core/anfs's own description is
quoted (in the 0.10.0 commit).

The rest is in BACKLOG ("anfs tool check over today's tools").

## Decisions the plan did not make (the conservative option)

- **CHECK's value** is `<subject> <check>` so several packages and a package's several tools read
  apart, with `package` and `rule` in `--json`; the plan's columns are kept.
- **Which executables are tools**: all of `home/.local/bin`; one that does not source cli.sh is a
  `libraries` fail and is never run (a plain script's bare invocation may do anything).
- **What is not measurable in a temp HOME is `skip`, not ok or fail**: a list with no rows (L1), a
  list that exits non-zero there (json); a command whose `-h` exits 69 (anfs's tool aliases) is
  counted and skipped. H3's "no network" is not tested (no portable way to cut it); the time is, as
  a `warn`.
- **E1** fails only on `echo/printf "Error...`; raw `echo ... >&2` stays legal (every tool's
  bootstrap message before log.sh is loaded uses it). A1 is not checked: an action's output has no
  generic fixture.
- **`warn`** is yellow in table.sh's map (vsm status already says `warn`).
- **The template's example**: files in DATA with a `STALE_DAYS` setting, so list, show, the config
  group, a status that colours and completion all have something real; an `add` command was not
  added (the plan names list, show, config).
- **author** is `$USER`; `anfs-<name>` package commands are refused by `new` (their
  `CLI_TOOL="anfs <name>"` and seam differ), checked fine by `check`.
- **The template lives in `lib/anfs/tool/template/`**, inside the one-link `lib/anfs`, so a pull
  updates it with no reinstall; registry.bats's list-header rule knows its `ITEM STATUS
  DESCRIPTION`.

## Tests

Temp HOME with every XDG variable inside, named files and `timeout 300 bats <file> </dev/null`:

- core: tool 7/7, registry 75/75, config 18/18, table 23/23, bash 10/10, ppm upgrade 20/20 (after
  the rebase onto ppm 0.5.2); settings 5/8 (1, 2, 4 fail as on main: BACKLOG).
- The generated tool's own `tests/demo.bats`: 8/8 (inside tool.bats, and by hand).
- core's whole suite (`tests/all --rerun --no-timing`, HOME and XDG in a temp dir): 1093 passed, 8
  failed, 73 files. All on main too, same environment: iso 28 (SIZE, BACKLOG), settings 1, 2, 4
  (BACKLOG), pcm-local-env 2 (BACKLOG), and three that fail on main under a temp XDG_RUNTIME_DIR /
  HOME (runner 7: bare `!` lines in log, pins, wsm skills; pmm-runtime 6; ppm exit-trap 1, a 60 s
  timeout): BACKLOG.
- stack with `ANFS_TEST_LIB` = the change's lib: claude settings 10, obsidian vaults 16, op opm 29,
  ventoy 34, pikvm 31, remotefs 19, vsm cli 7, tailscale tsm 31, cim `--filter
  'help|usage|unknown|option|-h'` 9: all pass. anfs-dev dev space 6, hooks 20 against it: pass.

## Open questions

- A stack tool's internal switches and test hooks (chorus's `CHORUS_NOW`, cim's 17) have no home:
  `anfs_tool_not_settings` is core's list. A `# not settings: ...` line in `<tool>.env`, or the
  names documented, or a lib/<tool>.d hook? Left as fails (BACKLOG).
- firstmate, rpi-imager and bip39 are not cli.sh tools: port them, or let a package mark a bin as
  not a tool (`package.yml`?) so check leaves it out.
- The quoted-description rule fails 16 packages whose description parses fine: keep it a MUST (a
  `: ` breaks YAML, psm's did), or check only that it parses as one string?
