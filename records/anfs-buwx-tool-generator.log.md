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

## Open questions (answered 2026-12-14 by the person; built in 4b below)

- ~~A stack tool's internal switches~~: under an "Internal" heading in its own `<tool>.env`; the
  check recognises it, in place of core's hard-coded list.
- ~~Not cli.sh tools~~: `meta.scripts: [name]` in package.yml marks a bin script as not a tool;
  everything else in bin/ is one.
- ~~Quoted description~~: MUST parse as one string under 80; quoting is a SHOULD.

## 4b. Claims, and the answers (2026-12-14; core 0607601, anfs 0.11.0)

Rebased onto the other agent's rename (core c61d71d: ppm 0.6.0, psm 0.5.0, anfs 0.10.2, `--by`
and `--if-missing`) before merging; ppm and psm pass every claims rule on it, so nothing about
them is left to note.

**`anfs tool check`**, three rules (columns as before; no `rule` id: 06 has none for them):

- `stack-blind`: no code but `lib/anfs/stacks.sh` compares against a caller's claim prefix:
  `stack:` or `space:` (not `[:space:]`) on a line that compares (`==`, `!=`, `=~`, a case
  pattern `stack:*)`, `test(`, `startswith`, `select(`, `grep`). wsm's own `space:` is its label, so
  only `stack:` is looked for in wsm. Before the rename it caught ppm `installer.sh:145` (`case
  ... stack:*`) and psm `:250` (`test("^stack:")`), both gone in c61d71d.
- `calls`: each call to another tool's install or remove (`ppm`, `psm`, `anfs ppm|psm|package|
  skill`, also through `$X/ppm` or `tool ppm`) passes `--by`. A static awk
  (`lib/anfs/tool/calls.awk`). Quoted text with a space, which covers messages and multi-line
  help, is left out, as are heredoc bodies and comments. A quoted word (`"$ANFS_BIN_DIR/ppm"`)
  stays, and continued lines are joined. Over every package it finds exactly the 4 real calls,
  and no messages (`... (ppm install core/x)`) or help text. stacks.sh calls through `"$bin"`,
  which the awk does not see; it passes `--by "stack:$q"` anyway (its `install -y
  "${theirs[@]}"`, the person's own, stays `manual` by design). No runtime `ANFS_CALLER`, as
  the person decided.
- `claims`: a tool that sources `record.sh` (by name, or a `for` loop's `record` word, comments
  out) shows a `--by` flag row in `install --help` and `remove --help`; `skip` when it records
  nothing.

A tool's code for these is its own (bin + `lib/<tool>/`). For anfs that is `lib/anfs/`, so iso
does not repeat anfs's rows. `lib/<tool>/` is now every file, not just `*.sh`, as settings.bats
reads it. That cleared the survey's pcm `PCM_TUNNEL_NAME` "not read", a false positive (it is
read in `edges/cloudflare-tunnel`).

**The answers.** Description: `tag == !!str`, one line, under 80 is the fail; unquoted is a
`warn` "(SHOULD)". `meta.scripts`: a named bin gets one `<name> tool skip` row and nothing else.
Internal: `# --- Internal ---` (any comment line starting `Internal` after `#`, `-` and spaces), then
`# NAME: why` lines; `anfs_tool_internal_settings` reads them, `anfs_tool_file_settings` stops
at the heading, and an Internal name the code no longer reads fails like a stale setting. The
`# NAME:` form (not `#NAME=`) keeps `config list` and `anfs_load_conf` blind to them, with no
change to config.sh. `anfs_tool_not_settings` is gone: its lists moved, name for name (checked by
diff), into anfs.env, ppm.env, pcm.env and pmm.env. The eight names settings.bats failed on
(`ANFS_LOG_ID ANFS_RECORD_HELD PPM_BY_WRITTEN PPM_CLAIM PPM_MISSING_BY PPM_REMOVE_RC PPM_RUN_LOCK
PMM_FILE`) went there too, so settings.bats passes 8/8. ppm 0.6.1, pcm 0.6.2 and pmm 0.3.1 were
bumped for their `.env`. The template's `.env` ends with an empty Internal heading.

**The generator.** `anfs tool new <name> --records` keeps the template's `#{{if records}}`
blocks and drops their `#{{else}}` (marker lines only, removed before the placeholders are
filled; without `--records` the reverse). The tool gains:

- `install <item>... [--by CLAIM] [--description TEXT]` and `remove|rm <item>... [--by CLAIM]
  [-y]` on `files.sh` and `record.sh`;
- a record per item in `~/.local/state/<tool>/installed/<item>.yml`, with `by:` held under the
  run lock (75 when it is taken);
- `--by` stored as given (default `manual`; one word of record.sh's characters, else 64);
- remove drops that claim only, and deletes the item once `anfs_record_unclaim` says nobody is
  left (`kept   still asked for by ...` otherwise);
- `list` with a `by` key in `--json`, and `show` with "Asked for by";
- the README's two lines and a paragraph on claims, and 4 more template tests (12 in all).

`CLI_COMMON` becomes `list install remove show`.

**The skill.** "Claims: who asked" has the plan's MUST, MUST NOT, MUST (pass `--by` through
another tool, fail-safe as the reason the check is the guard) and SHOULD (`--if-missing`). The
Internal heading is under "Where things go", and `meta.scripts` and `--records` are in Generate
and Check.

**Survey after** (core 0607601, stack and anfs-dev main; the same packages plus anfs-dev's dev):
444 rows, 365 ok, 27 fail, 18 warn (the unquoted descriptions, now SHOULD), 34 skip. New fails:
`calls` on anfs (`onboard.sh:230, 304, 315`: `tool ppm install` for the person's picks and the
user source's anfs) and vsm (`vsm:565`, `ppm install $VSM_SRC_ALIAS/vsm` under `-y`). Each is the
person's own install, so `manual` is arguably right: either pass `--by manual` (or a label such
as `onboard`) or accept them as exempt. Left as they are: BACKLOG. Gone: settings on anfs, ppm,
pmm and pcm, and every description fail. Still failing: settings on anfs-agents, chorus, cim, tsm,
ventoy, remotefs, rpi-imager and anfs-work (now a matter of an Internal heading or a line each),
errors, help-width, command-help, and the plain scripts (firstmate, rpi-imager, bip39), which want
porting or `meta.scripts`.

Decisions (the conservative option): rows without a `rule` id; the `calls` check is static and
name-based (a tool's own calls exempt via `self`); `claims` reads `--help` rather than the
`cli_cmd` source; `PMM_FILE` is Internal (a per-run value, `-f`'s), not a setting; core's
callers of `anfs_tool_read_settings` pass `<env>` (a new second argument; settings.bats and
tool.sh are its only callers); not fixed here: onboard's and vsm's calls (which label is a
decision) and the stack tools' settings (theirs to sort into Internal or settings).

Tests (temp HOME, every XDG variable inside, `timeout 300 bats <file> </dev/null`):

- core tool 10/10, settings 8/8, config 18/18, conf 17/17, registry 75/75, ppm login-shell 12/12
  and brew 3/3, pcm edges, manifest, validate and provision, every pmm file: all pass.
- pcm-local-env 14/15: test 2 fails, as on main (BACKLOG).
- The generated `--records` tool's own bats 12/12, and the plain one's 8/8.
