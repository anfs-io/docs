---
type: item
id: anfs-l2a6f
title: "The units' decisions and the glossary's items read through wim, by dsm's declared route"
kind: task
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-1vgw0]
name: island
created_at: "2026-12-28T19:14:07+08:00"
closed_at: "2026-12-30T15:20:39+08:00"
generated: {by: claude-code, at: "2026-12-28T19:13:58+08:00"}
---

# The units' decisions and the glossary's items read through wim, by dsm's declared route

The second of sagebrush's three (padlock, anfs-60e8g, Q12), a follow-up of
[pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md): after bangle
(anfs-1vgw0), between [dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md)'s
phase 1 and phase 2.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

dsm stops reading wim's fields for its documents' commands; it asks wim, by the route optic
builds (padlock Q1 b: dsm reaches a kind's tool by its declaration, as core's git hook runner
does, declared in wim's `meta:`; anfs-akuyt's spec).

- **The units' decisions** (`format/docs.sh:381-391`): read from wim (`wim decision list`), never
  parsed by dsm.
- **The glossary's items** (`format/glossary.sh:200-211`, the vocabulary check choosing items by
  state): the items and their states from wim's commands.
- Each line leaves resin's (anfs-tzel4) allow-list in the same commit.
- The ADRs' statuses and numbering in `docs.sh` are not in padlock Q12's split: they stay dsm's
  until a decisions tool exists (pasture section 7's rounds).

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

**The steps** (written 2026-12-30, job island-build, on kernel main 2d8f7bf4: bangle merged), before
any code (padlock Q12). What dsm still reads of wim's here: the units' `### D<n>.` decisions
(`_doc_decisions`'s units part and its awk, `docs.sh`; only `dsm decision list` calls it, and it
keeps the ADRs alone) and whether a ref `units/<unit>.md#d<n>` is a decision (`_doc_ref_ok`, a grep
of the unit's file: documents' `decision_ids` and the glossary's `Decided:`); the glossary's
vocabulary check choosing items by the state dsm's loader read.

1. **The units' decisions**: `_doc_decisions` keeps the ADRs; its units' parse and
   `_DOC_AWK_DECISIONS` go. A unit decision's ref is checked against wim's: the units kind
   declares `decisions: [decision, list, --json]` (the kinds register's `ANFS_KIND_DECISIONS`),
   asked by bangle's helper (`_fmt_ask`) once per store version, only when a ref is a unit
   decision's; each answer's `ref`. No tool: the unit's file existing is enough. `_DSM_DECISIONS`
   (tests) names a JSON file in its place.
2. **The glossary's items**: the items kind declares `list: [list, --json]` (`ANFS_KIND_LIST`);
   the vocabulary check reads the items wim gives, each `id` and `state`, and leaves out those
   whose state's category is done or dropped (optic's meaning); their files are the store's own
   (`I_FILE`). No tool: every item's file. `_DSM_ITEMS` (tests) in its place.
3. **The allow-list**: island's line (`docs.sh:units:place`) leaves; what `docs.sh` keeps of
   `units/` (a document's place, the ref's form) is retagged sagebrush's (anfs-89xei) if it still
   matches. The ADRs' statuses and numbering stay dsm's (the Spec).

**Bats files**: dsm `docs.bats`, `glossary.bats` (the decision refs through `_DSM_DECISIONS`),
`meaning.bats` or a new `wim-answers.bats` (both answers through a stub wim, once per store version;
no tool), the rest of dsm's; wim `commands.bats`, `features.bats`; core `kinds-cache.bats`;
tests/ownership.sh, store-side.sh, layering.sh, calls.sh; `anfs tool validate` wim, dsm.

**Done when**: dsm parses no unit's decisions (`rg _DOC_AWK_DECISIONS` none) and chooses no item by
a state it read itself; the suites pass or fail only as main does; the live set within 25% of
main's; the smoke on a scratch clone passes; the item closed.

## Log

### 2026-12-30

- state: ready → done (claude): merged in kernel 99f2f2cd
- Merged ff-only to kernel main 99f2f2cd (rebased on 34b6a5d6). Built: the kinds register's decisions= and list=; wim's units declare decision list --json, its items list --json; dsm's units' decision parse (_doc_decisions' units part, its awk) gone, a ref units/<unit>.md#d<n> checked against wim's answer (once per store version, only for such a ref; no tool, the file is enough); the vocabulary check reads the open items wim lists (their states wim's, categories optic's; no tool, every item). FORMAT.md 2.9 [lint: ref] and 2.13 [lint: vocabulary], README. island's allow-list line retagged sagebrush's (the documents' walk and a decision ref's form keep units/ in docs.sh). Tests: dsm asks.bats new (2, the answers against the files), docs.bats and glossary.bats through helper's wim_stub, wim docs.bats (dsm's ref through the real wim); dsm, wim, rsm, quire suites 294 ok; core kinds-cache.bats 9-11 fail on main too; ownership, store-side, layering, calls ok; tool validate wim, dsm as main. Live check: dsm validate 0 fails, vocabulary 256 item files (257 before; none closed), wim validate 0 fails, ui 200. Live set before (bangle's main, docs 83f5e5c5)/after (docs 4bbb6299; load average 8-15 after a spike to 110 from other agents' runs): wim validate 1843/1770 ms, dsm validate 6131/6901 (+13%: wim list --json once per store version, ~0.5-1 s), graph 510/557, wim show 1728/1846, dsm show 1233/1369, wim list 471/549, dsm search 390/427, store show 128/137, agm hook 8963/8919, ui /items warm 60/52, item page warm 45/41. Writes after (load 75): create 3179, update 6424, log 3705, validate --staged 372; smoke ok. wim decision list --json costs 3.3 s here, asked only when a document names a unit decision (none in this store). No restart (no service's code changed).
- Steps written (job island-build, kernel 2d8f7bf4): the units' decisions asked of wim (decisions:, decision list --json), dsm's parse of them gone; the glossary's items and states from wim (list:, list --json); island's allow-list line leaves

### 2026-12-28

- Filed from padlock (anfs-60e8g) Q12: sagebrush (anfs-89xei) split in three; this is the second, the units' decisions and the glossary's items through wim by Q1's route. After bangle; the standard paragraph (Q12, Q16, Q17).
