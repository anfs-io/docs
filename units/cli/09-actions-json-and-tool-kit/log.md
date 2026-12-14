---
status: done
summary: an action's --json is JSON Lines from the output helpers (anfs_item, info, note, warning, summary, next; anfs_result a typed {"result":{...}} line); --json asks nothing (77); anfs rpc passes --json to actions and relays their objects; anfs tool check's json row runs -n --json, its onboard row reads a newcomer's text; the anfs-tool skill carries cli/07 to setup/06
started_at: "2026-12-15"
completed_at: "2026-12-15"
---

# 09 — Actions speak JSON; the tool kit catches up: log

## What landed

Merged by `git merge --ff-only`, nothing pushed.

| Repo | Commit | Versions | What |
|---|---|---|---|
| core | `c09fae4` | anfs 0.23.0, ppm 0.11.0, pcm 0.8.0, pmm 0.4.1, ui 0.3.5 | A and B (below) |
| core | `34a03cd` | psm 0.5.1 (ppm 0.11.0) | `ppm prune` and `psm prune` speak through the helpers (the survey found their `-n --json` was text) |
| stack | `f9705dd` | remotefs 0.3.0, authentik 0.4.1 | remotefs's tests read the result lines; authentik's README |

### A (decided by the person, as proposed)

- **lib/anfs/log.sh**: `anfs_json_lines` is true when `--json` was given and the running command is
  no list (`--table`) or detail view (`--detail`). Then `anfs_item` prints
  `{"item","status","detail"}` (detail null when none), `anfs_info` `{"info"}`, `anfs_note`
  `{"note"}` and `anfs_warn` `{"warning"}` (on stdout, not stderr; still logged), `anfs_next`
  `{"next"}`, `anfs_summary` `{"summary","counts","exit"}`. The summary is held until the run's
  EXIT trap, so `exit` is the run's real exit status; a `next` after it follows it. Outside the
  tool's own process (a library sourced, a subshell) it prints at once, `exit` 1 when an item failed.
  `-v`'s child output goes to stderr under `--json`. `-q` changes nothing in the JSON.
- **table.sh**: `anfs_result` is `{"result":{...}}`, typed by the key's end: `k?` boolean
  (true/false, yes/no, 1/0), `k#` number, `k[]` list (newline-separated items), else a string;
  an empty value is null (a list `[]`); a wrong value exits 70. In a list or a `--detail text`
  view it is still the bare object (`anfs report status`).
- **cli.sh**: `_cli_json_asks`. `anfs_confirm`, `anfs_ask`, `anfs_choose`, `anfs_prompt` and `-i`
  exit 77 under `--json` without `-y`, at a terminal too. Without a terminal the messages are
  unchanged.
- **anfs rpc**: every run gets `--json` except a stream of a read. Non-stream: one JSON value
  becomes `data` (as before); JSON Lines (an action, or a read that reports what it did such as
  `pcm validate`) become `data: [...]` in order; empty action output is `data: []`; text is still
  `out`. Stream: an action's JSON line is `{"data":{...}}`, anything else `{"out":...}`. A 77's
  `command` is the request's argv, without the added `--json`.
- **anfs-ui** (`lib/anfs/rpc.rb`): `Anfs::RPC.line` turns a streamed `data` object back into the
  line the tool prints (`  item  status  detail`, `next: ...`, `warning: ...`, the summary).
  Before this, a `{"data":...}` line in a stream would have ended the read.
- **Callers**: typed keys (`iso prune` `deleted#`, `report note` `noted?`, `config unset`
  `removed?`, remotefs `removed?`). `pcm provision --json` is its notes, then `{"result":{pairs}}`
  (it was a bare object; the empty case was `echo '{}'`). `anfs tool new --json` prints its item,
  then the result (it used to have its own branch). ppm: its queued `note <pkg>:` messages are
  `{"note":"<pkg>: ..."}` under `--json`, and its own action lines (`Remove x`, `About to ...`,
  `Not installed`, `Installed and current ...`) go through `ppm_say` (anfs_info, or echo during
  install.sh's bash 3.2 bootstrap).

### B: the tool kit

- **anfs tool check**:
  - The `json` row now also runs every command whose `-h` lists `-n, --dry-run`, as
    `-n --json` with no arguments. It runs on a safe PATH: the temp HOME's bin, bash, yq,
    `/usr/bin` and `/bin`, so no brew, podman, op, gh or `/usr/sbin`. The row fails a command
    whose stdout is not JSON. A command that needs an argument (64) is not counted.
  - The `onboard` row also fails a question whose prompt or help names a tool (core's six, or a
    command the package ships), and one with a `source/name` id in its prompt.
  - The keys table in AGENTS.md now lists every check name.
- **Template**: the `--records` tests also run install and remove under `--json`: JSON Lines, the
  summary's counts and exit, and 77 without `-y`. The header says why there is no JSON code.
- **The anfs-tool skill**: new MUST and SHOULD rules for the detail views' text and JSON (cli/08),
  first-class lists (ppm/02), one source of truth for `-n` (ppm/02), and actions' `--json`: say an
  action only through the helpers, never echo or a hand-written JSON branch, `anfs_result` typed,
  ask only through the library. Claims (`--by`, `--if-missing`, stack-blind, tool-to-tool `--by`)
  re-checked: already there from 07. Newcomer text (setup/06): already there; the check now
  covers its mechanical part.
- What is not mechanical, and is a skill rule only: first-class lists, and `-n` printing the
  lists it acts on. No check could tell free text from a list without knowing the tool.
- **AGENTS.md**: "Messages" (the JSON Lines and the 77), "Lists and --json" (anfs_result), the
  toolkit API table and bullets, exit codes, "Writing a tool" (check and new).

## Behaviour changes callers must know

- **`--json` on an action prints JSON Lines**, not text and not one object. A reader that did
  `jq .id` on `anfs report close --json`, `iso pull --json`, `pmm image new --json`, `pcm
  provision --json`, `remotefs add --json`, `anfs tool new --json` or `anfs config set --json`
  reads `select(.result) | .result.id` now. Lists and detail views are unchanged.
- **Empty values from `anfs_result` are `null`**, not `""`. Typed keys are true booleans and numbers.
- **`--json` never asks**: without `-y`, a command that would ask exits 77, even at a terminal.
- **`anfs_note` and `anfs_warn` go to stdout as JSON under an action's `--json`**, not to stderr.
  Under a list or detail view they stay on stderr.
- **rpc**: writes get `--json`. A write's answer is `data: [...]` instead of `out` when it speaks
  through the helpers. A streamed action sends `{"data":...}` lines. The ui handles both.
- **ppm and psm `-q`** now also hide `prune`'s lines, and ppm's `Remove x`, `About to ...`, `Not installed: x` and `Skipping x: not
  supported` (they went through echo before).
- **cim** (not converted, the person's decision): its `--json` from `anfs_result` (site show,
  status, device) is now `{"result":{...}}` lines. Its tests that read `.site` will fail until
  cim moves to detail.sh (BACKLOG).

## Tests

All in temp HOMEs with every XDG variable inside, each file by name with `timeout` and
`</dev/null`:

- **core anfs**: log 33 (5 new), table 24 (1 new), rpc 27 (4 new), tool 13 (2 new; the
  template's rec.bats 13), config, report, iso, registry 76, gum, onboard 42, detail, settings,
  stacks, events, callbacks, push, interaction, work, system, xdg, bash.
- **core ppm**: messages, confirm, records, layered-deps, plan, move, backup, names, upgrade,
  manifest, callbacks, list, software, categories, extensions, login-shell, exit-trap, brew,
  events.
- **core pcm**: provision. **core pmm**: image-sources, machine, network. **core anfsd**:
  agents, bus, inbox.
- **stack remotefs**: run against the worktree's lib (`ANFS_TEST_LIB`).

All pass except the following, each compared with main:

- **iso.bats 29** ("an older release is outdated..."): fails on main too, so it is not from this
  change. BACKLOG.
- **remotefs.bats 1** ("help lists the commands"): fails on main too. BACKLOG.
- **onboard.bats 23**: failed once while other suites ran alongside it, passed alone. Load, not
  this change.

Not run:

- **The ui's rspec**: its gems are not installed on this Mac and nothing may be installed by hand.
  `ruby -c` passes, and `Anfs::RPC.line` was tried by hand. BACKLOG.
- **cim's tests**: excluded by the person's decision.

## The check survey

`anfs tool check` over every core and stack package with a bin, cim left out. It ran twice in
the same temp-HOME harness, with `op` and `gh` stubbed first on PATH:

- **Before**: main's trees (core `5cac927`, stack `2579f54`): 350 ok, 78 skip, 12 warn, 20 fail.
- **After**: the branch at `c09fae4`/`f9705dd`: 347 ok, 78 skip, 12 warn, 23 fail.

The three new fails are all from the extended `json` row: `anfs onboard -n`, `ppm prune -n` and
`psm prune -n` printed text under `--json`. ppm and psm were fixed in `34a03cd` (rechecked: `json`
ok, "JSON only: upgrade -n, prune -n" and "prune -n"). `anfs onboard -n` is its own plan text
and goes to BACKLOG with the apply walk's rework, so after the merge it is 22 fails.

The other 20 fails were there before and are known in BACKLOG ("anfs tool check over today's
tools"):

- anfs `errors` (sources.sh)
- `settings`: anfs-agents, chorus, remotefs, tsm, ventoy, rpi-imager
- `help-width`: gem-local, opm, pikvm, remotefs
- pmm `command-help`
- firstmate, rpi-imager and bip39 are not on the libraries

The new `onboard` rule fails nothing: every declared question names no tool and has no id in its
prompt.

## Leftovers (BACKLOG)

- **cim's `--json` shape**: see above. It changes when cim moves to detail.sh and the helpers.
- **`anfs onboard -n --json` prints its plan as text**. It is the check's one remaining new
  fail; it goes with the apply walk's rework.
- **Actions that print their own lines**: under `--json` they print text, and the check cannot
  see it without arguments.
  - ppm `install -n`'s plan, `remove`'s `Warning: pre_remove failed` / `Aborted` lines,
    install.sh's `WARNING! stowing`.
  - `anfs remove <stack>`: the children's stdout passes through, where install sends it to stderr.
  - stack tools: see the survey.
  A per-tool conversion, with a fixture HOME so the check can run an action with arguments.
- **ui rspec not run here**: run `bundle exec rspec spec/anfs/rpc_spec.rb` where the gems are, or
  in the dev image.
- **iso.bats 29** and **remotefs.bats 1** fail on main.
