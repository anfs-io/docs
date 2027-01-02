---
type: item
id: anfs-lpqdz
title: "dsm: a profile script for its reads, then dsm list's JSON made by SQLite (json_object), not bash"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-22T09:02:52+08:00"
closed_at: "2026-12-22T09:37:09+08:00"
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

## Measured

`core/packages/dsm/bench/profile --item anfs-lpqdz --word sqlite -n 5`, run in anfs-dev's docs
store (698-702 items), this Mac. Medians in ms. total: the command, wall clock; rpc: the same read
through `anfs rpc` (the installed dsm only); the phases from one more run with dsm's functions
wrapped (the script's header): startup (sourcing dsm), source (finding the store), index (bringing
it current, nothing changed), load (files), derive (bash: progress, the graph), query (sqlite3; for
the JSON reads its JSON too), format (bash: anfs_table, anfs_field, jq), rest. Every run is a line
of `~/.local/state/dsm/profile.tsv`.

### Baseline: label "baseline main", 2026-12-22, core 7f51d4d, the installed dsm (main)

| read | total | rpc | startup | source | index | load | derive | query | format | rest |
|---|---|---|---|---|---|---|---|---|---|---|
| list | 636 | - | 114 | 5 | 129 | 0 | 176 | 20 | 218 | 21 |
| list.json | 430 | 752 | 110 | 5 | 129 | 0 | 179 | 22 | 0 | 37 |
| list.ready (`--json --state ready`) | 775 | 1049 | 113 | 5 | 125 | 0 | 167 | 21 | 368 | 20 |
| list.up (`--json --up`, the item page's) | 1378 | 1826 | 111 | 5 | 129 | 0 | 173 | 20 | 966 | 24 |
| show | 3284 | - | 110 | 5 | 191 | 537 | 1222 | 0 | 88 | 1213 |
| show.json | 3356 | 3572 | 110 | 5 | 195 | 534 | 1222 | 0 | 162 | 1224 |
| search | 265 | - | 112 | 5 | 133 | 0 | 0 | 0 | 14 | 52 |
| search.json | 310 | 572 | 123 | 6 | 159 | 0 | 0 | 0 | 25 | 55 |
| questions | 640 | - | 113 | 5 | 0 | 551 | 0 | 0 | 14 | 10 |
| questions.json | 627 | 893 | 119 | 5 | 0 | 570 | 0 | 0 | 4 | 13 |
| notice | 2003 | - | 126 | 0 | 0 | 1885 | 0 | 0 | 15 | 8 |
| notice.json | 1937 | 2157 | 120 | 0 | 0 | 1890 | 0 | 0 | 16 | 7 |

`dsm list --json` with no filter was already SQLite's JSON (json_object); its cost was the graph
(derive: `_idx_derived`, a bash loop over every item and a subshell per word). A filtered list and
`--up` went through anfs_table, bash's JSON: 368 and 966 ms.

### After: label "after lpqdz (worktree)", 2026-12-22, core 8ef9615, the worktree's dsm (its bin, its library)

| read | total | rpc | startup | source | index | load | derive | query | format | rest |
|---|---|---|---|---|---|---|---|---|---|---|
| list | 512 | - | 117 | 5 | 134 | 0 | 30 | 20 | 219 | 21 |
| list.json | 298 | 606 | 124 | 5 | 137 | 0 | 31 | 23 | 0 | 35 |
| list.ready | 309 | 547 | 121 | 5 | 140 | 0 | 31 | 24 | 0 | 48 |
| list.up | 294 | 602 | 121 | 5 | 138 | 0 | 31 | 24 | 0 | 35 |
| show | 3442 | - | 116 | 5 | 420 | 559 | 1263 | 0 | 106 | 1255 |
| show.json | 3381 | - | 111 | 5 | 187 | 535 | 1169 | 0 | 163 | 1214 |
| search | 251 | - | 105 | 5 | 129 | 0 | 0 | 0 | 13 | 48 |
| search.json | 287 | 512 | 112 | 5 | 141 | 0 | 0 | 0 | 24 | 54 |
| questions | 629 | - | 112 | 5 | 0 | 557 | 0 | 0 | 13 | 10 |
| questions.json | 649 | 877 | 120 | 6 | 0 | 581 | 0 | 0 | 4 | 13 |
| notice | 1945 | - | 113 | 0 | 0 | 1849 | 0 | 0 | 15 | 6 |
| notice.json | 1940 | - | 114 | 0 | 0 | 1854 | 0 | 0 | 15 | 6 |

The rpc column is from the installed dsm after the merge (label "after lpqdz (live, merged)", the
same commit): anfs rpc runs only the installed one.

What changed: `dsm list --json` filtered and with `--up` is SQLite's JSON too, the rows kept by
anfs_list_match, asked once per distinct value of the filtered fields; the graph goes from SQLite
through graph.sh's awk to SQL (no bash loop over the items); `progress` was already SQL. The JSON is
the same bytes: `cmp` and `jq -S` of before and after on this store for 22 list forms (unfiltered,
`--repo`, eleven filters, `--up` with and without filters, `--sort`, `--columns`), and for show,
search, questions and notice list.

Conclusion: a list read is now ~0.3 s, of which bash's startup ~0.12 s and bringing the index
current ~0.13 s (git status, for-each-ref of 9 repos: processes), the query and JSON 0.02 s; over the
RPC another ~0.3 s (anfs rpc's own startup and its params mapping). Bash, and the processes it
starts, is now the limit of the list: the reads in Go beside anfsd would leave the query. The other
reads are not slow for their JSON (format 4-160 ms): show reads the files and git (progress by `git
log` over the repos, the documents, refs: 3.4 s), questions loads every item from the files (0.55
s), notice list spends 1.85 s in the store finder (`_nt_tree`: `anfs src ls`, `wsm repo list`,
uncached): those want the index and the stores' cache, not SQLite's JSON.

## Log

### 2026-12-22

- state: ready → done (claude-code)
