---
type: item
id: anfs-lpqdz
title: "dsm: a profile script for its reads, then dsm list's JSON made by SQLite (json_object), not bash"
kind: plan
state: ready
unit: chorus
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T09:02:44+08:00"}
---

# dsm: a profile script for its reads, then dsm list's JSON made by SQLite (json_object), not bash

`dsm.list` over the RPC takes 0.75 s for anfs-dev's 695 items; `dsm list` 0.62–0.65 s, of which
bringing the index current 0.22 s (measured 2026-12-22, anfs-iwot6). The rest is a guess, not yet
measured: bash turning the rows into JSON.

## What

1. A profile script for dsm's reads, run the same way each time, so each change has a before and an
   after: per phase (bringing the index current with nothing changed, the query, turning rows into
   JSON or text, the RPC round trip), for `dsm list`, `dsm show`, `dsm search`, `dsm questions`,
   `dsm notice list`, against anfs-dev's docs store, the median of several runs, one line per run
   appended to a results file.
2. Run it on main: the baseline, recorded here.
3. `dsm list --json` (then the other reads, as the profile shows they are worth it) gets its JSON
   from SQLite (`json_object`, `json_group_array`), the shape unchanged: the SDK, the ui and the
   tests read it.
4. Run the profile again; record the numbers here.

Next, if the profile says bash is still the limit: the reads in Go, beside anfsd (Go is already
there, so not a new language on a host).
