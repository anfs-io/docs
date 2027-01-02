---
type: item
id: anfs-g87qk
title: "Org splits: a moved item keeps its id; an item's commits in repos another store governs"
kind: idea
state: draft
unit_id: 1y234rcrkc
name: beagle
created_at: "2026-12-19T20:00:49+08:00"
generated: {by: claude-code, at: "2026-12-19T19:59:41+08:00"}
---

# Org splits: a moved item keeps its id; an item's commits in repos another store governs

Found by anfs-kkeka's LGAT fixture (stack `packages/chorus/tests/org.bats`, its split test).
anfs-ici0c "Splitting": a department's items move to its new store, "ids stay (they are not tied
to a store), the old place keeps a pointer". Today:

1. An item cannot move: `[lint: id]` requires the store's prefix, and an id resolves by its prefix
   to one store, so `lgat-w3b5` moved into marketing's store (prefix `mkt`) is neither valid nor
   found. Needs: a moved item's lint rule (an id of another prefix, with a pointer left behind, e.g.
   `moved: {store, id}` in a stub at the old path or in the old store's `.anfs/store.yml`), resolution
   following the pointer, and `dsm move <id> --to <store>` doing both in two commits.
2. An item's commits are read only from the repos its store governs. A commit on the website with
   `Chorus-Item: lgat-v1s0` counted for lgat's item while lgat governed the website; after the split
   (marketing's store governs it) the commit is gone from the item's progress. Likewise a commit in
   technical's rails for an lgat item never counts. The brief says "the trailer ... in every repo";
   decide whether progress reads every repo on the machine whose commits name the item (the index
   already holds commit subjects) or only the governing store's, and say it in FORMAT.md.
3. "References to the old parent are listed for review" on a split: a `dsm store split` (or a
   lint report) listing what in the new store, and the items moved, still names the parent.
