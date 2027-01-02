---
type: item
id: anfs-2p1d5
title: "Search page polish: no Sort select on the phone when no column sorts; doc paths wrap in Ref"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: awning
created_at: "2026-12-19T18:35:19+08:00"
generated: {by: claude-code, at: "2026-12-19T18:34:37+08:00"}
---

# Search page polish: no Sort select on the phone when no column sorts; doc paths wrap in Ref

Found checking anfs-hw0r8's `/items/search` in headless Chrome:

1. At 390x844 the page shows `Views::ListPage`'s Sort select ("Default order", "Ascending"),
   though every column of `Views::Items::Search` is `sort: false`: the select should be left out
   when no column sorts (a ListPage/ListTable option, or the plugin passes none).
2. A document's ref is its path (a log beside an item, say): in the desktop table's Ref column it
   wraps to five lines. Truncate it (title attribute keeps it whole) or show the file name.
