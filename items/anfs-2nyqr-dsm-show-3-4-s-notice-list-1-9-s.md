---
type: item
id: anfs-2nyqr
title: "dsm show (3.4 s), notice list (1.9 s), questions (0.6 s): read from the index and the store cache"
kind: plan
state: ready
unit: chorus
after: [anfs-lpqdz]
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T09:37:10+08:00"}
---

# dsm show (3.4 s), notice list (1.9 s), questions (0.6 s): read from the index and the store cache

Found by anfs-lpqdz's profile (`core/packages/dsm/bench/profile`, 2026-12-22): turning rows into JSON
costs these reads 4–160 ms; the rest is elsewhere.

1. `dsm show` (3.4 s; the ui's item page): reads the files and runs `git log` over the repos. The
   index already holds the item, its commits and links.
2. `dsm notice list` (1.9 s): runs the store finder without its cache (`anfs src ls`, `wsm repo list`).
3. `dsm questions` (0.6 s): loads every item from the files; the index has a questions table.

Profile before and after each, as anfs-lpqdz did, and record the numbers here.
