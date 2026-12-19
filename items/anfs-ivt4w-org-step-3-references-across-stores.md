---
type: item
id: anfs-ivt4w
title: "Org step 3: references across stores: {store, id}, prefix resolution, backlinks"
kind: plan
state: ready
unit: chorus
after: [anfs-hw0r8]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T17:13:34+08:00"}
---

# Org step 3: references across stores: {store, id}, prefix resolution, backlinks

Design: anfs-ici0c ("References across stores"). Front matter `{store: <store id>, id: <item id or
doc path>}` for references; in prose a bare item id resolves by its prefix through wsm when the
prefix is unique on the machine, qualified when not; no wiki-style links or embeds (the person).
lint checks references resolve. Backlinks computed by the index across stores. The ui: an item's
show page lists references out and backlinks in, as links, across stores.
