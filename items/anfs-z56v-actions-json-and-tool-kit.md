---
type: item
id: anfs-z56v
title: "actions speak JSON; the tool kit catches up"
kind: plan
state: done
unit: cli
alias: [cli/09]
created: 2026-12-14
objective: "Every command that prints something has a --json form, actions included, from the same output helpers; and the anfs-tool skill, `anfs tool new` and `anfs tool check` carry every revision made since cli/07"
v1_status: "done 2026-12-15 (A confirmed by the person, 2026-12-14; log.md)"
---

# Plan 09: actions speak JSON; the tool kit catches up

## A. `--json` for actions (decided: the person, 2026-12-14, as proposed)

Today: lists (`anfs_table`) and, after cli/08, detail views (`detail.sh`) have `--json`. An action
(`ppm install`, `pcm up`, `psm add`) prints 06's A form through `anfs_item`, `anfs_summary`,
`anfs_next`, `anfs_note`; `anfs_result k v` (31 uses) is a flat answer for a few. What the ui hears
today: the bus's events (CloudEvents JSON: `io.anfs.package.installed`, subject `stack/1password`),
and through `anfs rpc` a stream of `{"out": "<text line>"}` then `{"exit": N}`. The run logs
(`~/.local/state/anfs/runs/*.log`) are the children's raw text: for people, not an interface.

Proposal: **an action's `--json` is JSON Lines, from the helpers it already calls**, so every tool
gets it with no code of its own:

```
{"item":"stack/git","status":"installed","detail":"0.3.0"}
{"item":"stack/ssh","status":"kept","detail":"still requested by manual"}
{"summary":"Installed 1 package","counts":{"installed":1,"kept":1},"exit":0}
{"next":"ppm show stack/git"}
```

- `anfs_item` emits one object as it happens (a ui shows progress); `anfs_note`/`anfs_warn` are
  `{"note": ...}` / `{"warning": ...}`; the summary and `next` close it. stderr stays text.
- `anfs_result` becomes one more object (`{"result": {...}}`), its values typed, not flat strings.
- Prompts: `--json` without `-y` on a command that asks is 77 (needs a terminal), as rpc's is.
- `anfs rpc` passes `--json` to actions too and relays the objects (`{"data": {...}}` per line).
- The bus stays what it is: "something changed" for every listener; `--json` is the answer to the
  one caller. The run logs stay text.
- `anfs tool check`: an action run with `--json` prints only JSON lines (the check's existing
  `json` rule, extended).

## B. The tool kit catches up

The anfs-tool skill (core/skills/anfs-tool), `anfs tool new`'s template and `anfs tool check` get
every revision decided since cli/07:

- claims: `--by`, `--if-missing`, stack-blind, tool-to-tool `--by` (done in 07's 4b; re-check);
- detail views (cli/08): `--detail`, the text rules (`Name:` first, `Label:` + `  - item`,
  blank line between sections, exceptions marked on the item, `Requested by`), JSON keys = the
  list's keys plus more, facts as keys (`by_ppm`), never padded labels;
- lists of what a tool manages are first-class lists, never free text in another command's
  output (anfs-lgd3-software.md: `ppm software list`, `upgrade -n` built on lists);
- one source of truth: a command that previews (`-n`) prints the lists it acts on;
- newcomer text (setup/06's pass): prompts and onboarding say why, no tool names or ids, choices
  by human names (`title:`), power-user options as flags;
- A above.

Each as a skill rule (MUST/SHOULD), in the template where it applies, and a check where it can be
mechanical. Then `anfs tool check` over every tool, results into BACKLOG.
