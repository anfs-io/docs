---
type: item
id: anfs-89xei
title: "The document layers' debts optic left, refactored, the timings taken again (sagebrush's third)"
kind: plan
state: ready
unit_id: dsm
blocked_by_ids: [anfs-l2a6f]
name: sagebrush
created_at: "2026-12-28T18:21:36+08:00"
needs: person
generated: {by: claude-code, at: "2026-12-28T18:21:28+08:00"}
---

# The document layers' debts optic left, refactored, the timings taken again (sagebrush's third)

The third and last of sagebrush's three (padlock, anfs-60e8g, Q12: this item split in three, each
its own job: bangle, anfs-1vgw0, the feature catalog parsed once; island, anfs-l2a6f, the units'
decisions and the glossary's items through wim; this one, what optic left). A follow-up of
[pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md): after island,
before [dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md)'s phase 2 starts.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

Today's breaks of the document layers are debts, refactored in their own items (pasture Q15: the
person, "fix stuff that's clearly broken instead of waiting for later"), never copied as a pattern
meanwhile (Q10). This one takes what optic (anfs-akuyt) and the two before it leave:

- **The store engine holding Quire's meaning** (pasture section 3), as far as optic left it (its
  log says which): the loader's second parse of items in `_fmt_load`, the alias rule and "active",
  a notice's state from its items' `state` (`format/notice.sh:91`); and any reader still going to
  files.
- **The id grammar's other copies** (padlock Q3, from pendant, anfs-9dfza, dropped): with the one
  definition the store engine's, given out by `dsm store show --json` (optic), the copies outside
  dsm read it: wim's (`wim.sh:26-27`, `lint.sh:363`), rsm's (`report.sh:628`, `:630`,
  `facts.sh:252`) and the ui's (`containers/ui/views/events.rb:502`, `wim_ui.rb:15`, turnip's
  line, `dsm_ui.rb:14`, `paths.rb:47`, `docs.rb:48`).
- **The timings taken again** (Q15, Q27): the same measures as on main before, reported beside
  pasture's first ones.
- Done, the ratchet (resin, anfs-tzel4) has an empty allow-list (Q16, padlock Q11); then dill's
  phase 2a starts.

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

Found 2026-12-30 writing this item's Plan (kernel main 2d8f7bf4 with bangle, island beside it):
the allow-list keeps 33 lines after island, across dsm (its loader's item fields, the index's
places, search, the Q&A list, completion, refs, migrate), wim, rsm and the ui. Four of them need
the person before any code.

1. **How dsm reads an item's fields** (`_fmt_load`'s `I_STATE`, `I_NAME` and the alias rule,
   `I_NEEDS`, `I_CLOSED`, `I_BLOCKED_BY`, `I_UNIT`; search's, the Q&A list's and completion's).
   a) **By the declarations**: the kinds register already says which fields the engine keeps
      (`fields: [state, needs, closed_at]`, `alias: {fields: [name]}`, `links: [unit_id,
      blocked_by_ids]`); dsm reads those, by the declared names, as bytes (the index has them), and
      their meaning stays wim's (optic's categories). No field named in dsm's code; one parse, the
      index's. Reverses nothing.
   b) **Asked of wim**: every reader takes `wim list --json` (island's `list:`), about 0.5-1 s
      once per store version; dsm keeps no item field. Against: the alias lookup and completion
      then wait on wim.
   c) **The rules move to wim**: the alias rule ([lint: name]), "an active item has a name",
      search's and the Q&A list's item columns become wim's commands. Against: dsm's `show`,
      `search` and `question list` lose what they print today.
   Rec: a.
2. **The format-3 migration** (`migrate.sh`'s read of `items/`'s history of `state:` for
   `closed_at`, `dsm migrate --to 3`): every store here is at 3.1 (anfs, cnfs, roteoh, rws).
   a) **It goes** with its tests (nothing in production: no store left to migrate).
   b) **It stays**, reading the declared place and optic's closed states.
   Rec: a.
3. **wim's ui plugin's copy of the id grammar** (`packages/wim/ui/lib/wim_ui.rb:15`, the routes'
   `ID_PATTERN`) is in dill's phase 2a's files, built now by another agent (job dill-phase-2a; the
   Spec has sagebrush before phase 2 starts).
   a) **Phase 2a's**: sagebrush lands the rest; that line is retagged to dill (anfs-l3ntf) and the
      allow-list is empty when phase 2a merges.
   b) **Sagebrush waits** for phase 2a's merge, then takes every line.
   c) **Sagebrush takes it now**, phase 2a rebasing over it.
   Rec: a.
4. **Links across stores** (optic left them): `record_links` has no `store_id`, and `dsm show`'s
   refs and backlinks and dsmd's view (runtime `go/internal/dsmd/reads.go:161`) read its
   `target_id`; an external reference is still a string in `blocked_by_ids`.
   a) **Seaside's Step A's**: they go with the external field's split (wim's references), not here.
   b) **Here**: `record_links.store_id`, `dsm show` and dsmd's reader together (runtime too, dsmd
      restarted).
   Rec: a.

**Decided:** (the person, 2026-12-30) Q1 a (dsm reads the declared fields, their meaning wim's), Q2 a (the format-3 migration goes), Q3 a (wim_ui.rb's id pattern is dill phase 2a's), Q4 a (links across stores go to seaside's Step A).

## Log

### 2026-12-30

- Questions Q1-Q4 written (kernel main 99f2f2cd: optic, bangle, island merged): how dsm reads an item's fields (Rec a, by the declarations), the format-3 migration (Rec a, it goes), wim_ui.rb's id copy in dill phase 2a's files (Rec a, phase 2a's), links across stores (Rec a, seaside's Step A). No code before the answers.

### 2026-12-28

- padlock (anfs-60e8g) applied: split in three (Q12), bangle (anfs-1vgw0) and island (anfs-l2a6f) filed, this item the third, what optic left, with the timings again; the ui's and the other tools' id copies, pendant's (Q3); resin's allow-list empty when it lands (Q11); after island (was after turnip); the standard paragraph (Q12, Q16, Q17). Title changed; file name kept.
