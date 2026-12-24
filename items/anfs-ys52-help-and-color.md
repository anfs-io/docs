---
type: item
id: anfs-ys52
title: "Help, colour and output"
kind: plan
state: done
unit: cli
alias: [cli/03]
created: 2026-12-14
objective: "Every tool's help, output, lists, errors and colour follow 06's standard; ppm first, as the reference"
v1_status: "done"
---

# 03 — Help, colour and output

**The spec is `anfs-p295-ux-review.md`**: its MUST/SHOULD/MAY rules, its renders for ppm and
pcm, and its split between shared-library and per-tool work. The person's decisions are in
`../units/cli.md`, "Decided (2026-12-14)": D1-D8 as recommended, sectioned coloured help the
default for every tool, cim's status/NEXT shape stays cim's (only the `next:` line is shared), ppm
the reference.

## Phases

0. **Trustworthy tests first.** BACKLOG: some ppm test files hide failing tests (core.sh replaces
   bats's exit handling). Fix that, and see what it uncovers, before changing ppm's output.
1. **The shared library** (`lib/anfs/cli.sh`, `table.sh`, `log.sh`): the four help levels (bare,
   `-h`, `--help`, `<cmd> -h`) with sections and colour the default; `help <topic>`; short unknown
   command and usage errors; global `-v`; the colour map; `next:`; per-item, summary lines; a child
   command run into a per-run log with the last 10 lines and the log's path on failure; table
   fitting to the terminal width with `…`, the empty-list line. Help never touches the network
   (BACKLOG: `pcm up -h` pulled a source).
2. **ppm, the reference**, to every rule: quiet install (one line per package, summary, `next:`),
   `show` without the file tree and with `list`'s status word, `list` installed and outdated by
   default (`--all`), `path -v` → `--all`, `Error:` echoes replaced.
3. **pcm and pmm**: manuals into `help <topic>`, podman compose and the build log through the run
   log, the pull before help, fewer default list columns (pmm `image list`, pcm `list`).
4. **The rest** (anfs, psm, wsm, iso; stack's vsm, chorus, ovm, ventoy, tsm, cim): adopt; anfs's
   stack installs quiet; wsm's manual into topics, `repo list`'s URL to `--json` only.
5. **Docs**: core AGENTS.md ("The Command Line", "Lists and --json", "Messages"), the rules marked
   for `anfs tool check` listed for cli/07, stack AGENTS.md naming ppm the reference (not ventoy).

Each phase is committed and merged on its own; a later one may start once the library is in.
