---
type: item
id: anfs-c662z
title: "Items page: stop counting the facets; measure the ui's speed before and after"
kind: task
state: ready
repos: [kernel]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T21:46:54+08:00"}
---

# Items page: stop counting the facets; measure the ui's speed before and after

The person: the anfs ui is super slow. Take the counts off the Items page (the per-choice counts
in the filter sidebar's facets and any count pills: stop counting), and compare the page's speed
with and without them, server and browser, cold and warm. Find where the time goes on
`/anfs/items`, a filtered items URL, one item and `/anfs`, fix the cheap plainly right ones in the
ui's own code, list the rest.

## Log
