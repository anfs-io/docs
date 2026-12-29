---
type: item
id: anfs-o3ny7
title: "The store engine's write boundary: wim hands it values, not text (write.sh's writer goes)"
kind: task
state: ready
unit_id: dsm
blocked_by_ids: [anfs-ucbxp]
name: zinc
created_at: "2026-12-28T18:20:32+08:00"
generated: {by: claude-code, at: "2026-12-28T18:20:23+08:00"}
---

# The store engine's write boundary: wim hands it values, not text (write.sh's writer goes)

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), after
egret.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `blocked_by_ids`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

The store engine behind one write boundary, written to as values, not text (pasture Q12, Q18;
river Q17, trowel Q8).

- **Values, not text** (Q18): wim hands the store engine the fields and the body it changed, and
  the engine writes the front matter and the file (its key order, its quoting). wim's `write.sh`
  copy of the front-matter writer (`wim/lib/wim/write.sh:6-17`, the `## Log` built as text too)
  goes; `dsm record update --from -` with a whole file stops being wim's way in.
- **One write boundary** (Q12): every write of a record goes through the engine's record commands,
  so a service (dsmd, an idea, not designed) could take that boundary over later with nothing above
  it changed.
- Quire decides the value, the store engine the bytes (Q5); the engine's enum check knows a value
  is declared, never what it means.
- **A reference is a value** (seaside, anfs-2ie2u, section 7, Q13 and its Decided lines of
  2026-12-29): an external association's entry (`{store_id, record_id}`, `#/$defs/external_ref`,
  in `external_blocked_by` and `refs`) crosses the boundary as a map value, never as text, and the
  engine writes it in FORMAT 2.11's canonical form. The spike found dsm writing such maps as text
  (sdk branch quire-orm, its README's Q13); this closes it. The models read the value as a
  GlobalID and hand back the map: the GlobalID is never written.
- **Its undo and smoke matter most here** (padlock Q16): zinc changes every write, and every merge
  to kernel main is live at once (the tools are links), so a bad one breaks the person's session
  hooks and the build agent's own `wim log create`. The engine places a new key "before
  `generated:`" (`bin/dsm:287`) where wim's `WM_KEY_ORDER` (`write.sh:16`) places it elsewhere, and
  quotes with its own writer: the smoke's twenty items' front matter, diffed before and after, is
  the check, and any difference is named in its log before the merge.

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

### 2026-12-29

- Amended to seaside (anfs-2ie2u, section 7 and Q13, GlobalID decided 2026-12-29): an external association's {store_id, record_id} (external_blocked_by, refs) crosses the write boundary as a map value, written in FORMAT 2.11's canonical form, never text (the spike's finding); the chain line on blocked_by_ids.

### 2026-12-28

- padlock (anfs-60e8g) applied: its undo and smoke (Q16), said where they matter most, since zinc changes every write; the standard paragraph (Q12, Q16, Q17); after egret (bluebell folded in), the Quire chain line.
