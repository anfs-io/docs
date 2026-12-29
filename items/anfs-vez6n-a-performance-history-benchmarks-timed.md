---
type: item
id: anfs-vez6n
title: "A performance history: benchmarks timed on fixtures, a release step, anfs tool bench"
kind: plan
state: done
unit_id: toolkit-api
created_at: "2026-12-24T04:33:44+08:00"
closed_at: "2026-12-24T06:23:50+08:00"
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

- state: ready → done (claude-code)
- state: draft → ready (claude-code)
- built (claude-code), kernel@75672612, anfs@10f26aa, merged to main (not pushed):
  - the set: core's `lib/anfs/bench.sh`: each package's tools' `-h` (the best wall-clock of N,
    anfs tool check's help-time, now `_tc_best`) and what a package's `bench/run` prints (its
    tools timed with their own `--time` on fixtures of known size; contract `bench/run -r RUNS
    -d FIXTURES [-s SIZES]`, rows `benchmark TAB size TAB ms`). dsm's: `bench/scale --ms`, show,
    list and search at 1k/5k/20k items, lint at 1k/5k (20k lint is a minute a run). wsm's:
    `wsm ls` on 10 and 100 installed spaces. Fixtures kept in `~/.cache/anfs/bench`, made
    again when their generator changes.
  - the history: `releases/anfs/perf.tsv` (vrm keeps it: `meta.keeps.files.perf`), `vrm perf
    <release> [--last] [--host=H]`; seeded with 0.52.0-dev's 31 rows on mac-arm64, marked as
    the baseline (a `#` line).
  - the release step: `perf: {}` in release.yml; the gate times the set of the part holding the
    resource, compares with the last release's rows of this host (warn +20%, fail +100%, under
    10 ms ok), fails stop it unless `--perf-why`; timings kept for a gate again
    (`--perf-again`); the freeze's `perf` step appends (never rewrites); notes and record get
    the table. Built in vrm, not as a `steps:` plugin (no plugin contract yet: anfs-s1gc3).
  - `anfs tool bench [package|source dir...]` (anfs/dev): the set against `vrm perf anfs
    --last`, nothing written; exit 1 on a fail.
  - tests: vrm `tests/perf.bats` (5), dev `tests/bench.bats` (5); vrm's, dev's tool.bats and
    dsm's scale.bats pass; ownership 0; anfs tool check: no new fail.
  - time: a full run with fixtures made 96 s; the first (making the 20k store, the machine at
    load 5-6) 9.5 min.
  - next: spaces and packages generators beyond wsm ls (ppm list on N installed packages);
    anfsd's tools' `-h` need anfs/nats's library in the temp HOME (skipped with a warning);
    a 20k lint benchmark if lint matters at that size; the first release to run the step is
    0.52.0.

### 2026-12-25

- The bench prints, the caller redirects (the person's call): `anfs_bench_run <package>...`
  prints its rows (`benchmark TAB size TAB ms`) on stdout, only they, and appends to no file.
  `anfs tool bench`: its list BENCHMARK SIZE MS on stdout (piped, TSV to redirect; `--header` a
  first line of the keys, `--columns`' too; `--json`); the compare against `vrm perf <release>
  --last` on stderr (a warning a row over +20% or +100%, a note of the counts); exit 1 on a
  fail. vrm's gate redirects the rows into its state; the freeze's `perf` step alone appends
  them to `releases/<name>/perf.tsv`, adding release, date and host: nothing writes the history
  but the release. The gate's warn, fail and `--perf-why` unchanged. vrm calls the library, not
  `anfs tool bench`: anfs/dev is not a dependency of vrm.
  - kernel@4443230e, anfs@2567981.
  - tests: dev `tests/bench.bats` (7: stdout rows only, `--header`, the redirect appends, nothing
    written), vrm's six bats files (41), ownership 0, anfs tool check on core, vrm and dev: no
    new fail (vrm help-width, dev keeps, anfs-tool commit as on main).
