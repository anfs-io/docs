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

## Log

### 2026-12-28

- padlock (anfs-60e8g) applied: split in three (Q12), bangle (anfs-1vgw0) and island (anfs-l2a6f) filed, this item the third, what optic left, with the timings again; the ui's and the other tools' id copies, pendant's (Q3); resin's allow-list empty when it lands (Q11); after island (was after turnip); the standard paragraph (Q12, Q16, Q17). Title changed; file name kept.
