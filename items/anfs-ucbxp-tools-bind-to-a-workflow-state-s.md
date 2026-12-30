---
type: item
id: anfs-ucbxp
title: "A store's workflow in quire.yml: tools bind to a state's category, never its name"
kind: plan
state: ready
unit_id: dsm
blocked_by_ids: [anfs-tzel4, anfs-wzp7s]
name: egret
needs: person
created_at: "2026-12-28T18:20:15+08:00"
generated: {by: claude-code, at: "2026-12-28T18:20:06+08:00"}
---

# A store's workflow in quire.yml: tools bind to a state's category, never its name

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), after
walnut and resin. bluebell (anfs-cjpp8), `quire.yml`'s overrides, is folded in here and dropped:
one job (padlock Q8), since bluebell's check (every state in a category) is egret's data.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `blocked_by_ids`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

A document store's own workflow over Quire's categories, in a file of its own, and tools that bind
to a state's **category**, never its name (pasture Q5, Q6 a, Q7, venture Q29; the words workflow
and category, Q8).

- **The file** (pasture Q6 a, from bluebell): `quire.yml` in each document store, read by Quire's
  readers (wim, for items), never by the store engine; `store.yml` stays the engine's (its prefix,
  its layout). The engine's plain enum check is given the values by the tool.
- **What it overrides** (Q5, Q7): the document store's own state names, each mapped to one of
  Quire's categories, their order and the moves allowed between them; its tag vocabulary (a
  misspelt tag caught); the aliases' word list (Q13's note; walnut, anfs-wzp7s, uses the default
  until this lands). No item kind of a store's own until a store asks for one (padlock Q13).
- **The categories**: every state a document store declares (Quire's defaults, or its
  `quire.yml`'s) is in one of a closed set Quire defines: `open`, `active`, `done`, `dropped`. What
  the tools do keys off the category: what can start, what is blocked, a unit's derived progress,
  `closed:`. The alias rule is walnut's, landed before this: closing releases no alias.
- **Active** (padlock Q9): an item is active when its state's category is `active` or git shows
  work on it (a commit with its trailer); merged stays git's alone. The clash of the word (the
  category and the progress) goes to the domain-modeling session.
- **Associations stay Quire's** (seaside, anfs-2ie2u, section 7 and its Q1 of 2026-12-29): a
  store's `quire.yml` may not redeclare a field's `x-quire-association` (its target, its inverse,
  whether it is external) nor add one; references are declared once, in Quire's schema.
- **The moves** are this item's `quire.yml` data for now; leapfrog (anfs-ntfog, after cloud)
  declares the state graph in Quire's schema (`x-quire-states`) and the models' AASM interface
  from it. Whether a store's `quire.yml` may then override that graph, and in what shape, is not
  settled (leapfrog names no override).
- **Checked** (pasture section 6): `quire.yml` against Quire's schema (every state in a category,
  moves naming real states, no association redeclared), every item against the result, by `wim
  validate`.
- **What it reverses** (Q6 a, from bluebell): venture Q35's wording, in the consumers' glossary
  under document type ("declared in its `store.yml`"), rewritten in this item's commit to say
  `quire.yml`; venture Q28 and Q32 (a document store's valid values in its `store.yml`); and concert
  (anfs-860hm) Q9 (a child document store's `store.yml` holding its values).
- **Written fresh on main** (padlock Q10): the states, their categories, the moves and their
  checks, and nothing else. The spike (job venture-workflow, kernel 0e57b93e, never merged, 70
  commits behind) is read for those only; its transition guards (`by: person`, packaged guards),
  move hooks (`lib/wim/hooks/`), its `store.yml` inside `items/`, its lint skip in dsm's
  `format.sh` and its `write.sh` lines (zinc's) are left out. Guards and hooks are an item of their
  own if wanted. The venture-workflow job is removed after this merges (padlock Q10); its branch
  holds unmerged work, so that removal is handed back for the person's go.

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

## Questions

Found 2026-12-30 writing this item's Plan (kernel main 22c886cf, walnut beside it): the spec says
what `quire.yml` overrides, not its shape, the moves' shape, or how the engine gets the store's
values. Today the ui already binds to categories through wim's type read (`packages/wim/ui/lib/
workflow.rb`), so a store's states reach it once wim's read is the store's; its other state names
are the ui's own (dill's phase 2a).

1. **The file's shape.** `quire.yml` at the store's root, one key per document type it overrides,
   its lists those of the type's file (`item.yml`): `item: {states: [{name, category}],
   default_state, moves, tags}`, and `words:` at the top (a file of the store's, one word a line, in
   place of core's list). No `kinds:` (padlock Q13); QUIRE.md's "its kinds" corrected to say so.
   Rec: yes.
2. **The moves.** `moves: {<state>: [<state>...]}`, the states each may move to; no `moves:`, any
   move (Quire 1's). Given, a move not listed is refused by `wim update` (64, naming the moves
   allowed), and `wim validate` fails a move naming no state. Done stays refused while the item's
   commits are unmerged (wim's rule of the done category, not a move). Rec: yes.
3. **The engine's enum check** (pasture Q5's "may check", Q6 a's "given the values by the tool"):
   dsm checks no item value today, and its reads of `state` are optic's (anfs-akuyt) debts. Not
   built here: wim checks the state on write and in validate against the store's values; the
   engine's check comes when a tool needs the engine to hold it. Rec: yes.
4. **The words reach the engine.** dsm gives a name and never reads `quire.yml`, so wim hands it the
   store's list: `dsm record create|update --words <file>` (the engine draws from it and checks none
   is had, as now). Against: wim choosing the word and passing `--name` (the engine's giving then
   in two places). Rec: `--words`.
5. **The tag vocabulary.** A store's `tags:` replaces the type's list (`area/<x>`: any `<x>`); with
   it declared, a tag matching none is a `wim validate` warning (a misspelling caught); with none,
   nothing (Quire's list stays open: pasture section 7). Rec: yes.

**Decided:** (the person, 2026-12-30, "y all") Q1: `quire.yml` at the store's root, one key per document type it overrides (`item: {states: [{name, category}], default_state, moves, tags}`), `words:` a file of the store's in place of core's list, no `kinds:` (QUIRE.md corrected); Q2: `moves: {<state>: [<state>...]}`, none declared any move, declared a move not listed refused by `wim update` (64, naming the allowed) and a move naming no state failed by `wim validate`, done refused while commits are unmerged; Q3: no engine enum check now, wim checks states on write and in validate; Q4: `dsm record create|update --words <file>`; Q5: a store's `tags:` replaces the type's list, an unknown tag a `wim validate` warning when declared, open when not.

The venture-workflow job and branch are removed (the person, 2026-12-30: "can go whenever"); its one commit, the spike of workflows by category, is kept as the kernel tag `venture-workflow-archive` (0e57b93e).

6. **The store engine's view of the categories** (found 2026-12-30 starting the Plan). The ui reads
   items through dsmd's `dsm.record.list {view: "wim"}` (the model gateway), which runs wim's
   `views.sql` over the index with no wim process before it; the view decides `open`, blocked,
   depth, unblocks and a unit's open and done counts from the state's name (`NOT IN ('done',
   'dropped')`). With a store's own states it needs their categories, and the engine never reads
   `quire.yml` (pasture Q6 a). `closed_at` cannot stand in: 145 closed items here have none, and the
   cnfs and rws stores are theirs to change.
   a) **A view's params**: a declared view names the params it needs (wim's: `categories`, each
      state's), the caller passes them (`dsm record list --view wim --param categories=<json>`;
      `dsm.record.list {view:, params:}`: the ui from the wim item-type read it already makes, wim
      from its own type), the engine puts them in `temp.dsm_params` as opaque text and refuses a
      read that lacks one. Reverses nothing; keel's view contract (anfs-klmu0) gains params, dsmd
      (runtime) the same.
   b) **The engine keeps `quire.yml`'s bytes**: indexed as JSON (as it encodes front matter), the
      view reads it; Quire's default states then copied into `views.sql` for a store with none.
      Against: Q6 a's "never by the store engine" bent, and a copy of Quire's data in wim.
   c) **Not now**: the view keeps Quire's names, so a store's own states are right in the CLI but
      wrong in the ui's lists until a later item. Against: a store's workflow half-applied.
   Rec: a.

**Decided:** (the person, 2026-12-30) Q6 c: not now. egret builds Q1-Q5 (the store's workflow in `quire.yml`, wim's checks on write and in validate, `--words`, tags); dsmd's view keeps Quire's state names, so a store's own states are right in the CLI and not yet in the ui's lists. The view learning the categories is anfs-fk6i1, tagged customization: after the rest of the functionality, before opening night.

## Log

### 2026-12-29

- Amended to seaside (anfs-2ie2u, section 7 and Q1 decided 2026-12-29): a store's quire.yml may not redeclare or add a field's x-quire-association, checked by wim validate; the moves noted beside leapfrog (anfs-ntfog, x-quire-states in Quire's schema), whether quire.yml overrides that graph left open; the chain line on blocked_by_ids.

### 2026-12-28

- padlock (anfs-60e8g) applied: bluebell (anfs-cjpp8) folded in and dropped, one job (Q8); written fresh on main, states, categories, moves and their checks, no guards or hooks (Q10); active by category or by git (Q9); no item kind of a store's own (Q13); after walnut and resin (was after bluebell); the standard paragraph (Q12, Q16, Q17). Title changed to say quire.yml; file name kept.
