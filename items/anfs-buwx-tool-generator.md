---
type: item
id: anfs-buwx
title: "The tool generator, the checker and the skill"
kind: plan
state: done
unit: cli
alias: [cli/07]
created: 2026-12-14
objective: "`anfs tool new` writes a conforming tool that installs and passes its tests at once; `anfs tool check` tests the mechanical rules; the anfs-tool skill says the rest"
v1_status: "done"
---

# 07 — The tool generator, the checker and the skill

Decided with the person on 2026-12-14 (`../units/cli.md`, "Decided (2026-12-14)"): in **core/anfs**
(not the dev package); ppm is the reference for what a person sees, too large to be a template;
the rules are RFC 2119 levels (MUST, SHOULD, MAY, MUST NOT); the skill points into AGENTS.md
rather than repeating it.

Inputs: `anfs-p295-ux-review.md` (the output standard), `anfs-ys52-help-and-color.log.md` (the
rules marked [check]: H1, H2, H3, H8, A1, L1, E1, C1, and how phase 2's ppm meets them), core
AGENTS.md ("The Command Line", "Lists and --json", "Messages", "Configuration", "Records",
"Linking"), stack AGENTS.md ("Tools shipped by packages").

## 1. `anfs tool new <name> [--source S] [--description TEXT]`

Writes `<source>/packages/<name>/` (default source: the person's user source):
- `package.yml` with a quoted description, that parses;
- `home/.local/bin/<name>` on core's libs (`bash`, `paths`, `log`, `cli`, `table`; `config` when
  it has settings): `cli_cmd` declarations, `CLI_DESCRIPTION`, `CLI_COMMON`, a `list` through
  `anfs_table` with a key table, `show`, the config group;
- `home/.config/<name>/<name>.env` documenting each setting (`#NAME=default`), `anfs_tool_paths`;
- `home/.config/sh/20-tools/<name>.sh` with `anfs_complete <name>`;
- `tests/<name>.bats` with the temp-HOME setup (every XDG var inside it), testing help, list,
  `--json`, an unknown command;
- `README.md` stub.
A template directory with placeholders, not heredocs in code. Refuses an existing package.

## 2. `anfs tool check <package>...`

The mechanical MUSTs, as a list (`CHECK STATUS DETAIL`, `--json`; exit 1 on a fail):
package.yml parses (closes the BACKLOG item: nothing parses a package.yml before ppm); quoted
description under 80 chars; the bin sources core's libs and declares with `cli_cmd`; every
setting the tool reads is in its `.env` (as settings.bats checks); tests exist; completion
snippet present; the [check] rules from 03's log, run against the built tool (help sizes and
widths per level, unknown command ≤ 3 lines with `next:`, `--json` valid, list fits 80 columns,
no colour when piped). Runs in a temp HOME.

## 3. The test that keeps the template honest

core/anfs's tests generate a tool in a temp HOME, install it, run its own bats file and `anfs
tool check` on it: all pass. When cli.sh changes, this fails first.

## 4. `core/skills/anfs-tool/SKILL.md`

Generate (`anfs tool new`), check (`anfs tool check`), then the rules that need judgement, each
MUST/SHOULD/MAY/MUST NOT with a pointer into AGENTS.md: the CLI standard and output (06),
records with `by:` (record.sh), definitions only from sources and the scope rule, MUST NOT write
into `~/.ssh`, a source checkout or another tool's folders, print a secret, install software by
hand; SHOULD share command names with sibling tools where the meaning is the same; MAY a
`status` with NEXT (see cim), `cd`, `implode`. ppm named as the reference for what a person sees.
The anfs-dev space asks for it (`space.yml` `skills:`).

## 4b. Claims (added 2026-12-14, the person; items/anfs-h33f-records.md log, "tools stay stack-blind")

- **Skill:** MUST: a tool that installs things records who asked (`by:`, record.sh) and takes
  `--by <claim>` on install and remove, storing the label as given and matching it on remove.
  MUST NOT interpret a claim label or know what a stack, space or onboarding is (only the caller
  knows its label). MUST: a tool installing through another tool passes `--by <its own label>`
  (anfs `stack:<id>`, wsm `space:<id>`). SHOULD: `--if-missing` where "make sure it is there"
  differs from install.
- **`anfs tool check`:** a tool that sources record.sh declares `--by` on its install and remove
  commands; no tool's code (outside anfs's stacks) matches a claim prefix such as `stack:`.
- **`anfs tool check`, also:** a tool's code that calls another tool's install or remove (`ppm
  install`, `psm install`, ...) passes `--by` (a static grep; added 2026-12-14). Forgetting it is
  fail-safe (the install is recorded `manual`, never removed unasked), so this check at write time
  is the guard. A runtime one (cli.sh exporting `ANFS_CALLER` to children, `--by` then required) was
  considered and declined as over-engineering for a handful of call sites; revisit if mislabelled
  `manual` leftovers turn up or tools call each other widely.
- **The generator:** a tool generated with `--records` (or the template's install/remove, if it has
  them) comes with `--by` and record.sh wired.

## 5. Run the checker over today's tools

Report (anfs-buwx-tool-generator.log.md) what `anfs tool check` says of core's and stack's tools; fix only the trivial,
list the rest in BACKLOG.
