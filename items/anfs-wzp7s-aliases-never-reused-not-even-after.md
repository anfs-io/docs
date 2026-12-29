---
type: item
id: anfs-wzp7s
title: "Aliases never reused, not even after their item closes (FORMAT 2.4 reversed)"
kind: task
state: ready
unit_id: dsm
blocked_by_ids: [anfs-vpwr0]
name: walnut
created_at: "2026-12-28T18:21:04+08:00"
generated: {by: claude-code, at: "2026-12-28T18:20:56+08:00"}
---

# Aliases never reused, not even after their item closes (FORMAT 2.4 reversed)

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), right
after hearth (padlock Q8), beside turnip.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

An alias is never reused, not even after its item closes (pasture Q13's note: the person, "a bad
idea" to reuse one).

- **Reverses FORMAT 2.4**: its "reused once its item is closed" and the lookup that follows from it
  (an alias no active item has naming the most recently closed one): an alias names one item, ever,
  and `wim create` gives a word no item of the document store has had. A closed item made active
  again keeps its word.
- **The namespace grows** (padlock Q2): once the single words are spent, two words
  (`quiet-otter`), then three. Chosen and tested here, before it lands: on 2026-12-28, 734 of core's
  1,174 words (`distro/lib/anfs/words`) were held, about 41 items are filed a day, and when none is
  free `_rec_new_alias` fails (`format/records.sh:326`) and `wim create` with it.
- **The engine's alias rule goes** (padlock Q8): the static `unless: {state: [done, dropped]}` in
  wim's `package.yml`, applied by dsm's engine as SQL (`format/records.sh:59-72`), is taken out:
  nothing is released on close, so the engine needs no state for an alias, and no store's own
  state (egret, after this) ever has to reach it.
- **The words are Quire's** (Q13): their list overridable in the document store's `quire.yml`,
  which egret (anfs-ucbxp, bluebell folded in) brings after this lands; until then the default
  list.
- **The lint** (`[lint: alias]`): an alias two items have, open or closed, is an error.
- **The consumers' glossary**: alias's "it passes to another item once this one is closed" goes, in
  this item's commit.
- **The store now** (fixed when this item was filed, a data change only): the three duplicates
  found, each closed item's alias renamed, both items logged (this item's log names them).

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

### 2026-12-30

- Seen 2026-12-30: wim gave a done item's alias to a new one, twice: arrow (anfs-cqhf5, done) and anfs-c1lgf; hawk (anfs-2zt2u, done) and anfs-k3rmw. A name then means two items in the chat and the store.

### 2026-12-28

- padlock (anfs-60e8g) applied: after hearth only (Q8; was after pendant, dropped by Q3); two words, then three, once the list is spent (Q2); the engine's `unless:` alias rule goes (Q8); quire.yml's word list is egret's, after this; the standard paragraph (Q12, Q16, Q17).
- A fourth duplicate appeared while filing (wim create still reuses a closed item's word): hammer (anfs-olgam, open, new today; anfs-4ekph, done, now jigsaw). Until this item lands, a new item's word can repeat a closed one's: a check before it lands, the same fix.
- The store's duplicates fixed at filing (a data change only): funnel (anfs-31njv, open; anfs-usj6z, done, now cobra), sardine (anfs-ftkl4, open; anfs-qqh1n, done, now buzzard), tailor (anfs-f0rz0, open; anfs-71xty, dropped, now myrtle). The closed item renamed, not the later one: each open item's word is in other items' prose, its jobs' names and the person's use, the closed ones' nowhere. No two items now share an alias, open or closed.
