---
type: item
id: anfs-vez6n
title: "A performance history: benchmarks timed on fixtures, a release step, anfs tool bench"
kind: plan
state: ready
unit: toolkit-api
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T04:33:38+08:00"}
---

# A performance history: benchmarks timed on fixtures, a release step, anfs tool bench

**Decided:** (the person, 2026-12-24) the release measures performance and keeps its history:

1. A fixed benchmark set (`dsm show`, `dsm list`, `dsm lint`, `dsm search`, `wsm ls`, `ppm list`,
   each tool's `-h`, more as they matter), each timed with `--time` on fixtures of known size
   (dsm-speed's store generator: 1k, 5k, 20k items; spaces and packages likewise), best of N runs.
2. `releases/anfs/perf.tsv` in kernel, beside release.yml: a running history, one row per release
   per benchmark (release, date, host, benchmark, size, ms), appended at each release, never
   rewritten, so any two releases compare.
3. A release step runs the set and compares with the last release's rows: a warning over +20%, a
   failure over +100% (the person can release past it, saying why); the release notes get the
   table.
4. `anfs tool bench [TOOL]`: the same set by hand, so a change is checked before it merges
   (compared with the last release's row, nothing written).

Waits for the dsm-speed work's fixture generator.

## Log

### 2026-12-24

- state: draft → ready (claude-code)
