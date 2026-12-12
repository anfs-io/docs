---
objective: Every tool's command line reads the same — the same groups, and every list in one shape
status: pending; 03–05 added 2026-12-12 (help and colour, summary and next, -i), before setup/06
---

The tools grew one at a time, and their command lines show it. psm puts its main resource in a
`skills` group where every other tool has it at the top. wsm lists repositories with an option
(`list -r`) where psm has a `repo` group. Lists disagree on the first column (pcm's `NAME` and a
separate `SOURCE`, ppm's `PACKAGE` as `source/name`) and on the word for state (`STATUS`,
`STATE`, `NOTE`).

After this unit, a person or an agent who knows one tool's lists can read every tool's, and
`anfs <resource> list` (from `dev-source/02-work`) looks the same for every resource.

Depends on: nothing. Runs as its own job beside `dev-source/01-move`, once `anfs work` exists.

## Decisions

- **No aliases for the old forms.** As with pim, no backwards compatibility.
- **A list's JSON keys change with it.** CLAUDE.md says a renamed key breaks its readers; that is
  the cost, paid once, with every reader changed in the same commit series.

## Plans

1. `01-one-shape` — psm's groups, `wsm repo`, and the list convention in every tool
2. `02-ppm-status`
3. **`03-help-and-color`** (to write; asked by the person 2026-12-12, before onboarding is redone):
   cim's help (`CLI_HELP_STYLE=sections`: help in sections, coloured on a terminal; `NO_COLOR` off,
   `ANFS_COLOR=1` forces) is the model; cim is the only tool using it. Decide: sections and colour
   as every tool's default, or per tool; one colour rule for all output (help, lists, `anfs_info`/
   `anfs_warn`, prompts), and whether a `--color=auto|always|never` option joins `NO_COLOR` and
   `ANFS_COLOR`; `-h` short and `--help` long everywhere. Measure that help stays fast.
4. **`04-summary-and-next`** (to write): cim's `status` shape (each row's STATUS, a one-line summary
   of the counts, the NEXT command that takes a row on, then the one next thing overall) as a
   shared convention in cli.sh/table.sh, adopted by the tools with a `status` (vsm, chorus, ppm,
   pcm, wsm …), so every `status` reads the same and tells you what to run.
5. **`05-interactive`** (to write): `-i, --interactive` is built (setup/01: cli.sh asks for missing
   arguments, then options; exit 77 without a terminal; 64 with `-y`), but its by-hand checks were
   never done and no tool's flows were reviewed with it. Try it at a terminal across the tools,
   fix what reads badly (prompts, candidates, defaults, colour from 03), and settle the letter
   (the person said `-I` on 2026-12-12; setup decided `-i`: confirm).

Order (with the person, 2026-12-12): 03, 04, 05 before onboarding is looked at again
(`units/setup.md`, plan 06).
