---
type: item
id: anfs-vpwr0
title: "The quire package: Quire's specification, JSON Schema and standard document types"
kind: plan
state: done
unit_id: 1y234rcrkc
name: hearth
created_at: "2026-12-28T18:19:36+08:00"
closed_at: "2026-12-30T01:46:05+08:00"
generated: {by: claude-code, at: "2026-12-28T18:19:27+08:00"}
---

# The quire package: Quire's specification, JSON Schema and standard document types

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the
first of the Quire chain after pigeon, pug and weasel.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `blocked_by_ids`: pigeon, pug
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
  rules (a cycle in `blocked_by_ids`, blocked, depth, progress) stay in wim, the code that reads
  quire for items; a quire library only when a second Quire tool needs it.
- **The associations** (seaside, anfs-2ie2u, Q1, Q4, Q13 and its Decided lines of 2026-12-29):
  every field that holds a reference is declared once, in Quire's schema, with the keyword
  `x-quire-association` on an ordinary JSON Schema field (the `x-` an extension a validator
  ignores; the `quire` namespace as `x-quire-kind` and `x-quire-store` have it). Its keys are
  Rails' words: `class_name` (the target's kind), `inverse_of` (the inverse's name), `name` (the
  association's, only when it is not the field without `_id`/`_ids`) and `external` (its values
  point into other stores, as `{store_id, record_id}`, `#/$defs/external_ref`). The macro is never
  declared: it comes from the field's shape (an id: `belongs_to`; an array of ids: has many by
  ids; their inverses has_many and has many by who lists me). Quire 1 declares `unit_id`,
  `blocked_by_ids` (`name: blocked_by`, `inverse_of: blocks`), `external_blocked_by` (the
  external field, seaside Q13; quill's split of the data is seaside's Step A) and `refs` (Q4);
  `epic_id` comes with crag (anfs-e1zqi). The models read an external value as a GlobalID
  (`gid://<store_id>/<Kind>/<record_id>`); the store engine never learns a target's kind.
- **One read command** (padlock Q7): quire ships one command that gives its schema and standard
  types as JSON (a command is not a library, so Q4 a holds; its name by the REST grammar,
  anfs-gptfs). wim reads quire through it, never its files: a package loads no library but its own
  and core's (kernel AGENTS.md), and `tests/calls.sh` fails on another package's library
  directory. The SDK has no generated models now: they are built from Quire's schema at load
  (seaside Q2), and how they reach the schema is Q1. The ui reads Quire only through wim's
  commands and anfs-model's models (pasture Q10, Q14), never the schema itself.
- **Where today's meaning moves from** (pasture section 1): wim's `WM_KINDS`, `WM_STATES` and
  `WM_ITEM_FIELDS` (`wim.sh:28-32`), and the sdk's schema (`sdk/schema/anfs.openrpc.json`'s
  `wim.item.show`), read quire's, through its command, instead of holding their own. wim's
  `package.yml` keeps only the store engine's storage declarations (`files`, `place`, `id`, the
  `fields` it indexes; the alias rule until walnut): data the engine reads, which no command can
  fill (Q3). Its `links:` is a reference's declaration, so it leaves for the schema's
  `x-quire-association` (seaside Q1); when is Q3.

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
document store at 3c21598. Checked again 2026-12-29 against kernel main f24d0920 (FORMAT 3.1, the
renames acorn and hawk landed), sdk beeb48e (0.52.0) and seaside's (anfs-2ie2u) decisions: the
paths and lines below are today's; the baseline's numbers are the old main's. Paths are kernel's
unless named. Job `hearth` (`agm job path hearth kernel|sdk`); its scratch `agm job path hearth
scratch -p`, where `timings/` keeps the scripts, the pinned clone and the numbers.

**What Quire 1 holds.** Items only (padlock Q6 a): an item's stored front matter as a JSON Schema
(FORMAT 3.1's 2.3 table, with 2.1's common fields and 2.11's `refs`: the 19 names of today's
`WM_ITEM_FIELDS`, `type id name title kind state unit_id blocked_by_ids needs created_at closed_at
repo_names objective generated verified tags status priority refs`, and `external_blocked_by`, 20;
each with its type, whether it is required and its shape: a title of at most 100 characters, a
priority 0-4, datetimes), its reference fields' `x-quire-association` (the Spec's associations),
and the standard document type: its item kinds, its workflow
states each with its category, the four categories, the tag namespaces (2.8) and the defaults
(kind idea, state draft). The values a document store may override later (kinds, states, tags:
egret, anfs-ucbxp) are the standard type's lists, not `enum`s in the schema, so a store's own
workflow needs no second schema. **Left out:** units and their catalogs (2.2, 2.7), the questions,
references' resolving and attachments (dsm's until a later round), the moves between states and
binding the tools to categories (egret; the state graph as `x-quire-states` is leapfrog's,
anfs-ntfog, after cloud), the id's grammar (the store engine's: Quire says only unique, stable,
never reused), what is derived (blocked, depth, progress: wim's, named in the specification as
not stored), aliases never reused (walnut, anfs-wzp7s), and what the associations need of the
tools: `[lint: ref]` over every declared field, the external field split from `blocked_by_ids`,
the list filters for each reference and inverse (seaside's Step A), the models built from the
schema (seaside's Step B). The places wim names `done` and `dropped` in code (`wim.sh:155`,
`:393`, `graph.sh:74`, `:192`, `:218`, `items.sh:96`, `:755`, `:798`, `write.sh:347`, `:362`,
`:369`, `:547-549`, `:630`, `:648`, `lint.sh:185`, `:252`) are egret's: it binds them to the
categories hearth ships.

1. **The package** (the first merge). `packages/quire/package.yml`: wim's version
   (0.52.0 on today's main), `depends: [core]` (a tool runs on core's cli.sh; pasture Q3's "no dependencies"
   read as none on dsm or wim), `links: [.local/share/anfs/tools/quire/]`, meta `layer: agents`,
   `rpc: true`, `kinds: [{name: types, class: state, noun: type}]` (the grammar's noun: no files,
   no store). `packages/quire/README.md` (what it is, its one command, who reads it). The stack:
   `stacks/system/stack.yml` lists `anfs/quire` before `anfs/wim`. Checks: `ppm validate
   packages/quire`, `anfs tool validate` (quire), `tests/calls.sh`, `tests/layering.sh`,
   `tests/ownership.sh`, `bats tests/calls.bats tests/layering.bats tests/ownership.bats`.
2. **The specification**, `packages/quire/QUIRE.md` (Quire 1, items): river's definition field by
   field (pasture section 1), the one change the id's grammar; what is derived and what is the
   store engine's (path, sections, url, files, links_to) named as not Quire's; the files of step 3
   as its one source; `x-quire-association` as Quire's keyword (its four keys, the macro from the
   field's shape, what `external` holds), the values Quire's and their resolving the tools'.
   `packages/dsm/FORMAT.md` (3.1): 2.3's `kind` and `state` rows give "Quire's (QUIRE.md)" for
   their values, a row for `external_blocked_by` (seaside Q13: declared now, its entries split
   from `blocked_by_ids` in Step A; 11's 3.1 note says so), and a line under 2.3, 2.4 and 2.5 says
   the meaning is Quire's and the section its encoding (trowel Q4); the lint marks stay. No
   glossary change (Quire, workflow, category and blocked by are there).
3. **The data**, beside the command as wsm keeps its `space.schema.yml`:
   `home/.local/share/anfs/tools/quire/item.schema.yml` (JSON Schema 2020-12 in YAML: `$id`,
   `title`, `required: [type, id, title, kind, state]`, the properties in FORMAT 3.1's 2.3 order,
   each with its description, `additionalProperties: true`: an unknown key stays wim's warning;
   `$defs` `id` and `external_ref` (`{store_id, record_id}`, FORMAT 2.11's canonical map); the
   associations: `unit_id` `{class_name: unit, inverse_of: items}`, `blocked_by_ids` `{class_name:
   item, name: blocked_by, inverse_of: blocks}` (seaside's Decided example, verbatim),
   `external_blocked_by` an array of `external_ref` with `{class_name: item, external: true}`,
   `refs` as Q4 settles; `epic_id` added by crag) and
   `item.yml` (the standard type: `kinds: [plan, bug, idea, task]`, `default_kind: idea`, `states:`
   draft open, ready open, done done, dropped dropped, `default_state: draft`, `categories: [open,
   active, done, dropped]`, `tags:` area/<x>, ref/<x>, deferred with what each means and is on, the
   vocabulary open until the items round closes it, pasture section 7). New
   `packages/quire/tests/data.bats`: the schema loads in core's `anfs_schema_check`; every state's
   category is one of the four; the defaults are among the kinds and states; every property has a
   description; FORMAT 2.3's table (2.11's `refs` added as a row) names exactly the schema's
   fields (the encoding cannot drift from its source); every `x-quire-association` has only
   Quire's keys (the four, and Q4's), an `inverse_of` names no field of its own, `external` is on a field of
   `external_ref`s only; every field in wim's `links:` (package.yml) is declared with a
   non-external `x-quire-association` (Q3: the store engine indexes no field the schema does not
   call a reference; optic makes the two equal, Step A takes `links:` out).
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
   ["type", "id", "title", ...], "schema": {...}}`, the schema whole, its `x-quire-association`
   keys and `$defs` kept.
   It reads its files beside itself (`${0%/bin/quire}/share/anfs/tools/quire`, as wsm finds its
   schema; never another package's), one yq; the job line (lib/anfs/job.sh) so `ANFS_JOB` runs a
   job's copy. New `packages/quire/tests/type.bats` (with `helper.bash` and `setup_suite.bash`, the
   link isolation.bats checks): the JSON's keys and values; the text form; the unknown type;
   `quire __schema` has `quire.type.show`, read, its result declared; the schema's associations
   in `--json`; its time from a temp HOME recorded (it is on wim's path once a process). quire
   names no store, so it takes no `--store` (spring, anfs-rg1oy).
5. **wim through it** (the second merge). `wim.sh`: `WM_KINDS`, `WM_STATES` and `WM_ITEM_FIELDS`
   go; `_wim_quire` reads `quire type show item --json` once a process (one jq) into those three,
   `WM_KIND_DEFAULT`, `WM_STATE_DEFAULT` and `WM_CATEGORY[<state>]` (egret's, unused yet); called
   by `_wim_lint` (lint.sh:258; its enum checks `_wim_lint_item`, `lint.sh:58-62`), create
   (`write.sh:615-616`) and update's state check (`write.sh:289`), never by list, show or graph, so no read gets slower; quire missing or failing:
   exit 69, "wim: quire is not installed: ppm install anfs/quire". `package.yml`: `depends: [core,
   dsm, quire]`, its comment. The tests' setup only: `packages/wim/tests/helper.bash` links quire's
   bin and data into the temp HOME, as it links dsm; `packages/rsm/tests/helper.bash` too (it links
   wim). New `packages/wim/tests/quire.bats`: a stub quire first on PATH declaring a kind `chore`
   and a state `doing`: `wim create --kind chore` and `wim validate` over `state: doing` pass (wim
   reads the command, not files); no quire: create and validate 69 with the message, list and show
   still run; `rg` finds no copy of the lists in wim's code (its help text aside). Unchanged in
   what they assert, all twelve of wim's: `write.bats` (271, 289: "a state is one of: draft
   ready done dropped"), `hooks.bats` (33: the kind's enum), `records.bats`, `names.bats` (was
   `aliases.bats`),
   `commands.bats`, `features.bats`, `graph.bats`, `cache.bats`, `counts.bats`, `docs.bats`,
   `index.bats`, `scale.bats`; and `bats packages/rsm/tests`, `tests/calls.sh` (wim's call to
   quire declared). wim's help keeps naming today's kinds and states (`bin/wim` 76-77, 199, 227):
   static text, egret's when a store's own come.
6. **The schema to the SDK through wim** (the second merge, then the sdk; the route is Q1, Rec
   d). Core: `cli_cmd --detail-schema <key>=<function>` (cli.sh, methods.sh `_am_detail_schema`):
   a `{}` key's JSON Schema given by the tool's function, called only for `__schema`, never on a
   run; a failing function leaves the open object and a warning, `__schema` still one object. wim's
   `item show` declares `--detail-schema fields=_wim_item_schema` (`_wim_quire`'s `.schema`). New
   `packages/core/tests/detail-schema.bats` (the schema under the key; not called by a run; the
   failing case); `registry.bats` unchanged (its known fails 41-43); `quire.bats` gains `wim
   __schema`'s `wim.item.show` result with `fields` Quire's schema (its `$defs` rebased under the
   key, so a `$ref` resolves inside `rpc.discover`'s document). And the models' read (Q1 d): a wim
   read, grant read, that gives the item type of a store (`quire type show item --json`'s object
   passed through; the store's `quire.yml` applied once egret lands), `--store` its store (spring),
   its name by the REST grammar (anfs-gptfs; not quire's noun `type`: one tool keeps each kind);
   `quire.bats` gains it (a stub quire's type comes back as it is). Then, after the install, in the
   sdk: `bin/export-schema && bin/generate` (`fields` becomes a typed `Result.one`; the new read a
   generated method), its code unchanged (sdk AGENTS.md: nothing there names a stack tool);
   `ruby/test/drift_test.rb`, `result_test.rb`, `model/test/generated_test.rb` and RuboCop on the
   generated files. The models built from that read at load (`x-quire-association` into
   associations, GlobalID, `StoreNotReachable`, `strict_loading`) are seaside's Step B, not
   hearth's.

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

**The timings** (padlock Q17), main's first, the branch's the same way. The baseline below is the
old main's (40061af3, before FORMAT 3 and 3.1) and its pinned clone (3c21598) is format 2.6: every
reader on today's main refuses a store below 3.1, so the agent pins a 3.1 commit of the document
store (a62f48e, hawk's migration, or the commit then current) and takes main's set again before
the branch's; the old numbers stay below for reading, not for the 25% test. (a) the bench sets
from the worktree, `packages/wim/bench/run -r 3`, `packages/dsm/bench/run -r 3` (dsm's fails on
main still, anfs-f6vqn: its reads through `bench/scale` as before); (b) the pinned set,
`timings/pinned.sh <worktree> timings/docs-<pin>` against main's `timings/pinned.sh <kernel
source clone> timings/docs-<pin>`: the reads, the three writes and the pre-commit check on the
same pinned commit, isolated; (c) the live set, `timings/live.sh <docs store>`, reads only, under
`ANFS_JOB=hearth` after the install, and the ui's two pages warm (cold needs a restart: a job's own
ui on its own port, padlock Q5). Best of 3 throughout. A read in (b) or (c) more than 25% slower
stops the second merge for the person; the before and after go in this log and the merge's
message.

**Done when:** `quire type show item --json` gives the shape above from its two files; wim's
kinds, states and fields come only from it; wim's twelve bats files and rsm's pass but the known
fails, the new `data.bats`, `type.bats`, `quire.bats` and `detail-schema.bats` pass; calls,
layering, ownership, `ppm validate` and `anfs tool validate` clean; the schema declares
`unit_id`, `blocked_by_ids`, `external_blocked_by` and `refs` with `x-quire-association`; the
sdk's `wim.item.show` has `fields` as Quire's item and wim's type read is a generated method; the
smoke clean; the timings recorded, none over 25%; this item done,
walnut and turnip next (padlock Q8, Q13).

**The baseline on the old main** (2026-12-29, kernel 40061af3, before FORMAT 3 and 3.1; taken
again on today's main before the branch's, the timings above; best of 3, in ms; the scripts, the
pinned clone and the raw rows in the job's scratch `timings/`):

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

Q1-Q4, asked before any code (a batch), were rewritten 2026-12-29 against seaside (anfs-2ie2u)
and today's main (the shelved Q1-Q3 they replace are in git, 925b0fc); all four are decided
(below). Q5 came up in the build.

1. **How the SDK gets Quire's schema.** Decides the route for the methods and the models: seaside
   Q2 builds the models from the schema at load, so they need the schema itself, associations
   included, not only `wim.item.show`'s fields.
   a) the sdk's `bin/export-schema` calls `quire.type.show` and copies it into the OpenRPC: the
   sdk names a tool, and the models get nothing at load.
   b) core's `rpc.discover` serves document types from a package's meta: the widest change, in
   core.
   c) wim gives the methods' schema (`--detail-schema`, core naming no package), and the models
   read `quire.type.show` once at load, cached (quire `rpc: true`): no package or grant rule
   broken (quire is kernel's, its read a read), but anfs-model is a client going around wim to
   Quire, against pasture Q10 and Q14 and kernel AGENTS.md's client layer ("a workflow's states
   come from wim's commands"), and after egret it would read Quire's defaults, not a store's
   `quire.yml`.
   d) c's methods' schema, and the models read the item type through a wim read once per store at
   load, cached (Quire's type passed through now, the store's `quire.yml` applied after egret).
   Rec: d. Reverses: padlock Q7's "the sdk's generator reads quire's command" (there is no model
   generator now, seaside Q2).
2. **The landing: two merges, the install between.** Checked on main f24d0920: the tools are
   links, so once wim reads quire every `wim create`, `update`, `validate` and the pre-commit
   `wim item validate --staged` needs it installed. The package merges alone, then `ppm install
   anfs/quire` on this Mac (undone by `ppm remove anfs/quire`), then wim's switch; the second Mac
   at its next stack apply (another host: yours). Rec: yes, the agent runs the install on this Mac
   under your go on this question.
3. **When `links:` leaves wim's `package.yml`.** seaside Q1 decided it goes, for the schema's
   `x-quire-association`; the storage declarations (files, place, id, fields, the alias rule until
   walnut) stay. a) in hearth: but the store engine never reads Quire (pasture Q3), and its index
   cannot ask wim for the fields before optic's route (padlock Q1 b). b) in seaside's Step A,
   after optic, through that route; until then hearth's test holds every `links:` field declared
   in the schema, and optic makes the two equal. Rec: b.
4. **How `refs` is declared** (seaside did not settle it). `refs` points at any record (an item, a
   unit, a document's path) in any store, so no one `class_name` names its target:
   `x-quire-association: {external: true, polymorphic: true}`, Rails' word for a target whose kind
   comes with the value (the GlobalID's Kind); its entries stay FORMAT 2.11's three forms. Rec: yes.
5. **The name of wim's read of a store's item type** (Q1 d's "a wim read"; asked 2026-12-29 in
   the build). The models read a store's item type through wim (Quire's type passed through now,
   the store's `quire.yml` applied after egret). The grammar (anfs-gptfs) wants a noun that is a
   kind wim keeps, never quire's `type`, so the name adds a kind to wim's `package.yml` (a word
   the kinds register reserves) and a method the SDK generates. a) `wim item-type show [--store]`
   (kind `item-types`, class state; `wim.item_type.show`): the item's document type as this store
   applies it. b) `wim workflow show`: egret's word, but the read gives the fields and the schema
   too, more than a workflow (the glossary's: states and moves). c) a sub-noun, `wim item schema
   show`: "schema" is the consumers' glossary's avoided word. Done: everything else in the Plan;
   the read is the one step left. Rec: a.
6. **The second merge's one regression over 25%** (padlock Q17's gate; asked 2026-12-29). Built
   and tested on branch `hearth` (kernel ebe9c39f, bd1801e3), not merged. On the pinned 3.1 store
   (docs 6833a5d, isolated, best of 7) the pre-commit `wim item validate --staged` on one item
   goes 142 to 251 ms (+77%, +109 ms): the call to `quire type show item --json` (92 ms, a tool's
   start on core's cli.sh) and its jq; nothing else moved past the noise (below). a) merge as
   built: about 0.1 s more on each commit of items, wim validate within the gate, and a
   resident route later (lifeboat, anfs-sujq3); b) hold the merge until wim reads Quire without a
   process per commit (a cache wim may key on nothing of quire's but its command: needs a cheap
   version read from quire first). Done: the build, its tests, the timings, the smoke on the
   branch. To do: the merge, then the sdk's regeneration (Plan step 6). Rec: a.

**Needs the person:** Q5 and Q6 above (the read's name; the second merge's +109 ms on the
pre-commit check); the rest of hearth is built, its first merge landed and quire installed.

**Decided:** (the person, 2026-12-29) Q1 d: the methods' schema comes from wim (`--detail-schema`), and the models read the item type through a wim read once per store at load, cached (Quire's type passed through now, a store's `quire.yml` applied after egret). Q3 b: `links:` leaves wim's `package.yml` in seaside's Step A (anfs-wh6md), after optic; until then hearth's test holds every `links:` field declared in the schema. Q4: `refs` is `x-quire-association: {external: true, polymorphic: true}`. Q2 (the person, 2026-12-29): wim declares `depends: [anfs/quire]` (every tool that owns a kind reads Quire for it; wim is the first consumer, the store engine never reads it); how it lands on this Mac's linked packages is the agent's choice (one merge then `ppm install anfs/quire` at once, or two merges), and the agent runs that install under this go.

## Log

### 2026-12-30

- state: ready → done (claude): landed: kernel 963584c5..220fde7e, sdk a5369f2..09f8c69, quire installed; the ui restarted and measured
- The ui restarted on the landed code (anfs ui restart, 2026-12-30): /anfs/technical/items 15.7 s cold, 0.22 s warm; this item's page 7.0 s cold, 0.11 s warm; no errors in ui.log. The cold times are the ui's other calls (lifeboat's baseline 8.6-16.1 s); keel (anfs-klmu0) takes them down.
- Kernel main a70257de..220fde7e: item-type show typed (schema{} open); the SDK vendored again (sdk@09f8c69) and wim's ui plugin reads fields typed (objective, to_h, generated.by). sdk main a5369f2..09f8c69: export-schema leaves out quire (NOT_EXPORTED, drift_test), fields a Result, wim.item_type.show. sdk 97 runs, model 32: 0 fails (RuboCop's 2 on fake.rb are main's); wim plugin 117 runs, ui suite 413: only main's fails. Smoke on docs c22d618: clean (24 warns as main's, dsm 0 fails, 20 items unchanged). Live ui not restarted: the ui's item pages' timings wait on its next start.
- Merge 2 on kernel main (76502aa8..01a13556, rebased on lifeboat's views, no conflict): --detail-schema, wim reads Quire, wim item-type show (Q5 a, wim.item_type.show). wim's 13 files, rsm's 5, detail, detail-schema, quire's 2 pass; live checks clean (list, show, create --help, item validate --staged, validate, item-type show, dsm validate).
- Q5 a and Q6 a (the person, 2026-12-30, 'yes to all'; said as Q4 and Q5, Q4 being answered already): the type read is wim item-type show (kind item-types, method wim.item_type.show); merge 2 lands as built despite the gate (wim item validate --staged 142 to 251 ms, quire's start).

### 2026-12-29

- Second merge built on branch hearth, not merged (Q6): kernel ebe9c39f (cli.sh --detail-schema, core tests/detail-schema.bats 4/4) and bd1801e3 (wim reads quire type show item: WM_KINDS, WM_STATES, WM_ITEM_FIELDS gone; depends on quire; item show's fields Quire's schema in __schema; tests/quire.bats 5/5). wim's twelve bats files and rsm's five pass (write 13, hooks 1, records 18, names 7, commands 5, features 9, graph 8, cache 3, counts 2, docs 2, index 2, scale 2; rsm 32); registry.bats fails 41-43, 52, 76, 78, 79, the same on main; calls, layering, ownership clean; anfs tool validate wim as main (columns, command-help, claims). Timings, main 4c9eaba3 then the branch, best of 3: pinned on docs 6833a5d (3.1): wim validate 1035/1207, dsm validate 3712/3902, graph 982/1028, wim show 1028/1120, dsm show 729/777, wim list 331/329, dsm search 229/231, store show 98/100, create 5847/6218, update 10475/11109, log create 5815/6140, item validate --staged 153/262 (again, best of 7: 142/251, +77%: quire's start, 92 ms); wim bench 1k show 562/615, list 288/315, list.page 283/290, validate 886/1048; 5k 689/695, 431/438, 331/336, 3162/3260; live reads (ANFS_JOB=hearth for the branch) wim validate 1624/1780, dsm validate 5668/5489, graph 1528/1567, wim show 1646/1728, dsm show 1324/1237, wim list 514/518, dsm search 408/404, store show 132/153. The smoke on the branch, a clone of docs aca682c: create, update, log, wim validate (main's 24 warns), dsm validate (0 fails), the twenty items unchanged, the new item's keys in order: clean. The sdk's step waits on the merge; the type read on Q5.
- ppm install anfs/quire on this Mac (the person's go, Q2): installed 0.52.0, ~/.local/bin/quire and ~/.local/share/anfs/tools/quire linked (ppm also re-recorded anfs/ppm, anfs/core 0.52.0-dev.1 to 0.52.0 and rjayroach/core, links kept); undone by ppm remove anfs/quire. Live checks after it: wim list --json, wim show anfs-vpwr0, wim create --help, wim item validate --staged all exit 0.
- First merge (steps 1-4), kernel 963584c5..4c9eaba3 ff on main: packages/quire (QUIRE.md; item.schema.yml with x-quire-association on unit_id, blocked_by_ids, external_blocked_by, refs; item.yml; quire type show), FORMAT.md 2.3-2.5 as Quire's encoding with external_blocked_by's row, detail.sh's {} map given whole, the system stack lists anfs/quire. Tests: quire data.bats 8/8, type.bats 7/7, core detail.bats 12/12; anfs tool validate, ppm validate, calls, layering, ownership clean (ownership.bats 2, 6, 8, 11 fail on main too). Nothing calls quire yet.
- Amended to seaside (anfs-2ie2u, its Decided lines of 2026-12-29): the schema declares x-quire-association (class_name, inverse_of, name, external) on unit_id, blocked_by_ids, external_blocked_by and refs, epic_id with crag; fields on FORMAT 3.1 (19 + external_blocked_by); links: leaves wim's package.yml in Step A (Q3 b); Q1 rewritten against seaside Q2, Rec d (models read the item type through a wim read; c's direct quire.type.show goes around wim, against pasture Q10, Q14); new Q4 (refs polymorphic); Plan's paths and lines checked on kernel f24d0920, sdk beeb48e; baseline marked the old main's, its 2.6 pin retaken on 3.1; kiv off.
- Q1-Q3 shelved by the person (2026-12-29, tired), to pick up first thing next session, with pasture. Read against seaside (anfs-2ie2u) they were put as: Q1 c for the methods schema, plus quire rpc: true so the models read quire.type.show once at load (seaside Q2: models built from the schema at load); Q2 as written; Q3 the storage declarations stay in wim package.yml, links leave for x-quire-association in Quire schema (seaside Q1, Step A).
- The Rails naming plan filed: acorn (anfs-gzh5w), one naming standard for front matter and dsm's index (FORMAT 3, dsm migrate --to 3). Its Q15 Rec: it lands before hearth, hearth's after: gains it, and item.schema.yml carries the new names from its first version (unit_id, after_ids, created_on, closed_on, aliases, generated_by/_at); the Plan's 23 names of WM_ITEM_FIELDS are read from FORMAT 3.
- Q1-Q3 deferred (kiv) by the person, 2026-12-29: after they explore the quire-orm spike's sandbox by hand
- Plan written in full before code (padlock Q12): six steps (the package; QUIRE.md and FORMAT 2.3-2.5 as its encoding; the schema and the standard type as data; the read command quire type show item; wim through it; wim.item.show's fields from Quire), the bats files by name, landing in two merges, undo, smoke and timings; the baseline on main taken (bench sets, the pinned set at 3c21598, the live reads); Q1-Q3 for the person, needs: person. Found: dsm's bench fails on main (anfs-f6vqn).

### 2026-12-28

- padlock (anfs-60e8g) applied: items only (Q6 a: the questions, references and attachments stay dsm's); one read command, `packages/quire` in kernel, wim and the sdk's generator through it, the ui only through wim (Q7); its undo and smoke (Q16) and timings (Q17) in the standard paragraph; the Plan gains the command's step; the Quire chain line.
