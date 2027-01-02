---
type: item
id: anfs-4wuv7
title: "Two-word names in the ui's /items/<name> route and the sdk's item schema (walnut's grammar)"
kind: task
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-wzp7s]
name: plover
created_at: "2026-12-30T10:00:59+08:00"
generated: {by: claude, at: "2026-12-30T10:01:00+08:00"}
---

# Two-word names in the ui's /items/<name> route and the sdk's item schema (walnut's grammar)

Walnut (anfs-wzp7s) lets a name be two or three words joined by `-` once core's 1,174 words are
spent (686 are had in this store on 2026-12-30). Two readers still take one word:

- the ui's item route by name, `packages/wim/ui/plugin.rb` (`r.get(/([a-z]+)/)`, and its comment
  "an active item's, else the most recently closed one's"): dill's phase 2a has that file, so it
  waits for that job's merge;
- the sdk's item schema (`schema/anfs.openrpc.json`, `model/test/fixtures/item_type.json`) and the
  ui's vendored copies carry Quire's old `^[a-z]+$`: they move with the sdk's next export (bin/
  export-schema, bin/generate), never by hand; `packages/wim/ui/test/fixtures/item-type.json` too.

Done when: `/items/quiet-otter` finds its item, and the sdk's schema has `^[a-z]+(-[a-z]+){0,2}$`.
