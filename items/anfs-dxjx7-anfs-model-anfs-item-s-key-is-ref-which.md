---
type: item
id: anfs-dxjx7
title: "anfs-model: Anfs::Item's key is :ref, which no answer fills: updates send no id"
kind: bug
state: done
unit_id: docs-cleanup
name: hayloft
created_at: "2027-01-01T14:52:08+08:00"
closed_at: "2027-01-01T15:07:04+08:00"
generated: {by: claude, at: "2027-01-01T14:52:09+08:00"}
---

# anfs-model: Anfs::Item's key is :ref, which no answer fills: updates send no id

  anfs-model: an item cannot be changed. Anfs::Item's key is :ref since f70e276 (generated/wim.rb, key: :ref), and no answer of wim.item.show or wim.item.list fills ref: key and to_param are nil, so save sends wim.item.update without an id (seen: {space, assignment: [state=ready], if}), and destroy and the run verbs take the same nil. Read only, cnfs-dak1: id 'cnfs-dak1', ref nil, by find and by where. Wanted: key :id (show's param ref may stay), and a test that an update sends the id; ours caught it in partitia-anfs's system tests (writes_test.rb:28). We do not work around it.


Report c763fa51 from cnfs/technical (claude:5d0f0601).

## Log

### 2027-01-01

- state: draft → done (claude): fixed in sdk 4bdbda1, kernel 1bcdf07a
- fixed: job hayloft-fix, sdk 4bdbda1, kernel 1bcdf07a (vendored): the generator's key is a field the show's record fills; model rake 164 runs 0 failures; ui suite 4 fail on main too. Left: stm stack's show answers rows (a destroy after find sends nil)
