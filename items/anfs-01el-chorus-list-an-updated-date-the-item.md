---
type: item
id: anfs-01el
title: "chorus list: an updated date (the item file's last commit), for the ui's Updated column"
kind: idea
state: draft
unit: chorus
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T09:46:31+08:00"}
---

# chorus list: an updated date (the item file's last commit), for the ui's Updated column

Found in anfs-6vcb: the Items list's Updated column (and its sort) is the item's `closed`, else its `created`, because `chorus list --json` has no date of the last change. An edit to an item (a Log entry, a state change, a needs taken off) does not move it, so "today" and "updated" mostly say when it was made. chorus could add `updated` from git: the last commit that touched the item's file (`git log -1 --format=%cI -- <path>`), read in the same pass as the progress it already derives (anfs-q196 is about that pass's cost). The ui's `ChorusUi.updated` would then read it, falling back to today's rule for an older chorus.
