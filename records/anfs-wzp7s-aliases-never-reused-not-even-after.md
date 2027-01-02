---
type: item
id: anfs-wzp7s
title: "Aliases never reused, not even after their item closes (FORMAT 2.4 reversed)"
kind: task
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-vpwr0]
name: walnut
created_at: "2026-12-28T18:21:04+08:00"
closed_at: "2026-12-30T10:04:23+08:00"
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

## Plan

Written 2026-12-30 (job walnut-build, on kernel main 22c886cf, resin merged), with the change made in
the job before any commit (padlock Q12). The word is **name** (the glossaries'; alias avoided), the
declaration's key keeps `alias:`.

1. **The engine's rule goes** (padlock Q8): wim's `package.yml` declares `alias: {fields: [name]}`,
   no `unless:` and no `latest:`; dsm's store layer (`format/records.sh`) loses what applied them
   (`REC_AHOLD_SQL`, `REC_ALATEST`, `REC_ARULE`, `_REC_JQ_HOLDS`, `_rec_fm_holds`, the holder and
   latest order in `_rec_find`, its "no record holds it now" note). A name is its record's for ever:
   `_rec_alias_taken` counts every record of the type, open or closed. The engine reads no other
   field to give one: `_rec_aliases_fix` gives a word only to a name field written empty (`name:
   ""`, which wim writes for an active item on create, promote and a reopen with none), never to a
   record with no such key (425 closed items have none: a write leaves them so); a name the write
   sets that another record has, or an id, is refused (73), on update too. The index's types key
   names the name fields (one rebuild of each store's index at its next read).
2. **The namespace grows** (padlock Q2): `_rec_new_alias` tries the tried words, then 100 at
   random, then every word against the names held (read once); once all are had, two words joined
   by `-` (`quiet-otter`), at random then in order, then three; `_DSM_ALIAS_WORDS` (an internal test
   hook, `dsm.env`) a small list to spend it.
3. **The readers**: dsm's loader (`format.sh`: `_fmt_alias_claim` the first file's, `_fmt_find` no
   note) and wim's (`_wim_find`, `items.sh`'s show, no "no active item has it" note); wim's checks
   (`write.sh`: create's `--name` and update's `name=` refused when any item has it; a reopened
   item keeps its word, one with none given one, logged `- name: none → <word>`).
4. **The grammar and the lint** (`[lint: name]`, dsm's `_fmt_lint_aliases`): a word of a-z, or two
   or three joined by `-` (`WM_NAME_RE` in wim, Quire's `item.schema.yml` pattern); a name two items
   have, open or closed, an error.
5. **The words**: FORMAT 2.4 reversed (one item's for ever; a rename's word is the person's to give
   up, dsm reads no history), QUIRE.md's table and its "Not yet", dsm's and wim's help, the
   consumers' glossary's **name** ("it passes to another item" goes). quire.yml's word list stays
   egret's (Q13).
6. **The store now** (a data change, before the merge): twelve names two items had, each an open
   and a closed one, the closed item renamed (`wim update <id> name=`, its log says why): chipmunk
   (anfs-6koq4, now banquet), bellows (anfs-ucuop, granite), hawk (anfs-2zt2u, quasar), jigsaw
   (anfs-4ekph, kerchief), sandbar (anfs-q58r, denim), blossom (anfs-u2r9o, fable), arrow
   (anfs-cqhf5, pillow), bean (anfs-363i6, sunbeam), dowel (anfs-1v8a2, gamma), rebel (anfs-bh2q9,
   bamboo), cabbage (anfs-w6ker, hedgehog), linden (anfs-3zpg1, sausage). The cnfs and rws stores
   have none.

Tests: `packages/wim/tests/names.bats` rewritten to the rule (a closed item's word refused on create
and update, by dsm too; a reopened item keeps its word, one with none given one; a closed item
with none given none by a write; the words spent: two, then three; validate: a name two items have,
open or closed, fails, two words pass), `packages/dsm/tests/store-records.bats`; then wim's, dsm's
and quire's suites (a failure counting only where main has it too), `tests/store-side.sh`,
`tests/ownership.sh`, `tests/layering.sh`, `tests/calls.sh`, `anfs tool validate wim dsm quire`.

Undo: `git revert` of its commit on kernel main (the engine's rule back; each store's index
rebuilds once more); the twelve renames reverted in the store (`git revert` of their commits).

Smoke and timings: after the merge, the smoke on a scratch clone (writes, both validates, twenty
items' front matter), the live set and the bench sets against main's of 2026-12-30 (resin's job).

Not here: the sdk's generated schema (the name's pattern) and the ui's vendored SDK move with the
sdk's next export (dill's Merge B rule: never by hand).

Done when: merged ff-only; the store has no name twice; the tests pass but main's own fails; the
smoke; the timings logged; this item done.

## Log

### 2026-12-30

- state: ready → done (claude): merged in kernel 3198c094
- Merged ff-only to kernel main 3198c094. Store: twelve closed items' duplicate names renamed first (docs 5eb7f465..2ca2fefb). Tests: wim, dsm, quire suites 232 ok, 0 fail (36 files; names.bats rewritten, a test of the words spent); ownership, store-side, layering, calls ok; tool validate wim and quire ok, dsm's five fails main's too. Timings, main then branch (ANFS_JOB, docs 639082a1): wim validate 1717/1898 ms, dsm validate 5738/6203, graph 528/600, wim show 1727/1855, dsm show 1231/1305, wim list 481/532, dsm search 398/430, store show 125/152, agm hook 8706/9302 (all under 25%; ANFS_JOB's own cost shows on reads walnut does not touch); bench 5k: wim validate 2960/2782, dsm validate 9912/10754, dsm list.page 1182/1387. After the merge: the index rebuilt once (types key: 23 s first read); writes on the scratch clone create 2486, update 5655, log 3333, item validate --staged 333 (main 2595/5555/3362/330); smoke ok (both validates 0 fails, the twenty unchanged); ui /items/banquet and /items/chipmunk resolve. No restart (no service's code changed). Follow-up: plover (anfs-4wuv7), the ui's name route and the sdk's schema take one word.
- Plan written (job walnut-build, kernel 22c886cf): the engine's alias rule gone (no unless: or latest:; a name its record's for ever, an empty name: field asked for), the namespace grown to two words then three, the readers' notes and wim's checks, the grammar and lint, FORMAT 2.4 reversed; twelve closed items' duplicate names renamed in the store first; tests, undo, smoke and timings in the Plan
- Seen 2026-12-30: wim gave a done item's alias to a new one, twice: arrow (anfs-cqhf5, done) and anfs-c1lgf; hawk (anfs-2zt2u, done) and anfs-k3rmw. A name then means two items in the chat and the store.

### 2026-12-28

- padlock (anfs-60e8g) applied: after hearth only (Q8; was after pendant, dropped by Q3); two words, then three, once the list is spent (Q2); the engine's `unless:` alias rule goes (Q8); quire.yml's word list is egret's, after this; the standard paragraph (Q12, Q16, Q17).
- A fourth duplicate appeared while filing (wim create still reuses a closed item's word): hammer (anfs-olgam, open, new today; anfs-4ekph, done, now jigsaw). Until this item lands, a new item's word can repeat a closed one's: a check before it lands, the same fix.
- The store's duplicates fixed at filing (a data change only): funnel (anfs-31njv, open; anfs-usj6z, done, now cobra), sardine (anfs-ftkl4, open; anfs-qqh1n, done, now buzzard), tailor (anfs-f0rz0, open; anfs-71xty, dropped, now myrtle). The closed item renamed, not the later one: each open item's word is in other items' prose, its jobs' names and the person's use, the closed ones' nowhere. No two items now share an alias, open or closed.
