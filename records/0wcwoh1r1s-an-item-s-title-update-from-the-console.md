---
type: item
id: 0wcwoh1r1s
title: "An item's title update from the console takes 16 s: the models write through wim update"
kind: bug
state: done
unit_id: 6ee2b9sfi6
name: prairie
created_at: "2027-01-02T19:41:03+08:00"
closed_at: "2027-01-02T21:02:31+08:00"
generated: {by: claude, at: "2027-01-02T19:41:04+08:00"}
---

# An item's title update from the console takes 16 s: the models write through wim update

## What

The person, 2027-01-02 19:39, in `anfs ui shell`: `item.update(title: "...")` took 16 s. The sdk models' gateway still writes through `wim.item.update` (its WRITES map), so the call runs `wim update` (pid 13441, 19:39:10 to 19:39:26 in ~/.local/state/anfs/anfs.log):

| time | step |
|---|---|
| 10 | dsm store show (fails, exit 68), quire show item |
| 10-11 | dsm index --store (1 s) |
| 11-12 | dsm record list --type units,items --keys git,units:text,units:files (the whole store) |
| 12-14 | 2 s in wim's own bash |
| 14-16 | dsm record show 0ny367akjt --text (2 s) |
| 16 | dsm record update (the item) |
| 17-18 | dsm index --store, twice at once |
| 18-19 | dsm record list --type units,items again (the whole store) |
| 19-23 | 4 s in wim's own bash (re-rendering the unit's list of items) |
| 23 | dsm record update 6ee2b9sfi6 (the unit docs-cleanup) |
| 24-25 | dsm record commit (the two files; hooks) |
| 24-26 | dsm index --store |

Also agm's routine dispatch ran at 18-25 beside it.

## Done when

The models' writes go through dsm's item engine (dsm.item.update, beret stage 5), never wim; a title change to an item takes about a second end to end on anfs/technical (measured on a copy with its own store id, not the live store), with a test that counts the dsm calls one update makes (the store read once at most; no whole-store record list; the unit re-rendered only when what it lists changed, and then from the index, not a store walk); the console's update and the ui's item edits both take that path.

## Log

### 2027-01-02

- state: draft → done (claude)
- fixed: 7.6 s to 1.8 s
  - fixed in kernel 04d67518 (the models write through dsm.item.update; the item and unit read once from the index, no whole-store list; item-update-calls.bats): 7.6 s -> 1.8 s on a store copy; further speed (record-layer calls) stays open.
- folded into beret stage 6
  - The person, 2027-01-02: no special item for this; it is the rest of beret stage 6 (wim gone: the models' writes on dsm.item, wim's ui plugin into dsm's, packages/wim deleted), done as normal. The fix agent's job prairie-fix was redirected to that scope.
