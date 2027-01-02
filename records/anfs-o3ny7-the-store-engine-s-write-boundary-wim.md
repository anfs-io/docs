---
type: item
id: anfs-o3ny7
title: "The store engine's write boundary: wim hands it values, not text (write.sh's writer goes)"
kind: task
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-ucbxp]
name: zinc
created_at: "2026-12-28T18:20:32+08:00"
closed_at: "2026-12-30T12:19:30+08:00"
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

## Plan

Written 2026-12-30 (job zinc-build, on kernel main 942e4b9e: egret merged), before any code
(padlock Q12).

1. **The engine takes values** (dsm, `format/records.sh`): `dsm record create --type <t>` takes
   `KEY=VALUE...` and `--body-from` as `update` does (`--from` stays for a whole text): the engine
   writes the front matter (`type:` first, its id, the keys in the order given, `generated:`
   last) and the body under it. A value is YAML as `update` takes it; a list or a map (`[`, `{`)
   is read and written in the engine's flow form (yq), so a reference's `{store_id, record_id}`
   is a map, FORMAT 2.11's canonical form, never text (seaside Q13); one that is not YAML is
   refused (65), on create and update.
2. **wim hands it values** (`wim/lib/.../write.sh`): the front-matter writer goes
   (`_wim_yaml_scalar`, `_wim_fm_set`'s line editing, `WM_KEY_ORDER`); a change is a value
   (`_wim_set <key> <value>`, "" takes it out), the body (its `## Log` and a promote's sections)
   stays wim's text, as the body is the tool's; `_wim_write_item` calls `dsm record update <id>
   KEY=VALUE... [--body-from -] --if <blob>`; `create` and `promote` (a row) call `dsm record create
   --type items KEY=VALUE... --body-from -`; `verify` passes `verified=` its list as a value; a
   unit's generated list and a catalog's row go as the unit's body (`--body-from`). No `--from -`
   of a whole file is wim's any more.
3. **What changes in the files** (the engine's order and quoting, named here before the merge): a
   key wim adds goes before `generated:` (wim put `priority` after `unit_id`, `closed_at` after
   `created_at`: the latter lands in the same place); a new item's title is quoted only when it
   needs it (wim quoted every one); a `verified:` list is written in flow form (`[{by: ..., at:
   ...}]`, wim wrote a block list). Records not written are untouched.

Tests: `packages/dsm/tests/store-records.bats` (create with KEY=VALUE and --body-from; a list and a
map value written canonically; a value not YAML refused), wim's suites (records, commands, names,
workflow, verify's and promote's), dsm's and quire's; `tests/ownership.sh`, `store-side.sh`,
`layering.sh`, `calls.sh`; `anfs tool validate` wim, dsm.

Undo: `git revert` of its commit on kernel main; no store data changes.

Smoke and timings: the live set on main, then the branch (ANFS_JOB), the bench sets, and after the
merge the smoke on a scratch clone (its twenty items' front matter diffed); a live read over 25%
slower stops the merge.

Done when: merged ff-only; the tests pass but main's own fails; the smoke, its differences named;
the timings logged; this item done.

## Log

### 2026-12-30

- state: ready → done (claude): merged in kernel 1ea845ad
- Merged ff-only to kernel main 1ea845ad. Tests: wim, dsm, quire, rsm suites 280 ok, 0 fail (store-records.bats: create KEY=VALUE --body-from, values written in one form, a reference's map, a value not YAML 65; write.bats' priority and features.bats' verify to the engine's forms); ownership, store-side, layering, calls ok; tool validate wim, dsm: main's own fails only. The check: twenty ready items on a scratch clone, written through the branch's wim (a log line; tags, needs, priority set and taken back; draft and back): front matter byte-equal before and after, as main's; a new item's file the same on main and branch. Differences, as the Plan says: a key an item lacks goes before generated: (priority no longer after unit_id), a one-word title not quoted, verified: a flow list ({by, at} plain). The catalog's row stays an attachment written whole (no front matter): its --from kept. rsm's create and update of reports still hand dsm a text whole (--from): sagebrush's or its own, not wim's. Timings main/branch (docs 7afaa06e): wim validate 1660/1859 ms (main rerun; its first run 4428, a cold cache), dsm validate 5844/5902, graph 535/531, wim show 1738/1761, dsm show 1219/1176, wim list 461/502, dsm search 385/394, store show 121/150, agm hook 8101/8139; bench 5k wim validate 2960/2721, dsm validate 9912/9380; after the merge writes create 2197, update 4709, log 2739, validate --staged 287; smoke ok (both validates 0 fails, the twenty unchanged). No restart (no service's code changed).
- Plan written (job zinc-build, kernel 942e4b9e): dsm record create takes KEY=VALUE and --body-from, list and map values written canonically (a reference a map); wim's front-matter writer goes, every write values plus the body; the files' differences (key order, quoting, verified's flow form) named in the Plan

### 2026-12-29

- Amended to seaside (anfs-2ie2u, section 7 and Q13, GlobalID decided 2026-12-29): an external association's {store_id, record_id} (external_blocked_by, refs) crosses the write boundary as a map value, written in FORMAT 2.11's canonical form, never text (the spike's finding); the chain line on blocked_by_ids.

### 2026-12-28

- padlock (anfs-60e8g) applied: its undo and smoke (Q16), said where they matter most, since zinc changes every write; the standard paragraph (Q12, Q16, Q17); after egret (bluebell folded in), the Quire chain line.
