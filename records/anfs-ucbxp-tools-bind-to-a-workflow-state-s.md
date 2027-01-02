---
type: item
id: anfs-ucbxp
title: "A store's workflow in quire.yml: tools bind to a state's category, never its name"
kind: plan
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-tzel4, anfs-wzp7s]
name: egret
created_at: "2026-12-28T18:20:15+08:00"
closed_at: "2026-12-30T11:12:08+08:00"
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

## Plan

Written 2026-12-30 (job egret-build, on kernel main 3198c094: resin and walnut merged), before any
code (padlock Q12); Q1-Q6 decided.

1. **Quire** (`packages/quire`): QUIRE.md says the store's `quire.yml` (Q1: at the store's root,
   `item: {states, default_state, moves, tags}`, `words:`; no `kinds:`, "its kinds" corrected), the
   moves (Q2) and the tags (Q5). `item.yml` unchanged (no `moves:`: any move).
2. **wim reads it** (`_wim_quire`, wim.sh): Quire's type, then the store's `quire.yml` over it
   (`$WM_SRC/quire.yml`; the store resolved when not yet), its problems kept for validate; the
   type's JSON gains `moves` ({} any) and is the store's, so `wim item-type show` (and the ui's
   type read, `packages/wim/ui/lib/workflow.rb`, unchanged) gives the store's states.
3. **Bound to the category, never the name**, in wim: an item open or closed (`_wim_active`, the
   load's jq, graph.sh's awk and its done-but-blocked rule), list's order by state, a unit's open
   and done counts, the deferred tag (a state of the open category), the catalog's done mark and
   the unmerged rule (the done category), `closed_at` written on entering the done or dropped
   category and taken out on leaving, a new item's state (`default_state`; promote's too), the
   empty `name:` (walnut's) for an open item. What can start (`--unblocked`, graph's next, stats'
   ready now) is the store's last open state in its order (Quire's: ready).
4. **The views** (views.sql): `temp.wim_cat` (each store's states and categories) when wim
   fills it, else Quire's names (Q6 c: dsmd's view, and so the ui's lists, keep them until rocket,
   anfs-fk6i1). wim fills it only for a store whose rows carry a state Quire's names lack: the list,
   show and graph reads say so (`%` rows, as `?` says an unresolved entry) and are read again with
   it, so a store on Quire's states costs nothing more.
5. **The moves** (Q2): `wim update <id> state=` refuses a move `moves:` does not list (64, naming
   the moves allowed); none declared, any move; done still refused while commits are unmerged.
6. **The words** (Q4): `dsm record create|update --words <file>` (the engine draws from that list,
   checks none is had); wim passes the store's `words:` file when it has one.
7. **validate** (wim's, the item kind's rules, `quire` rows): `quire.yml` parses; under `item:`
   only states, default_state, moves, tags (no field and so no association redeclared, seaside);
   each state a name and one of the four categories, names unique; default_state one of them;
   moves naming states only; the words file there, its words of a-z; every item's state one of the
   store's; a tag matching none of a declared `tags:` a warning (Q5), none declared nothing.
8. **The words of the docs**: the consumers' glossary's document type says `quire.yml`; FORMAT.md's
   items section (states, closed_at) names categories; wim's help (state's values, --unblocked).

Known until optic (anfs-akuyt): dsm's own reads of `state` (its active-item-has-no-name warning,
search's and refs' closed states) keep Quire's names, so a store's own closed state warns there.

Tests: `packages/wim/tests/workflow.bats` (new: a store with its own states, moves, tags and words:
validate's rows for a good and a bad file, create's default, a move refused and allowed, closed_at
on a done-category state, a blocked item unblocked by one, `--unblocked`, the unit's counts, list's
order, `item-type show --json`, the tag warning, the words given); `packages/dsm/tests/
store-records.bats` (`--words`); then wim's, dsm's and quire's suites; `tests/ownership.sh`,
`store-side.sh`, `layering.sh`, `calls.sh`; `anfs tool validate` wim, dsm, quire.

Undo: `git revert` of its commit on kernel main; this store has no `quire.yml`, so nothing of the
store changes.

Smoke and timings: the live set on main and then the branch (ANFS_JOB), the bench sets, the smoke
on a scratch clone after the merge; a live read over 25% slower stops the merge.

Done when: merged ff-only; the tests pass but main's own fails; the smoke; the timings logged;
this item done.

## Log

### 2026-12-30

- state: ready → done (claude): merged in kernel 942e4b9e
- Merged ff-only to kernel main 942e4b9e. Tests: wim, dsm, quire suites 240 ok, 0 fail (workflow.bats new, 8; quire.bats's pass-through case gains moves {}); dsmd's package (runtime, CGO_ENABLED=0, a store copy, egret's views.sql) ok, the view equal on 1127 rows; ownership, store-side, layering, calls ok; tool validate wim, dsm, quire: main's own fails only. Timings main/branch (ANFS_JOB, docs a853b90c): wim validate 1654/1825 ms, dsm validate 5760/5851, graph 494/586, wim show 1713/1773, dsm show 1218/1270, wim list 459/508, dsm search 383/396, store show 121/142, agm hook 8141/8159; bench 5k wim validate 2960/2733, dsm validate 9912/9555; after the merge, writes on the scratch clone create 2192, update 4746, log 2742, item validate --staged 280; smoke ok (both validates 0 fails, the twenty unchanged). This store has no quire.yml: nothing of it changed. Known till optic: dsm's own reads of state; till rocket (anfs-fk6i1): dsmd's view, wim count's waiting and another store's item in blocked_by_ids keep Quire's names. No restart (no service's code changed).
- Plan written (job egret-build, kernel 3198c094): quire.yml read by wim over Quire's type; wim bound to categories; the views' temp.wim_cat filled only for a store with states Quire lacks (dsmd's view keeps Quire's names: Q6 c, rocket anfs-fk6i1); the moves refused by update; dsm --words; validate's quire rows; tests, undo, smoke and timings in the Plan

### 2026-12-29

- Amended to seaside (anfs-2ie2u, section 7 and Q1 decided 2026-12-29): a store's quire.yml may not redeclare or add a field's x-quire-association, checked by wim validate; the moves noted beside leapfrog (anfs-ntfog, x-quire-states in Quire's schema), whether quire.yml overrides that graph left open; the chain line on blocked_by_ids.

### 2026-12-28

- padlock (anfs-60e8g) applied: bluebell (anfs-cjpp8) folded in and dropped, one job (Q8); written fresh on main, states, categories, moves and their checks, no guards or hooks (Q10); active by category or by git (Q9); no item kind of a store's own (Q13); after walnut and resin (was after bluebell); the standard paragraph (Q12, Q16, Q17). Title changed to say quire.yml; file name kept.
