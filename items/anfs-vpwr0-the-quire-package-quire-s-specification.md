---
type: item
id: anfs-vpwr0
title: "The quire package: Quire's specification, JSON Schema and standard document types"
kind: plan
state: ready
unit_id: dsm
blocked_by_ids: [anfs-0zvi6, anfs-3bcqh, anfs-5q0ek, anfs-gzh5w, anfs-stvz8, anfs-59uxm, anfs-lafvf]
needs: person
tags: [kiv]
name: hearth
created_at: "2026-12-28T18:19:36+08:00"
generated: {by: claude-code, at: "2026-12-28T18:19:27+08:00"}
---

# The quire package: Quire's specification, JSON Schema and standard document types

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the
first of the Quire chain after pigeon, pug and weasel.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

The quire package: Quire written down, the brand of anfs's standard document types (pasture Q1,
Q20), apart from the tool that serves it and the store engine that keeps it.

- **The package** (Q3; padlock Q7): `quire`, its own, at `packages/quire` in kernel, layer
  `agents`, with no dependencies. wim depends on it (and on dsm); dsm never does; the stack ships
  both quire and wim.
- **Items only** (padlock Q6 a): Quire's first version covers items, FORMAT.md 2.3-2.5, which
  become its encoding (trowel Q4). The questions (FORMAT 2.10, dsm's kind), references
  (`format/refs.sh`) and attachments (`dsm doc create --attach`) stay dsm's until a later round,
  once optic's route (padlock Q1 b) says how dsm reaches a document type's tool.
- **What it holds** (Q3, Q5): the specification, the JSON Schema (the one source) and the standard
  document types for items: the item's fields (their names, types, which are required, their valid
  values), its item kinds, its workflow states each with its category (Q7), and the default tag
  vocabulary. Its starting text is river's definition (pasture section 1), but an id's grammar,
  which is the store engine's (padlock Q3): Quire says only that an id is unique in its document
  store, stable and never reused.
- **Its scope** (Q2): every family's document types, items first; the other families' (reports,
  releases, decisions and the rest) come with their tools, one round at a time.
- **Rules are data** (Q4 a): quire holds data and its specification, no library; the computed
  rules (a cycle in `after:`, blocked, depth, progress) stay in wim, the code that reads quire for
  items; a quire library only when a second Quire tool needs it.
- **One read command** (padlock Q7): quire ships one command that gives its schema and standard
  types as JSON (a command is not a library, so Q4 a holds; its name by the REST grammar,
  anfs-gptfs). wim and the sdk's generator read quire through it, never its files: a package loads
  no library but its own and core's (kernel AGENTS.md), and `tests/calls.sh` fails on another
  package's library directory. The ui reads Quire only through wim's commands (pasture Q10, Q14),
  never the schema itself.
- **Where today's meaning moves from** (pasture section 1): wim's `WM_KINDS` and `WM_STATES`
  (`wim.sh`), the kinds' declarations in wim's `package.yml`, and the sdk's schema
  (`sdk/schema/anfs.openrpc.json`'s `wim.item.show`) read quire's, through its command, instead of
  holding their own.

**Plan, undo and timings** (padlock, anfs-60e8g, Q12, Q16, Q17). Before any code, its agent
writes this item's Plan (the steps, the bats files by name, done-when) and logs it. Its undo: a
`git revert` of its merge on kernel main, and a revert of any document-store commit it made; after
its merge, before the next job starts, a smoke on a scratch clone of the document store (`wim
create`, `wim update`, `wim log create`, `wim validate`, `dsm validate`, the front matter of twenty
items diffed before and after). Its timings: the bench sets (`packages/wim/bench/run`,
`packages/dsm/bench/run`, best of 3) and the live set on a pinned docs commit (`wim validate`, `dsm
validate`, `wim graph show --json`, `wim show`, `dsm show`, `wim list`, `dsm search`, `dsm store
show --json`, agm's prompt hook; the writes `wim create`, `wim update`, `wim log create`; the
pre-commit `wim item validate --staged`), on main first and then the branch's under `ANFS_JOB`,
and the ui's item pages cold and warm; the before and after in its log and its merge. A regression
over 25% on a live read stops that merge for the person.

## Plan

Written 2026-12-29 before any code (padlock Q12), against kernel main 40061af3, sdk e35bfb4 and the
document store at 3c21598; paths are kernel's unless named. Job `hearth` (`agm job path hearth
kernel|sdk`); its scratch `agm job path hearth scratch -p`, where `timings/` keeps the scripts, the
pinned clone and the numbers.

**What Quire 1 holds.** Items only (padlock Q6 a): an item's stored front matter as a JSON Schema
(FORMAT 2.1's common fields, 2.3's table and 2.11's `refs`: the 23 names of today's
`WM_ITEM_FIELDS`, each with its type, whether it is required and its shape: a title of at most 100
characters, a priority 0-4, dates), and the standard document type: its item kinds, its workflow
states each with its category, the four categories, the tag namespaces (2.8) and the defaults
(kind idea, state draft). The values a document store may override later (kinds, states, tags:
egret, anfs-ucbxp) are the standard type's lists, not `enum`s in the schema, so a store's own
workflow needs no second schema. **Left out:** units and their catalogs (2.2, 2.7), the questions,
references' resolving and attachments (dsm's until a later round), the moves between states and
binding the tools to categories (egret), the id's grammar (the store engine's: Quire says only
unique, stable, never reused), what is derived (blocked, depth, progress: wim's, named in the
specification as not stored), aliases never reused (walnut, anfs-wzp7s). The dozen places wim
names `done` and `dropped` in code (`wim.sh:155`, `:393`, `graph.sh:74`, `:192`, `items.sh:96`,
`:753`, `:796`, `write.sh:363`, `:370`, `:654`, `:674`, `lint.sh:132`, `:185`) are egret's: it binds
them to the categories hearth ships.

1. **The package** (the first merge). `packages/quire/package.yml`: wim's version
   (0.52.0-dev.1), `depends: [core]` (a tool runs on core's cli.sh; pasture Q3's "no dependencies"
   read as none on dsm or wim), `links: [.local/share/anfs/tools/quire/]`, meta `layer: agents`,
   `rpc: true`, `kinds: [{name: types, class: state, noun: type}]` (the grammar's noun: no files,
   no store). `packages/quire/README.md` (what it is, its one command, who reads it). The stack:
   `stacks/system/stack.yml` lists `anfs/quire` before `anfs/wim`. Checks: `ppm validate
   packages/quire`, `anfs tool validate` (quire), `tests/calls.sh`, `tests/layering.sh`,
   `tests/ownership.sh`, `bats tests/calls.bats tests/layering.bats tests/ownership.bats`.
2. **The specification**, `packages/quire/QUIRE.md` (Quire 1, items): river's definition field by
   field (pasture section 1), the one change the id's grammar; what is derived and what is the
   store engine's (path, sections, url, files, links_to) named as not Quire's; the files of step 3
   as its one source. `packages/dsm/FORMAT.md`: 2.3's `kind` and `state` rows give "Quire's
   (QUIRE.md)" for their values, and a line under 2.3, 2.4 and 2.5 says the meaning is Quire's and
   the section its encoding (trowel Q4); the lint marks stay. No glossary change (Quire, workflow
   and category are there).
3. **The data**, beside the command as wsm keeps its `space.schema.yml`:
   `home/.local/share/anfs/tools/quire/item.schema.yml` (JSON Schema 2020-12 in YAML: `$id`,
   `title`, `required: [type, id, title, kind, state]`, the properties in FORMAT 2.3's order, each
   with its description, `additionalProperties: true`: an unknown key stays wim's warning) and
   `item.yml` (the standard type: `kinds: [plan, bug, idea, task]`, `default_kind: idea`, `states:`
   draft open, ready open, done done, dropped dropped, `default_state: draft`, `categories: [open,
   active, done, dropped]`, `tags:` area/<x>, ref/<x>, deferred with what each means and is on, the
   vocabulary open until the items round closes it, pasture section 7). New
   `packages/quire/tests/data.bats`: the schema loads in core's `anfs_schema_check`; every state's
   category is one of the four; the defaults are among the kinds and states; every property has a
   description; FORMAT 2.3's table (2.11's `refs` added as a row) names exactly the schema's
   fields (the encoding cannot drift from its source).
4. **The read command**, `packages/quire/home/.local/bin/quire` on core's cli.sh, its only command
   (padlock Q7): `quire type show <type>` (`quire show item`, the first kind's noun implied), RPC
   `quire.type.show`, grant read; `<type>` is `item` (another: exit 1, "no document type x: one of
   item", next `quire type show item`). A detail (detail.sh), spec `name title version description
   kinds[] default_kind states[name,category] default_state categories[] tags[tag,on,means]
   fields[] schema{}`, the schema in `--json` only. `--json`:
   `{"name": "item", "title": "Item", "version": 1, "description": "...", "kinds": ["plan",
   "bug", "idea", "task"], "default_kind": "idea", "states": [{"name": "draft", "category":
   "open"}, {"name": "ready", "category": "open"}, {"name": "done", "category": "done"}, {"name":
   "dropped", "category": "dropped"}], "default_state": "draft", "categories": ["open", "active",
   "done", "dropped"], "tags": [{"tag": "area/<x>", "on": "...", "means": "..."}, ...], "fields":
   ["type", "id", "title", ...], "schema": {...}}`.
   It reads its files beside itself (`${0%/bin/quire}/share/anfs/tools/quire`, as wsm finds its
   schema; never another package's), one yq; the job line (lib/anfs/job.sh) so `ANFS_JOB` runs a
   job's copy. New `packages/quire/tests/type.bats` (with `helper.bash` and `setup_suite.bash`, the
   link isolation.bats checks): the JSON's keys and values; the text form; the unknown type;
   `quire __schema` has `quire.type.show`, read, its result declared; its time from a temp HOME
   recorded (it is on wim's path once a process).
5. **wim through it** (the second merge). `wim.sh`: `WM_KINDS`, `WM_STATES` and `WM_ITEM_FIELDS`
   go; `_wim_quire` reads `quire type show item --json` once a process (one jq) into those three,
   `WM_KIND_DEFAULT`, `WM_STATE_DEFAULT` and `WM_CATEGORY[<state>]` (egret's, unused yet); called
   by `_wim_lint` (lint.sh:258), create (`write.sh:633-640`) and update's state check
   (`write.sh:290`), never by list, show or graph, so no read gets slower; quire missing or failing:
   exit 69, "wim: quire is not installed: ppm install anfs/quire". `package.yml`: `depends: [core,
   dsm, quire]`, its comment. The tests' setup only: `packages/wim/tests/helper.bash` links quire's
   bin and data into the temp HOME, as it links dsm; `packages/rsm/tests/helper.bash` too (it links
   wim). New `packages/wim/tests/quire.bats`: a stub quire first on PATH declaring a kind `chore`
   and a state `doing`: `wim create --kind chore` and `wim validate` over `state: doing` pass (wim
   reads the command, not files); no quire: create and validate 69 with the message, list and show
   still run; `rg` finds no copy of the lists in wim's code (its help text aside). Unchanged in
   what they assert, all twelve of wim's: `write.bats` (270, 288: "a state is one of: draft
   ready done dropped"), `hooks.bats` (33: the kind's enum), `records.bats`, `aliases.bats`,
   `commands.bats`, `features.bats`, `graph.bats`, `cache.bats`, `counts.bats`, `docs.bats`,
   `index.bats`, `scale.bats`; and `bats packages/rsm/tests`, `tests/calls.sh` (wim's call to
   quire declared). wim's help keeps naming today's kinds and states (`bin/wim` 76-77, 201, 227):
   static text, egret's when a store's own come.
6. **wim.item.show's schema from Quire** (the second merge, then the sdk; the route is Q1, Rec
   c). Core: `cli_cmd --detail-schema <key>=<function>` (cli.sh, methods.sh `_am_detail_schema`):
   a `{}` key's JSON Schema given by the tool's function, called only for `__schema`, never on a
   run; a failing function leaves the open object and a warning, `__schema` still one object. wim's
   `item show` declares `--detail-schema fields=_wim_item_schema` (`_wim_quire`'s `.schema`). New
   `packages/core/tests/detail-schema.bats` (the schema under the key; not called by a run; the
   failing case); `registry.bats` unchanged (its known fails 41-43); `quire.bats` gains `wim
   __schema`'s `wim.item.show` result with `fields` Quire's schema. Then, after the install, in the
   sdk: `bin/export-schema && bin/generate` (`fields` becomes a typed `Result.one`), its code
   unchanged (sdk AGENTS.md: nothing there names a stack tool); `ruby/test/drift_test.rb`,
   `result_test.rb`, `model/test/generated_test.rb` and RuboCop on the generated files.

**The landing** (Q2). Each merge rebased on main just before, `git merge --ff-only`, its exit
checked. The first merge is steps 1-4: nothing calls quire yet, so nothing live changes. Then
`ppm install anfs/quire` on this Mac (Q2). Then the second merge, steps 5 and 6's kernel part (live
at once: wim then needs quire); then the sdk's commit; then the smoke; the worktrees and branches
removed.

**Undo** (padlock Q16), newest first: the sdk commit `git revert`ed; the second merge's commits
reverted on kernel main (`git revert --no-edit <before>..<after>`: wim back on its own lists,
quire left installed and unused); the first merge's reverted and `ppm remove anfs/quire`. hearth
writes no document-store data: its store commits are this item's own (the plan, its log), reverted
only if the work is.

**The smoke**, after the second merge and before resin starts: `timings/pinned.sh` on a fresh clone
of the document store's commit then current, in wim's tests' isolation (a temp HOME, the stubs, no
real `~/.local/bin`, events off: no write can reach the real store): the front matter of twenty
items saved, then `wim create`, `wim update state=ready`, `wim log create`, `wim validate`, `dsm
validate` (no fail, main's warns), the twenty diffed (none changed), the new item's keys in
`WM_KEY_ORDER`.

**The timings** (padlock Q17), main's below, the branch's the same way: (a) the bench sets from the
worktree, `packages/wim/bench/run -r 3`, `packages/dsm/bench/run -r 3`; (b) the pinned set,
`timings/pinned.sh <worktree> timings/docs-3c21598` against main's `timings/pinned.sh <kernel
source clone> timings/docs-3c21598`: the reads, the three writes and the pre-commit check on the
same pinned commit, isolated; (c) the live set, `timings/live.sh <docs store>`, reads only, under
`ANFS_JOB=hearth` after the install, and the ui's two pages warm (cold needs a restart: a job's own
ui on its own port, padlock Q5). Best of 3 throughout. A read in (b) or (c) more than 25% slower
stops the second merge for the person; the before and after go in this log and the merge's
message.

**Done when:** `quire type show item --json` gives the shape above from its two files; wim's
kinds, states and fields come only from it; wim's twelve bats files and rsm's pass but the known
fails, the new `data.bats`, `type.bats`, `quire.bats` and `detail-schema.bats` pass; calls,
layering, ownership, `ppm validate` and `anfs tool validate` clean; the sdk's `wim.item.show` has
`fields` as Quire's item; the smoke clean; the timings recorded, none over 25%; this item done,
walnut and turnip next (padlock Q8, Q13).

**The baseline on main** (2026-12-29, kernel 40061af3; best of 3, in ms; the scripts, the pinned
clone and the raw rows in the job's scratch `timings/`):

| Set | Read | 1k | 5k | 20k |
|---|---|---|---|---|
| wim bench | show | 615 | 668 | - |
| | list | 310 | 395 | - |
| | list.page | 284 | 311 | - |
| | validate | 930 | 2930 | |
| dsm bench | show | 359 | 398 | 591 |
| | list | 349 | 1146 | 4120 |
| | list.page | 332 | 1049 | 3694 |
| | search | 406 | 2536 | 22444 |
| | validate | 1692 | 9491 | |

wim's 20k store was never made: `bench/scale -n 20000` was still writing it after 25 and then 55
minutes (two runs, stopped by their timeouts), so wim's set is compared at 1k and 5k (dsm's makes
its 20k in 207 s). dsm's search.common was not timed: its query names `items_fts`, gone since
mambo, so
`packages/dsm/bench/run` fails on main (filed: anfs-f6vqn); the dsm set was run through
`bench/scale` with the rest of its reads.

| Read | Pinned (3c21598, isolated, main's checkout) | Live (the real store at 3c21598, reads only) |
|---|---|---|
| `wim validate` | 954 (first run 6382) | 1378 (first run 8536) |
| `dsm validate` | 3259 | 4404 |
| `wim graph show --json` | 878 | 1340 |
| `wim show anfs-vpwr0` | 731 | 1168 |
| `dsm show anfs-vpwr0` | 487 | 875 |
| `wim list` | 280 | 424 |
| `dsm search quire` | 183 | 325 |
| `dsm store show --json` | 89 | 113 |
| `wim create --commit` | 5644 | not run on the real store |
| `wim update state=ready` | 10336 | not run |
| `wim log create` | 5665 | not run |
| `wim item validate --staged` (one item) | 138 | not run |
| agm's prompt hook: its read, `agm message count --json` | | 23 |
| the ui's `/anfs/technical/items`, warm | | 57 (first 4600) |
| the ui's item page, `/items/anfs-vpwr0`, warm | | 17 (first 2543) |

The prompt hook itself (`claude/hook prompt`) takes the coordinator's lease when it is free, so it
is never run for a timing: its one read is. The ui's cold pages need a restart (a job's own ui,
padlock Q5), not taken. The writes are slow in the isolated copy (5-10 s: each commits and renders
its unit's list over 1,259 items); the branch is measured the same way, so the comparison holds.

**Needs the person:** Q1-Q3 below, before any code (a batch; `y all` takes every Rec).

1. **How `wim.item.show`'s schema comes from Quire.** padlock Q7 says the sdk's generator reads
   quire's command; but the sdk's schema is exported from `rpc.discover`, and the sdk's AGENTS.md
   says nothing there names a stack tool. a) The sdk's `bin/export-schema` calls `quire.type.show`
   by name and gives its schema to every `<tool>.<noun>.show` whose noun is a Quire type (sdk only;
   the sdk names a stack tool, and its schema is no longer `rpc.discover`'s alone). b) Core's
   toolkit API serves document types itself (a package's meta declares them, `rpc.discover`
   carries them in `components.schemas`, a result names one): the widest change, in core. c)
   wim, quire's client, gives it: core's `cli_cmd` gains `--detail-schema <key>=<function>`, called
   only for `__schema`; wim's `item show` declares `fields` from `quire type show item --json`;
   `rpc.discover` then says it for every client (the sdk, the ui-kit, anfsd), the sdk is only
   regenerated, and core names no package. Rec: c. Reverses, if c: padlock Q7's wording ("the
   sdk's generator reads it through that") becomes "through wim's method schema".
2. **The landing in two merges, with the install between.** Once wim reads quire, a kernel main
   without quire installed breaks every `wim create`, `update` and `validate` (the pre-commit check
   too) at once: the tools are links. The first merge ships the package alone (nothing calls it),
   then `ppm install anfs/quire` on this Mac (it links `~/.local/bin/quire` and its data; undone by
   `ppm remove anfs/quire`), then the second merge switches wim. The second Mac gets it with its
   next stack apply (another host: yours). Rec: yes, and the agent runs the install on this Mac
   under your go on this question.
3. **wim's `package.yml` kinds stay as they are.** The Spec says they read quire's; they are the
   store engine's declarations (place, id, the fields it indexes, the alias rule), data a package
   cannot fill from a command. The one piece of Quire's meaning in them, the alias rule's `unless:
   {state: [done, dropped]}`, goes in walnut (padlock Q8), right after hearth. Rec: yes (the Spec's
   bullet reads "wim's `WM_KINDS`, `WM_STATES` and `WM_ITEM_FIELDS`, and the sdk's schema").

## Log

### 2026-12-29

- Q1-Q3 shelved by the person (2026-12-29, tired), to pick up first thing next session, with pasture. Read against seaside (anfs-2ie2u) they were put as: Q1 c for the methods schema, plus quire rpc: true so the models read quire.type.show once at load (seaside Q2: models built from the schema at load); Q2 as written; Q3 the storage declarations stay in wim package.yml, links leave for x-quire-association in Quire schema (seaside Q1, Step A).
- The Rails naming plan filed: acorn (anfs-gzh5w), one naming standard for front matter and dsm's index (FORMAT 3, dsm migrate --to 3). Its Q15 Rec: it lands before hearth, hearth's after: gains it, and item.schema.yml carries the new names from its first version (unit_id, after_ids, created_on, closed_on, aliases, generated_by/_at); the Plan's 23 names of WM_ITEM_FIELDS are read from FORMAT 3.
- Q1-Q3 deferred (kiv) by the person, 2026-12-29: after they explore the quire-orm spike's sandbox by hand
- Plan written in full before code (padlock Q12): six steps (the package; QUIRE.md and FORMAT 2.3-2.5 as its encoding; the schema and the standard type as data; the read command quire type show item; wim through it; wim.item.show's fields from Quire), the bats files by name, landing in two merges, undo, smoke and timings; the baseline on main taken (bench sets, the pinned set at 3c21598, the live reads); Q1-Q3 for the person, needs: person. Found: dsm's bench fails on main (anfs-f6vqn).

### 2026-12-28

- padlock (anfs-60e8g) applied: items only (Q6 a: the questions, references and attachments stay dsm's); one read command, `packages/quire` in kernel, wim and the sdk's generator through it, the ui only through wim (Q7); its undo and smoke (Q16) and timings (Q17) in the standard paragraph; the Plan gains the command's step; the Quire chain line.
