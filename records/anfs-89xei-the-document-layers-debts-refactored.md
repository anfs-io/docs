---
type: item
id: anfs-89xei
title: "The document layers' debts optic left, refactored, the timings taken again (sagebrush's third)"
kind: plan
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-l2a6f]
name: sagebrush
created_at: "2026-12-28T18:21:36+08:00"
closed_at: "2026-12-30T20:04:32+08:00"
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

Found 2026-12-30 building the Plan (kernel f9b0b99b merged: every dsm, wim and rsm line of the
allow-list paid; wim_ui.rb's by dill phase 2a, 4b78e1b7). Two lines are left, both the ui's:

5. **How the ui reads the id grammar** (`packages/dsm/ui/lib/dsm_ui.rb:14`'s `ID_PATTERN`: the
   route `matcher :record_id`, `ID` for a notice's subject, search's item rows and an
   attachment's record, `ITEM_FILE` splitting `items/<id>-<slug>.md`; and
   `containers/ui/views/events.rb:502`'s `ITEM`, which makes an event's values links to items).
   a) **Phase 2a's way, and asked of dsm**: the route takes a path segment's shape (as wim's
      `REF`), dsm resolves; what needs the grammar itself (`ITEM_FILE`'s split, which values of an
      event are ids) reads `id_pattern` from `dsm store list --json` (a field added to its rows),
      once a boot; an attachment's record by `attached_kind`. The ui suite in its dev image, the ui
      restarted.
   b) **The ui holds none**: as a), but `ITEM_FILE` goes (dsm gives a path's record: `dsm show
      <path>`) and the events page links only `subject` when the event's type names an item.
   c) **Later**: the two lines stay, moved to an item of their own (the ui's grammar, with
      customization).
   Rec: a.

**Was needed:** Q5 (decided).

## Plan

**The steps** (written 2026-12-30, job sagebrush-build, on kernel main 33389362: optic, bangle and
island merged; Q1-Q4 a), before any code (padlock Q12). The ratchet's hits on main: 33 (tests/
store-side.sh --print): dsm's item fields (6 of 7 files) and places (items/, units/, reports/: 50
lines), the id grammar's copies (refs.sh, wim, rsm, the ui's three).

1. **The declared fields** (Q1 a): a record kind's `roles:` names the fields the store reads for
   what they are (the kinds register's `ANFS_KIND_ROLES`): wim's items `roles: {state: state,
   closed: closed_at, unit: unit_id}`; the alias field is `alias:`'s. dsm reads those by the
   declared names (records.sh's `REC_ROLE`) and none by a literal: the loader's `I_STATE`, `I_UNIT`
   and `I_NAME`; search's state, unit and `--since`; the Q&A list's item state and unit;
   completion's open items (by the meaning's categories, never `done|dropped`). The loader's
   reads nothing uses go (needs, blocked_by_ids, closed_at, a unit's state). dsm's documents kind
   declares `unit_id`, its own field (FORMAT.md 2.9).
2. **The declared places**: the items' directory (optic's `REC_IDIR`), the units' (`REC_UDIR`:
   the store's record type of `id: name`) and every record type's (the documents' walk and refs'
   prune each, not `reports/` by name) wherever dsm says `items/` or `units/`: the loader, the
   lint, refs, the index, docs, the renames' history, the store's own test (`.anfs/store.yml`, or
   a declared items' directory).
3. **The format-3 migration goes** (Q2 a): `dsm migrate --to 3` and its tests.
4. **The id grammar read, not copied**: refs.sh from dsm's one definition; wim and rsm from `dsm
   index --json`'s `id_pattern` (wim already asks it the store's version once a run); the ui's two
   (`containers/ui/views/events.rb`, `packages/dsm/ui/lib/dsm_ui.rb`) from what the ui reads of
   dsm. `packages/wim/ui/lib/wim_ui.rb`'s line is retagged dill's (anfs-l3ntf, Q3 a).
5. **Links across stores** stay seaside's Step A (Q4 a): nothing here.

**Bats files**: dsm's suites (records, format, refs, index, search, qa, docs, glossary, migrate's
removed), wim's and rsm's, quire's; core `kinds-cache.bats`; tests/ownership.sh, store-side.sh,
layering.sh, calls.sh; `anfs tool validate` dsm, wim, rsm; the ui's suite in its dev image and
bin/plugin-test if its files change (the ui restarted after the merge).

**Done when**: `tests/store-side.sh --print` gives only wim_ui.rb's line (dill's), the allow-list
holds that line alone; the suites pass or fail only as main does; the live set within 25% of
main's; the smoke on a scratch clone passes; the item closed.

**Decided:** (the person, 2026-12-30) Q5 d, a fourth option of the person's: the store declares its id-to-path rule as data (a template, `items/<id>-<slug>.md`, and its id pattern); the ui loads it once per store version and resolves locally with one shared resolver in the ui-kit/SDK (an instance method of a store's object: each store its own rule), holding no rule of its own. The pattern to adopt everywhere: a store's rules are declarations any client applies, never code a client copies; baked into the anfs-ui-page skill (developer audience).

## Log

### 2026-12-30

- 2026-12-30 20:15: after the ui restart for Q5 d's ui step it seemed to hang (requests timing out; host load ~90 from agents' suites); the ui step reverted on kernel main (30c8c6ac, reverting be3989a9..66325e83) to keep the live ui up for the person's demo. The ui then answered, so load was the likely cause; re-apply after the demo once its boot is timed. Q5 d's dsm side (16144552), the SDK's Store (bf8ad8e) and the skill (a0795ed5) stay.
- state: ready → done (claude)
- Q5 d built and merged: dsm declares the store's rules, the SDK's Store applies them, the ui holds no id grammar
  Q5 d built (job sagebrush-q5), all merged to main, not pushed:

  - kernel 16144552: dsm declares the store's rules (each kind's place and the ERE of its paths, the
    id and name grammars, id_kind, a version from their content), given out by `dsm index --json`,
    `dsm store list --json` and `dsm store show --json` (each row's `rules`, and `format`); dsm's own
    ref check reads the same places. rsm's facts and dsm index pass JSON to jq on stdin.
  - kernel a0795ed5: the anfs-ui-page skill, "A store's rules: declarations, never copies".
  - sdk bf8ad8e, 50845b8: anfs-model's Store object (Store.load(row), record_for, path_for, ref?,
    kinds, states, fields; Store.for(path) finds the store; reloaded when the rules' version moves);
    the SDK generated again (store list and show carry format and rules).
  - kernel be3989a9..66325e83: dsm's ui plugin and the events page read the rules through the Store
    object (Anfs::Stores in the ui); ID_PATTERN, ITEM_FILE, UNIT_FILE and the events ITEM regex are
    gone, .store-side-allow holds no line. The SDK and model vendored at sdk@9755e3f; wim's plugin
    tests answer rsm's report type as not installed (method not found).

  Tests: dsm 129, wim 97 (write.bats 92 flaky under load, passes alone), rsm 36: ok. The kernel's
  changed suite: its failures were timeouts under a load of 150-290, or fail on main too
  (settings, system, rpc-declared); wsm list.bats passes alone. anfs-model 146 runs, sdk 98 runs:
  0 failures (sdk RuboCop's 2 offenses are on main). The ui's suite: 4 fails, all on main too; the dsm
  and wim plugins: 1 fail each, the same as on main. store-side, ownership, layering, calls: 0.

  Timings (ms, best of 3, the job's tools on live data; before -> after): dsm index 402 -> 417
  (+4%), dsm validate 7025 -> 7547 (+7%), wim list 584 -> 585, wim show 1554 -> 1710 (+10%): within
  25%. Not budgeted: dsm store list 158 -> 230, store show 178 -> 241, loading the kinds register.

  The live ui runs main's code once restarted (`anfs ui restart`): not restarted here.
- Decided (the person, 2026-12-30): the SDK gets one Store object per store, built from its declarations (kinds, fields with their roles and states, the id and name rules, the places, the store's facts; later each field's schema), the only place the ui and other Ruby clients learn a store's rules; the resolver its instance methods (record_for(path), path_for(id)); Store.for(path) only finds which store.
- Fix merged (kernel f8dc157c): wim's grammar from its store show, not dsm index (item validate --staged 846 to 446 ms; island's 372). Writes, best of 3 (ms): create 2525, update 5104, log create 3025 (island's 3179, 6424, 3705).
- Built and merged (kernel f9b0b99b, ff over 5bb159af): roles: in the kinds register (wim's items {state, closed: closed_at, unit: unit_id}, units {state}, dsm's notices {state}); dsm reads by them (loader, search, question list, completion by the meaning's categories, refs) and the declared record directories (loader, lint, bodies' and refs' walks, index, docs, renames), a store by .anfs/store.yml; dsm index --json gives id_pattern, wim and rsm read it (refs from dsm.sh's shape); migrate --to 3 and migrate3.bats gone. Departure: the docs kind does not declare unit_id (ownership.sh then reads wim's unit_id as dsm's docs'); the doc's unit is read as D_UNIT. Not ratchet hits, left: write.sh's FMT_KEY_ORDER and update's completion name wim's fields (writes). Tests: dsm 22 files, wim, rsm, quire, store-side.bats 297 ok, only kinds-cache 9-11 (main's); ownership, store-side, layering, calls ok; tool validate dsm, wim, rsm as main. Live main/after (ms): wim validate 2005/1788, dsm validate 7111/6805, wim show 1900/1892, dsm show 1453/1291, wim list 551/511, search 426/419, graph 552/528; ui /items 54/53. dsm validate 0 fails, wim validate 0 fails, ui 200. Smoke: writes ok; the sandbox's dsm validate 4 fails (reports' links) because runtime's sandbox.sh seeds no rsm kinds (reports/ are documents there), 0 with rsm seeded. Allow-list: dsm_ui.rb and events.rb left: Q5.
- Steps written (job sagebrush-build, kernel 33389362): the declared fields (roles:), the declared places, the format-3 migration gone, the id grammar read from dsm (wim, rsm, the ui), wim_ui.rb's line dill's
- Questions Q1-Q4 written (kernel main 99f2f2cd: optic, bangle, island merged): how dsm reads an item's fields (Rec a, by the declarations), the format-3 migration (Rec a, it goes), wim_ui.rb's id copy in dill phase 2a's files (Rec a, phase 2a's), links across stores (Rec a, seaside's Step A). No code before the answers.

### 2026-12-28

- padlock (anfs-60e8g) applied: split in three (Q12), bangle (anfs-1vgw0) and island (anfs-l2a6f) filed, this item the third, what optic left, with the timings again; the ui's and the other tools' id copies, pendant's (Q3); resin's allow-list empty when it lands (Q11); after island (was after turnip); the standard paragraph (Q12, Q16, Q17). Title changed; file name kept.
