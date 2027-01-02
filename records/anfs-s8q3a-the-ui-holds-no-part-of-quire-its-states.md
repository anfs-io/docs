---
type: item
id: anfs-s8q3a
title: "The ui holds no part of Quire: its states, priorities and file pattern from wim's commands"
kind: task
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-vpwr0]
name: turnip
created_at: "2026-12-28T18:21:20+08:00"
closed_at: "2026-12-30T08:33:26+08:00"
generated: {by: claude-code, at: "2026-12-28T18:21:12+08:00"}
---

# The ui holds no part of Quire: its states, priorities and file pattern from wim's commands

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), right
after hearth (padlock Q13), beside walnut. It belongs in
[dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md)'s phase 1, the plumbing.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

A client holds no part of Quire (pasture Q14): the ui's states, priorities and the item file
pattern come from wim's commands, so a document store's own workflow (Q7) reaches the ui unchanged.

- **What goes** (pasture section 3): the states and priorities as constants (`wim/ui/lib/wim_ui.rb:12-13`,
  `filters.rb:21`, `views/items.rb:262`, `:292`, `plugin.rb:193`) and the store engine's encoding
  held by a client (`wim_ui.rb:19`, `ITEM_FILE`): hearth's data, given out by a wim command.
- **Not here: the id pattern** (`wim_ui.rb:15`): pendant (anfs-9dfza) is dropped (padlock Q3);
  the grammar's one definition is the store engine's, given out by `dsm store show --json` from
  optic, and the ui's copies of it move in sagebrush's third (anfs-89xei).
- **The command first** (the space's rule): what the ui needs that wim's commands do not give is a
  command (or a `--json` key) of wim's, tested, before the ui uses it.
- **Proven** as dill's Plan says (padlock Q5 as amended): the ui's suite in the dev image, a job's
  own ui on its own port.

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

Built in dill's phase 1 (job dill-1), step 5 of its Plan (anfs-l3ntf, "Phase 1: the build",
written and logged 2026-12-30 before any code): Merge C, kernel's wim ui plugin.

- `lib/workflow.rb`, `WimUi::Workflow`: a store's states, its closed ones (a state whose category
  is done or dropped: egret's rule, a category never a name) and its priorities (the priority
  field's enum, else its range) read from its item type's schema (`wim.item_type.show`, which the
  models read once per store: `WimUi::Models.build` learns it, `Workflow.read!` reads the page's
  stores first), kept by repo; the pages ask across the stores read.
- `wim_ui.rb`'s STATES, PRIORITIES, CLOSED and ITEM_FILE go; `filters.rb` (the state and
  priority facets' choices, the closed items hidden), `views/items.rb` (the state and priority
  menus), `views/items_list.rb`, `plugin.rb`'s two writes (a state or a priority of the store's
  only), `graph.rb`, `space.rb` and `waiting` take the store's.
- Not here: the board's columns and the list's groups (`COLUMNS`, `GROUP_ORDER`, the state icons)
  still name states, as the views lay them out (phase 2's board); the id pattern (sagebrush's
  third, anfs-89xei).
- Tests: `packages/wim/ui/test/items_test.rb`'s `WimWorkflowTest` (a fixture item type with a
  state of its own, `shipped` its done, `done` open, priorities 1 to 3: the menus offer its
  states and priorities, its closed one hidden and `done` listed; a write of a state or priority
  the type lacks refused); the plugin's suite (`bin/plugin-test packages/wim/ui`) and RuboCop.
  Undo: a `git revert` of Merge C on kernel main, `anfs ui restart`.

## Log

### 2026-12-30

- state: ready → done (claude)
- Built and merged (kernel 33c4efe4, job dill-1, dill's phase 1 step 5): WimUi::Workflow reads each store's states, closed states and priorities from its item type; STATES, PRIORITIES, CLOSED and ITEM_FILE gone; the board's columns and the list's groups still name states (phase 2's board)

### 2026-12-28

- padlock (anfs-60e8g) applied: after hearth only (Q13; was after walnut); its id-pattern line moved to sagebrush's third, pendant dropped (Q3); proven as dill's Plan says (Q5 amended); the standard paragraph (Q12, Q16, Q17).
