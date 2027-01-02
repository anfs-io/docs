---
type: item
id: tspkdu43yn
title: "The ui's items page takes 1.3 s warm with dsmd answering; dsm's one-record refresh 0.75 s"
kind: bug
state: done
unit_id: 6ee2b9sfi6
name: bundle
created_at: "2027-01-02T22:21:09+08:00"
closed_at: "2027-01-02T22:55:37+08:00"
generated: {by: claude, at: "2027-01-02T22:21:10+08:00"}
---

# The ui's items page takes 1.3 s warm with dsmd answering; dsm's one-record refresh 0.75 s

## What

2027-01-02 22:20: with dsmd fixed (lagoon 0vboz2fc0k, runtime 79bf7da; dsmd's items view 1.8 ms warm on a copy) and restarted, the live ui's /anfs/technical/items still takes 1.3 s warm (three GETs in a row, nothing changing). Also: dsm's refresh after one record changes takes 700-790 ms against 160 ms with nothing changed (dsmd's TestBudgetOutsideChangeVisible: 1.00-1.03 s against its 1 s budget).

## Done when

The page's time is accounted for (a trace or timing per call: which reads go to dsmd, which to a tool, what else the page computes), the slow part fixed so the warm items page is under 200 ms with the log showing dsmd answering; dsm's one-record refresh measured and cut, or its cost named for the Go engine plan if it is structural.

## Log

### 2027-01-02

- state: draft → done (claude)
- fixed: the daemons rebuilt
  - fixed 2027-01-02: the live dsmd and anfsd were dev builds from 2026-12-30 (~/.local/share/anfs/tools/{dsmd,anfsd}/dev/, ANFS_*_BIN), which ppm install -r only restarts; rebuilt from runtime 1538509 (the umask fix in it) and installed (old kept as *.pre-lagoon), restarted. dsmd loads all five stores (vl3fvukzbv 1295 records, 832 ms first ask). The items page warm: 1.3 s -> 54-90 ms. kernel 6d207fee: the refresh skips git log's created_at when front matter has it (850 -> 690 ms on a copy); the rest (~40 processes a refresh) is structural (pageant).
- profiled: the live dsmd is a stale build; page 62-104 ms on main's dsmd; refresh cut ~200 ms
  - Cause of the 1.3 s: the live dsmd is not runtime main's. `~/.local/share/anfs/tools/dsmd/dev/dsmd` (ANFS_DSMD_BIN) was built 2026-12-30 from runtime 7d1ce0d; lagoon's fix (79bf7da) was never built into it, so `ppm install -r anfs/dsmd` restarted the old binary. Its log since 22:18: `vl3fvukzbv: not loaded: sqlite: unable to open database file` (and ivdxrlls6k: the two WAL indexes, fixed by 55c8d72). The items page makes two reads on its request thread, `dsm.record.list {view: dsm}` and `{view: dsm.units, where: id=...}`: both fell back to the dsm command (550-1500 ms each).
  - Measured on a preview ui (port 9362) through a scratch `anfsd rpc serve` and a scratch dsmd, both built from runtime main: /anfs/technical/items warm 62-104 ms (the two reads 7-35 ms; the rest the models and the render); ui budget_test.rb: list warm 56 ms, /anfs/items 64 ms, docs 10 ms, questions 12 ms, an item 23 ms. The same check against the live stack: list warm 1400 ms, /anfs/items 1214 ms (fails).
  - To close: rebuild the dev dsmd from runtime main (`go build -o ~/.local/share/anfs/tools/dsmd/dev/dsmd ./cmd/dsmd` in runtime/go), `ppm install -r anfs/dsmd`, then dsmd.log says both stores loaded and the budget check passes.
  - Found on the way: anfsd's rpc listener set umask 0177 around a unix socket's listen, process-wide; the method table's `anfs __rpctable`, started at the same moment, inherited it and loaded 0 methods (no dsmd forward). Fixed in runtime 1538509 (job bundle-umask; chmod 0600 after listen; TestUnixListenKeepsUmask).
  - dsm's one-record refresh: ~850 ms changed against ~310 ms unchanged (a copy of this store, 4,500 commits). ~200 ms was a whole-history `git log --diff-filter=A` for the edited file's first commit, used only for a created_at the front matter lacks: skipped when it has one (kernel cf67345c, job bundle-fix; index.bats test; incremental equals rebuild on copies of the five stores): ~690 ms. The remaining ~380 ms is structural: about 40 processes (git, sqlite3, awk, jq, perl, rm) each 5-25 ms, none dominant. For the Go engine: a refresh in one process with SQLite in it removes that cost; the reads are already ~2 ms in Go.
