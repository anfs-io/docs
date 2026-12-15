---
type: item
id: anfs-p295
title: "Review — cli/06: what a person sees"
kind: plan
state: ready
unit: cli
aka: [cli/06]
created: 2026-12-14
objective: "What a person at a terminal sees from each anfs tool, measured, and a standard for help, action output, lists, errors and colour that the tool skill and generator can take"
v1_status: "review"
---

# Review — cli/06: what a person sees

Asked by the person on 2026-12-14: "some of the tools are extremely verbose in their output... the
-h for help and the tool's basic output were the same, identical... when it's so verbose it's
difficult to focus on what the command is doing... pcm gives out so much information I'd never
read it."

This is a review only: findings, a proposed standard (RFC 2119), a ranking, and the work split
between the shared library and the tools. Nothing in core or stack was changed.

Already decided (units/cli.md, "Decided (2026-12-14)"): ppm is the reference for what a person
sees; sectioned, coloured help (`CLI_HELP_STYLE=sections`) becomes every tool's default; cim's
`status`/NEXT shape stays cim's own.

## How it was measured

- Every command ran in an 80-column pty (`script(1)`, `stty cols 80`, `COLUMNS=80`), so lists
  printed their terminal form and colour was on where the tool colours. Line counts, the widest
  line, lines over 80, colour, wall time and exit status are in
  [anfs-p295-ux-review.transcripts/metrics.tsv](anfs-p295-ux-review.transcripts/metrics.tsv); the output, colour stripped and cut at 40
  lines a command, is in `anfs-p295-ux-review.transcripts/<tool>.txt`.
- The real HOME, read-only commands only: help, `list`/`ls`, `show`, `ps`, `path`, `config list`,
  `-n`, `chorus brief|check`. Not run: anything that installs, starts, stops, syncs, pulls or
  calls `op` (so not `vsm status`, `vsm item list`, `tsm status|info`).
- Actions (what `ppm install`, `pcm up`, `pmm up`, `anfs install` print) are read from the code:
  running them, even in a temp HOME, reaches the shared Homebrew (`brew update`) and podman.
- cim and tsm are not installed on this Mac; they ran from the stack checkout. `cim status` was
  rendered in a temp HOME with the `sg` fixture site from `tests/cim.bats`
  ([anfs-p295-ux-review.transcripts/cim-status-temp-home.txt](anfs-p295-ux-review.transcripts/cim-status-temp-home.txt)).
- **One side effect happened**: `pcm up -h` ran a `git pull` of the stale `cnfs` source before
  printing help (finding 6). It hung on the fetch and was killed; nothing was merged (cnfs is still
  `ahead 2`, no lock files).

## Measurements

Top-level help. *Rows* is what an 80-column terminal shows once long lines wrap; *manual* is the
prose after the flags (`cli_help_epilogue`).

| Tool | bare = `-h` = `--help` | lines | rows at 80 | widest | lines > 80 | manual | colour |
| --- | --- | --: | --: | --: | --: | --: | --- |
| pmm | identical | 212 | 326 | 193 | 113 | 169 | no |
| pcm | identical | 165 | 185 | 113 | 20 | 121 | no |
| wsm | identical | 83 | 121 | 104 | 38 | 49 | no |
| ovm | identical | 61 | 94 | 181 | 32 | 30 | no |
| ventoy | identical | 47 | 65 | 102 | 18 | 25 | no |
| anfs | identical | 48 | 64 | 115 | 16 | 3 | no |
| cim | identical | 50 | 59 | 97 | 9 | 19 | yes |
| chorus | identical | 37 | 55 | 119 | 18 | 15 | no |
| psm | identical | 45 | 53 | 102 | 8 | 19 | no |
| tsm | identical | 40 | 51 | 101 | 11 | 19 | no |
| ppm | identical | 33 | 41 | 106 | 8 | 3 | no |
| vsm | identical | 29 | 36 | 102 | 7 | 4 | no |
| iso | identical | 25 | 30 | 106 | 5 | 0 | no |

With `CLI_HELP_STYLE=sections` (the decided default), tried by setting the variable:
`ppm -h` drops to 34 lines, none over 80. `pcm -h` stays at 164 lines and `pmm -h` at 212
(98 over 80), and `-h` is still the same as `--help`: sections fix the width, not the length.

Command help, groups and lists:

| Command | lines | widest | time | note |
| --- | --: | --: | --: | --- |
| `ppm install -h` / `--help` / `help install` | 11 | 81 | 0.08 s | all three identical |
| `cim status -h` / `--help` | 21 / 29 | 80 | 0.11 s | the only tool where they differ |
| `pmm up -h` | 16 | 109 | 0.11 s | |
| `pmm image` (group) | 21 | 107 | 0.10 s | |
| `ppm list` | 80 | 58 | 0.86 s | 36 installed, 13 outdated, 30 not installed |
| `pcm list` | 18 | 59 | 0.70 s | `FROM` repeats the first column's source |
| `pmm image list` | 5 | **229** | 1.38 s | every row wraps to 3 lines |
| `wsm repo list` | 33 | 114 | 0.88 s | 31 of 33 rows wrap |
| `iso catalog list` | 19 | 102 | 0.22 s | every row wraps |
| `chorus project list` | 2 | 179 | 0.07 s | REPOS is a space-separated list of paths |
| `chorus brief` | 8 | 197 | 0.07 s | prose lines, unwrapped |
| `anfs list` | 3 | 31 | **2.04 s** | |
| `wsm skill list` | 6 | 56 | **2.11 s** | |
| `anfs show core/system` | 13 | 93 | 2.07 s | |
| `ppm show pcm` | 54 | 70 | 0.27 s | 30 of 54 lines are a `tree` of `home/` |
| `psm list`, `pcm ps`, `ovm list`, `pmm network list` | 0 | – | | empty: nothing at all is printed |

Errors:

| Command | lines | what it says |
| --- | --: | --- |
| `pmm bogus` | 213 | `unknown command 'bogus'`, then the whole help, on stderr |
| `pcm bogus` | 166 | the same |
| `cim bogus`, `anfs bogus`, `ppm bogus` | 51, 49, 34 | the same |
| `ppm install` | 1 | `ppm: usage: ppm install [-c] [-f] [-n] [-r] [-s] [-y] <package-spec>...` |
| `ppm list --bogus=x` | 2 | 140 columns: the keys listed inline |
| `ppm show nosuch` | 1 | `ppm: package 'nosuch' not found` (no next command) |
| `ppm install -n nosuch`, `ppm deps nosuch` | 1 | `Error: package 'nosuch' not found` (stdout, no tool name) |
| `pmm show nosuch` | 1 | `pmm: machine 'nosuch' not found (see: pmm list)` |
| `wsm path nosuch` | 1 | `wsm: no installed space matching 'nosuch' (wsm ls)` |
| `iso path nosuch` | 1 | `iso: no ISO 'nosuch' in the catalog (list them with: iso catalog ls)` |
| `tsm show` | 2 | absolute `/Users/...` paths, 127 columns |
| `cim status` (no site) | 1 | 135 columns |

Help is fast everywhere (60–130 ms). Lists are mostly under a second; `anfs list`, `anfs show`
and `wsm skill list` take about 2 s.

## Findings

1. **Bare, `-h` and `--help` are the same in all 13 tools**, as the person saw. `cli_dispatch`
   sends a bare invocation to `help` with `_CLI_HELP_LONG=true`. Classic help ignores the flag,
   and sectioned help ignores it at the top level (`_cli_s_top`). cim's `-h` and `--help` differ
   only for a command (`cim status`: 21 and 29 lines).
2. **Top-level help is a manual in pcm and pmm.** pcm prints 121 lines of prose after its flags:
   name resolution, the manifest, memory and dependencies, provisioning, edges. pmm prints 169
   lines: projects, a YAML example, images and networks. A person who types `pcm` to see the
   verbs gets 185 terminal rows, and `pmm` gets 326. wsm (49), ovm (30) and ventoy (25) go the same
   way on a smaller scale. Sectioned help does not change this.
3. **Classic help writes every option on the command's line.** `pmm run [--name NAME] [--rm] ...
   [image]` is 193 columns, and 113 of pmm's 212 lines are over 80. Sectioned help puts only the
   name and the summary there (ppm: none over 80).
4. **The global flags appear in every command's help.** In sectioned help that is 7 of the 22 lines
   of `ppm list -h`, and the same 7 lines in every command and group.
5. **An unknown command prints the whole help to stderr.** The one useful line,
   `pmm: unknown command 'bogus'`, scrolls 213 lines off the screen.
6. **Help can change state.** `bin/pcm` runs `gitsrc_update_stale` for `up` and `install`, and
   `bin/pmm` for `install` and `image build`, before `cli_dispatch`, so before `-h` is seen.
   `pcm up -h` pulls stale sources (here it hung on an ssh fetch). Help must never touch the
   network.
7. **Actions pass their children's output through.** None of these filter what they run:
   - `ppm install`: `brew update` (once a day), the git pulls of stale sources, `Installing N
     package(s):` and the list, `Install <pkg>` per package, then each hook's unfiltered output
     (brew, npm, mise and so on), `mise install <tools>` with mise's output, and an `=== Package
     Messages ===` block. Failures are not separated from routine output, and there is no closing
     line saying what was installed.
   - `pcm up`: each `podman compose` (podman-compose) call's output for each service and each
     dependency, a line for every privilege a service declares, provisioning hook output, and
     varlock's output.
   - `anfs install <stack>`: `== ppm install ...`, `== pcm install ...`, with all of each tool's
     output under them, so the noise of every tool is added together.

   No shared helper runs a child process with its output going to the log. `anfs_info` is a bare
   `printf`, and there is no `-v`. pmm is the good example: `pmm up` prints `Started web1 (arm64,
   hvf); waiting for ssh`, then `web1 is up: pmm shell web1 (ssh ...)`, which says what happened
   and what to run next. `pmm image build` writes the installer to a log file and prints one line
   per step with its time (then `-v` shows the steps' output). Its progress line (`installing,
   Nm: <the end of the log>`) is the only chatter.
8. **Lists have no limit on width, and some default to everything.** table.sh pads every column
   to its widest cell: `pmm image list` is 229 columns (KEY, DISK, SSHKEY and BUILT are default
   columns), `wsm repo list` 114 (URL), `iso catalog list` 102. chorus truncates with `…` in its
   own code. `ppm list` shows all 80 packages, 30 of them not installed. `pcm list`'s FROM column
   (`source/stack`) repeats the first column (`stack/postgres`). An empty list prints nothing, so a
   person cannot tell "none" from "broken".
9. **Errors are short but inconsistent.** Most are one line with the tool's name, which is good.
   The next command is written four ways (`(see: pmm list)`, `(wsm ls)`, `(list them with: iso
   catalog ls)`, or not at all). ppm has 9 `echo "Error: ..."` lines on stdout without the tool's
   name. A usage error does not point to `-h`. tsm prints absolute paths.
10. **Colour is patchy.** Help is coloured only in cim. Status cells are coloured by `_anfs_tone`
    (dirty, unpushed, rejected), by iso's own tones, and in `pmm show`. Warnings and errors are
    never coloured, and a `next:` command is never coloured (cim's included).
11. **Detail views say too much, and sometimes contradict the list.** `ppm show pcm` ends in a
    30-line `tree` of the package's `home/`. It also says `Status: installed (v0.4.3)` beside
    `Version: 0.5.0`, while `ppm list` calls the same package `outdated`.
12. **cim is closest to the target**: sectioned and coloured help, `-h` shorter than `--help`
    for a command, groups whose commands are numbered steps (`cim device`: Add 1–4, Remove), and
    `status` with a NEXT per layer and one `next:` line
    ([transcript](anfs-p295-ux-review.transcripts/cim-status-temp-home.txt)). But its top level still has `-h` equal
    to `--help` and a 19-line manual, and its no-site error is 135 columns.

## Proposed standard

Each rule is MUST, SHOULD or MAY, as in RFC 2119. A rule marked **[check]** can be tested
mechanically by `anfs tool check` and `registry.bats` at `COLUMNS=80`; the rest need judgment
and go in the tool skill.

### H — Help: four levels

| Invocation | Shows | Size |
| --- | --- | --- |
| `<tool>` (bare) | the description, usage, the common commands (one line each), and one line pointing to `-h` and `--help` | ≤ 15 lines |
| `<tool> -h` | every command, one line each, in sections; the global flags as one line | ≤ 40 lines |
| `<tool> --help`, `<tool> help` | `-h`, plus the global flags in full, the settings, the help topics, and examples | ≤ 80 lines |
| `<tool> <cmd> -h` | the summary, usage, the command's own flags, and `Global flags: <tool> -h` | ≤ 25 lines |
| `<tool> <cmd> --help`, `<tool> help <cmd>` | `-h` plus the details, list flags, examples and global flags | ≤ 60 lines |
| `<tool> <group>` and `<group> -h` | the group's commands, one line each | ≤ 25 lines |
| `<tool> help <topic>` | one concept (what a project is, the manifest, dependencies) | no limit |

- H1 MUST: bare, `-h` and `--help` print different things, as above. **[check]** for the sizes;
  bare is not equal to `-h`, and `-h` is not equal to `--help`.
- H2 MUST: every help line fits 80 columns on an 80-column terminal. Descriptions wrap with a
  hanging indent, and a command's options are never written on its row in a command list.
  **[check]**
- H3 MUST NOT: help reads the network, pulls sources, or changes any state. It returns within
  200 ms. **[check]** (time, and a test with no network)
- H4 MUST: concepts longer than the `--help` limit go into `help <topic>` (listed in `--help`
  under "Topics") or the README, not into `cli_help_epilogue`. This is the cure for pcm and pmm.
- H5 SHOULD: every command that takes an argument has at least one example in `--help`. ppm,
  the reference, has none today: `install` needs `name`, `source/name`, `source/` and
  `@category`.
- H6 SHOULD: a tool marks 3–6 common commands for the bare view (one declaration, e.g.
  `CLI_COMMON="list install remove show"`). Without it, bare lists the command names only, packed
  into a few lines.
- H7 MAY: groups whose commands run in order number them as steps, as `cim device` does.
- H8 MUST: an unknown command is one error line, plus the nearest command when there is one, plus
  `next: <tool> -h`. It MUST NOT print the help. **[check]** (≤ 3 lines)

### A — An action's default output

The order is:

1. what is about to happen, when it is more than was named (dependencies, a whole source). This
   is one line, and it is the line a confirmation asks about.
2. one line for each thing acted on: the thing, a past-tense verb, and the fact that matters
   (version, address, URL), aligned like a list.
3. warnings, one line each, after the line of the thing they are about.
4. one summary line (counts and time) when more than one thing was acted on, or when anything
   failed.
5. `next: <command>`, when there is an obvious next step: the one to use the thing, or the one to
   fix what failed.

- A1 MUST: at default verbosity an action prints at most 1 + (one line per thing) + 3 lines, plus
  one extra line per warning. **[check]** against the generator's fixture.
- A2 MUST NOT: pass a child's output through at default verbosity (brew, mise, npm, git, podman
  compose, varlock, tofu, ansible, a package hook's output). It goes to the run's log. On failure,
  the last lines of it (≤ 10), indented under the failed thing, and the log's path are printed.
- A3 MUST: `-v, --verbose` (a new global) shows the children's output, indented under the thing
  it belongs to. `-d` stays the tool's own debug output. `--trace` is unchanged.
- A4 MUST: a run that changed nothing says so in one line (`Nothing to do: core/pcm is
  installed (0.5.0)`). A run that changed something is not silent: it prints at least the summary
  line. (Silent success is for plumbing: `path`, `__complete`, `--json`.)
- A5 MUST: `--json` prints only `anfs_result` (no lines for a person).
- A6 SHOULD: something that takes longer than about 2 s shows one progress line on a terminal,
  rewritten in place (`\r`) and replaced by the result line. Never on a pipe. No log tails at
  default verbosity (pmm's `installing, 3m: ...` moves to `-v`).
- A7 SHOULD: a path is printed once and in `~` form. A long path belongs in `show`, not in an
  action's lines.
- A8 MAY: package messages (ppm's `user_message`) print after the summary, as `note <pkg>: ...`,
  one line each. They replace the `=== Package Messages ===` banner.
- A9 MUST NOT: banners, separators (`==`, `===`), "Done!", or debug-like lines (`Package dir:`,
  `Stale repos:`) at default verbosity.

### L — Lists

- L1 MUST: on a terminal, the default columns of a typical row fit 80 columns. A column whose
  values run long (a URL, a key, a path, a disk name, a list) is `--json` only or `--columns`
  only. **[check]** with the generator's fixture rows.
- L2 SHOULD: table.sh truncates the declared flexible column (one per list, the last free-text
  one) with `…` to the terminal's width. This happens only on a terminal: never piped, never
  `--json`. chorus's own truncation moves into the library.
- L3 SHOULD: at most 5 default columns. A column that can be derived from another (pcm's FROM
  from the first column's source) MUST NOT be a default.
- L4 MUST: an empty list on a terminal prints one line to stderr, `no <kind>s` plus a hint
  (`psm: no skills installed; next: psm ls --all`). Piped or `--json`: nothing, or `[]`.
- L5 SHOULD: a list of a person's things defaults to what they have, and `--all` adds what they
  could have. For `ppm list` that would be installed and outdated by default (this is decision
  D5).
- L6 SHOULD: a list answers within 1 s at the size of a real machine. A slower one caches or says
  why (`anfs list` and `wsm skill list` take about 2 s).
- L7 MAY: a status-like list ends with a summary and a `next:` line, on stderr and on a terminal
  only. This is cim's `status` shape, a MAY until a second tool needs it (decided).
- L8 MUST: `show` and a list agree on a thing's status word (ppm's do not).

### E — Errors

- E1 MUST: an error is one line on stderr, `<tool>: <what is wrong>`, through
  `anfs_die`/`anfs_fail`. It names the thing, never `Error:`, and never goes to stdout.
  **[check]** (grep for `echo "Error`).
- E2 MUST: when a command would help, a second line follows: `next: <command>`. It is the same
  `next:` as an action's and as cim's status, and it replaces `(see: ...)`, `(wsm ls)` and
  `(list them with: ...)`.
- E3 MUST: a usage error is at most 3 lines: what is wrong, `usage: ...`, and
  `next: <tool> <cmd> -h`. An unknown list key names the keys on the `next:` line's own help, not
  in a 140-column line.
- E4 MUST: paths in errors are in `~` form (`anfs_display`), and lines fit 80 columns. A longer
  explanation goes on the `next:` command's help.
- E5 MUST: the exit codes stay as AGENTS.md lists them.

### C — Colour

- C1 MUST: colour only on a terminal. `NO_COLOR` turns it off and `ANFS_COLOR=1` forces it, for
  all output: help, lists, messages, prompts. **[check]** (no escape codes when piped)
- C2 MUST: one map in the library, used by every tool:
  - red: the `error` of `anfs_die`/`anfs_fail`, and failing states (`failed`, `invalid`,
    `missing`, `rejected`, `dirty`).
  - yellow: warnings (`anfs_warn`'s prefix), and states that need attention (`outdated`,
    `stale`, `partial`, `unpushed`, `pending`, `blocked`).
  - cyan: a command to run (`next:`, and `code` in help).
  - bold or yellow-bold: help headings.
  - dim: `-`/null, secondary text, hints.
- C3 MUST NOT: colour carries meaning on its own. The word is always there.
- C4 SHOULD NOT: colour states that are fine (`ok`, `installed`, `running`). Only what needs
  attention is coloured, so it stands out.
- C5 MAY: `--color=auto|always|never` (this is decision D6).

### Rendered: ppm (the reference)

`ppm` (bare), 9 lines:

```
ppm — packages: your tools and their config, from the anfs sources

Usage: ppm <COMMAND> [FLAGS]

  list      Available packages, and the version installed
  install   Install packages and their dependencies
  remove    Remove packages (and the software ppm installed for them)
  show      A package: layers, dependencies, what is installed

All 14 commands: ppm -h · everything: ppm --help
```

`ppm -h`, 24 lines (today's sectioned help with the global flags folded into one line):

```
Usage: ppm [FLAGS] <COMMAND>

Commands:
  list, ls     Available packages, and the version installed
  install      Install packages and their dependencies
  remove, rm   Remove packages (and the software ppm installed for them)
  show         A package: layers, dependencies, what is installed
  deps         A package's dependency tree
  path         Print a package's directory
  cd           Change to a package directory (needs the ppm shell function)
  category     The categories packages are grouped in
  file         Own single files: claim them into your repo, or detach them
  move         Move a package to another source, with its history
  implode      Remove every package ppm installed, then ppm's own files
  config       Settings in ~/.config/ppm
  completion   Output shell completion code
  help         This help, a command's, or a topic

Global flags: -d -v -y -i --json --trace --version (ppm --help)
A command's help: ppm <command> -h
```

`ppm --help` adds the global flags in full, `Topics: package-spec, layers, hooks` (`ppm help
<topic>`) and examples. It stays well under 80 lines.

`ppm install pcm`, default, 6 lines (today's output: the brew update, mise's and the hooks'
output, and the package messages block):

```
Installing core/pcm and 2 dependencies
  core/podman    installed  0.3.1
  core/varlock   current    0.2.0
  core/pcm       updated    0.4.3 → 0.5.0
Installed 2 packages in 41s
next: pcm list
```

The same run when a hook fails:

```
Installing core/pcm and 2 dependencies
  core/podman    failed     brew install podman exited 1
                 Error: podman: SHA256 mismatch
                 log: ~/.local/state/anfs/runs/ppm-1734170000.log
  core/pcm       skipped    needs core/podman
Installed 0 of 3 packages
next: ppm install -v core/podman
```

`ppm install -v pcm` prints the same lines, with brew's, mise's and the hooks' output indented
under each package.

Errors:

```
$ ppm show nosuch
ppm: package 'nosuch' not found
next: ppm list 'nosuch*'

$ ppm isntall pcm
ppm: unknown command 'isntall' (did you mean install?)
next: ppm -h

$ ppm install
ppm: install needs a <package-spec>
usage: ppm install [FLAGS] <PACKAGE-SPEC>…
next: ppm install -h
```

`ppm list` (if decision D5 goes that way): installed and outdated, with the outdated in yellow;
`ppm ls --all` adds the 30 that are available.

### Rendered: pcm (the one the person named)

`pcm` (bare), 10 lines, where today it is 165:

```
pcm — containers: podman compose services, with their config and dependencies

Usage: pcm <COMMAND> [FLAGS]

  list      Every service, defined or running
  up        Start services (and what they depend on)
  down      Stop services
  logs      A service's logs
  show      A service: its definition, state, dependencies and data

All 23 commands: pcm -h · everything: pcm --help · topics: pcm help topics
```

The 121 lines of manual become `pcm help services`, `pcm help manifest`, `pcm help
dependencies`, `pcm help provisioning` and `pcm help edges`.

`pcm up glitchtip`, default. Today this is each podman-compose call's output for three services,
plus the privilege lines and the hook output.

```
Starting stack/glitchtip and 2 dependencies
  stack/postgres   running  127.0.0.1:5432   database glitchtip provisioned
  stack/valkey     running
  stack/glitchtip  running  https://glitchtip.localhost
pcm: warning: stack/glitchtip runs with cap_add NET_ADMIN: <the declared reason>
Started 3 services in 18s
next: pcm logs glitchtip -f
```

`pcm list` default: `CONTAINER STATUS VERSION`, with FROM in `--columns`/`--json`.

## Ranking, worst to best

1. **pcm**: (a) its 165-line top-level help is a manual, and bare, `-h` and `--help` are all of
   it; (b) `up`/`install` pass podman-compose, varlock and the hooks through, so a person cannot
   see what happened; (c) `up -h` and `install -h` pull sources before showing help. An unknown
   command dumps 166 lines.
2. **pmm**: (a) 212 lines of help (326 rows at 80 columns, 113 lines over 80); (b) `image list`
   is 229 columns by default; (c) `install -h` and `image build -h` pull sources. Its `up` output
   is the best model there is.
3. **wsm**: (a) 83 lines of help, 49 of them manual, 38 over 80; (b) `repo list` is 114 columns
   (URL a default column); (c) `skill list` takes 2.1 s.
4. **ppm**: (a) `install` passes brew, mise and the hooks through, ends in an `=== Package
   Messages ===` banner, and prints nothing that says what it did; (b) `list` is all 80 packages,
   and `show` ends in a 30-line tree and disagrees with `list` about status; (c) 9 `Error:` lines
   on stdout, and no examples in its help.
5. **anfs**: (a) `install <stack>` adds together every tool's output under `== <tool> install`
   lines; (b) `list` and `show` take about 2 s; (c) an unknown command dumps 49 lines.
6. **ovm**: (a) usage rows up to 181 columns; (b) a 30-line manual; (c) empty lists print
   nothing.
7. **chorus**: (a) `brief` lines up to 197 columns, and `project list` REPOS 179; (b) `-h`
   equals `--help` everywhere; (c) `check` prints nothing when a path is allowed, which is right
   for agents and hooks but tells a person nothing. Its `list` already truncates to fit (good).
8. **ventoy**: (a) a 25-line manual; (b) `help copy` is 123 columns; (c) `-h` equals `--help`.
9. **iso**: (a) every `catalog list` row is over 80 (102); (b) its next-command hint is worded
   its own way; (c) `-h` equals `--help`. Its help is the shortest (25 lines).
10. **psm**: (a) an empty `list` prints nothing, and `--all` is needed to see anything; (b) no
    `-n`; (c) a 19-line manual.
11. **tsm**: (a) errors with absolute paths at 127 columns; (b) a 19-line manual; (c) `-h`
    equals `--help`.
12. **vsm**: (a) `-h` equals `--help`; (b) `status` and the lists reach the backend, so they are
    slow and cannot be run casually; (c) `help status` is 26 lines of rules. It uses
    `anfs_info` throughout (good).
13. **cim** (best): (a) at the top level `-h` equals `--help`, with a 19-line manual; (b) the
    no-site error is 135 columns; (c) `next:` and the status words are not coloured. Its sections,
    numbered steps and `status`/NEXT are the model.

## Library work and per-tool work

**cli.sh (shared):**
- the four help levels (H1): `cli_dispatch` tells bare from `-h` from `--help`; `-h` leaves out
  the manual and folds the global flags into one line; `CLI_COMMON`; `help <topic>`
  (`cli_topic <name> "<summary>"` and a function or file per topic) (H4, H6).
- sections as the default (03, decided), wrapped at 80 (H2).
- an unknown command in ≤ 3 lines, with the nearest command (H8); usage errors with `next:`
  (E3).
- a global `-v, --verbose` (A3). `ppm path -v` (every layer) and `pmm image build -v` already use
  `-v`: pmm's meaning is the same, ppm's is renamed (`--all`).
- the colour map (C2) shared with table.sh and log.sh, and `--color` if D6 says so.
- checks in `registry.bats` and `anfs tool check` for the rules marked **[check]**.

**table.sh (shared):** width-aware output with one flexible column truncated with `…` on a
terminal (L2, taking chorus's); the empty-list line (L4); the full status-tone map (C2, C4); an
optional stderr footer for L7, unused until a second tool wants it.

**log.sh (shared):**
- `anfs_run <label> -- <cmd>...`: the child's output goes to the run's log; on failure it prints
  the last ≤ 10 lines and the log's path; with `-v` the output is shown live, indented (A2, A3).
- `anfs_item <thing> <verb> [fact]` for the aligned result lines (A1);
  `anfs_summary` and `anfs_next <command>` (A4, E2).
- `anfs_progress` for the one in-place line on a terminal (A6).
- `anfs_warn` in yellow with `warning:`, `anfs_die` in red (C2).
- a run log per invocation for children's output (decision D7).

**Per tool:**
- **pcm**: move the manual into topics; run podman compose, varlock and the hooks through
  `anfs_run`; one `anfs_item` per service; take FROM out of the default `list` columns; pull
  sources after the line is parsed, never for help (`bin/pcm`).
- **pmm**: move the manual into topics; give `image list` default columns of IMAGE STATUS ARCH
  BUILT HELD; move the build's log tail to `-v`; fix the pull-before-help (`bin/pmm`).
- **ppm**: `install`/`remove` through `anfs_run` (brew update, brew, mise, hooks), result lines
  and a summary, package messages as `note` lines; replace the 9 `echo "Error:` lines with
  `ppm_die`; `show` without the tree (`--files`), and with the same status word as `list`; add
  examples; decide D5.
- **anfs**: `install <stack>` runs each tool quietly (`-q` or the default proposed here) and
  prints one line per resource; make `list`/`show` faster.
- **wsm**: move the manual into topics; make `repo list`'s URL `--json` only; make `skill list`
  faster.
- **ovm, ventoy, tsm, psm, iso, chorus, vsm**: shorten their manuals, add L4 empty-list lines, use
  `~` paths (tsm), and make chorus's `brief` and `project list` fit 80 columns. Most of the rest
  comes with sections help and the library.
- **cim**: nothing of its own beyond the 135-column error. It gains the top-level help levels and
  the `next:` colour from the library.

## Decisions for the person

- **D1: what bare shows.** (a) A short overview, ≤ 15 lines, of the common commands
  (recommended: cheap, and in the library). (b) The tool's own state in a few lines, as `cim
  status` does (`ppm`: "37 installed, 13 outdated: ppm ls --status=outdated"). That is per tool
  and slow (`ppm list` takes 0.9 s). (b) could be a MAY on top of (a).
- **D2: where pcm's and pmm's manuals go.** `help <topic>` (recommended: discoverable from
  `--help`, and always in step with the installed version) or the README only.
- **D3: success output.** One line per thing plus a summary (recommended), or silent success
  with `-v` for the lines.
- **D4: `-v` as a global flag**, which renames `ppm path -v` to `--all`.
- **D5: `ppm list` default.** Installed and outdated, with `--all` for everything (recommended),
  or all 80 as now.
- **D6: colour.** Attention states only (recommended), and whether `--color=auto|always|never`
  joins `NO_COLOR`/`ANFS_COLOR` (03 asked this too).
- **D7: where children's output goes.** A log per run under `~/.local/state/anfs/runs/`, pruned
  (recommended: brew's and podman's output would rotate the shared 1 MB `anfs.log` in a few
  installs), or `anfs.log` itself.
- **D8: the next-command form.** A second line, `next: <command>`, everywhere: errors, actions
  and status (recommended). Or keep it on the same line in parentheses.

Once decided, the standard goes into `03-help-and-color` (H, C), a new library plan for A, L and
E (log.sh and table.sh), and `07-tool-generator`'s skill and check (every **[check]** rule).
