---
type: item
id: anfs-6deiy
title: "A cold organisation Home takes 21 s: the tools' serial calls behind it, made fast at their source"
kind: task
state: draft
unit_id: ui
name: jersey
created_at: "2026-12-30T20:28:06+08:00"
generated: {by: claude, at: "2026-12-30T20:28:07+08:00"}
---

# A cold organisation Home takes 21 s: the tools' serial calls behind it, made fast at their source

## Why

The ui agent (dill phase 2c, 2026-12-30): an organisation's Home takes about 21 s cold, just after the ui boots, from serial chains of tool calls (wsm show, then each section's dsm store show, then the workflow models, then wim list), each 1-5 s. Warm it is 0.08 s. A fresh install (confetti anfs-11wbv: the person's Friday demo begins with one) meets the cold case first.

## What

The tools' own speed, not the ui's cache: time each call in the chain, make the slow ones fast at their source (a test each, timings against main), and run what is independent in parallel. Done when a cold Home is under 3 s on a fresh install.

## Log

### 2026-12-31

- rpc.discover served from anfsd's table: warm 8 s to 0.015 s, cold 15.6 to 8 s; not live until anfsd is rebuilt
  rpc.discover through `anfsd rpc serve --stdio`, built binaries in a temp state dir (ANFS_ANFSD_STATE_HOME; the running anfsd untouched), the real anfs, load ~8 on this Mac:

  | Binary | Cold (start, table load, first answer) | Warm (2nd, 3rd answer) |
  |---|---|---|
  | main (21e8135) | 15.7 s, 15.5 s | 7.6-8.7 s each (anfs rpc composed every __schema again) |
  | this (acabd34) | 7.9 s, 8.2 s | 0.012-0.018 s |

  anfsd's answer is byte-identical to `anfs rpc`'s (1,770,093 bytes, id 1). runtime acabd34 (merged, not pushed): rpc.discover with no params is the table's document (`anfs __rpctable`'s discover, already loaded at boot); kept by the table's stamps (each tool's executable path, mtime and size, ppm's tracker, cli.sh, methods.sh), read again on source.pulled (a linked package's library moves with no stamp change); a discover during a load waits for it (computed once at boot, not again by anfs rpc beside it); a Reload asked mid-load reads once more after. With params (method filter, rpc_timeout, streaming) it stays the CLI's. Tests: internal/rpc discover_test.go (a fake tool counting its __schema calls: 5 before, 1 after for 4 reads), cmd/anfsd TestRunServesTheToolkitAPI (source.pulled reads the table again); fail on main, pass here; go test ./... ok but cmd/anfsd TestRunPostMerge, which fails on main too ("rules: []"); go vet, gofmt, -race on internal/rpc, layering clean.

  Not live until anfsd is rebuilt and restarted (it runs 0.53.0's; not done here). What is left of the cold path: the table's load itself, `anfs __rpctable` (7.5 s at load 7): the kernel's `_rpc_discover` runs each tool's `__schema` one after another (5.6 s of the 7.5: wim 0.6, dsm 0.56, pmm 0.54, agm 0.53, anfs 0.45 ...) then yq twice per tool; running them at once and keeping each tool's schema by its stamp is the kernel's (distro/bin/anfs), not anfsd's, which keeps no logic of its own.
- Cold Home 21.8 s to 4.8-6.4 s live (load ~7.6); reports 15 to 3.3 s; not under 3 s yet: what is left in the log
  Cold pages, just after `anfs ui restart`, the live ui on this Mac (load ~7.6 from other agents' suites the whole time; no quiet window came):

  | Page | Before | After (3 runs for Home) |
  |---|---|---|
  | /anfs (Home) | ~21.8 s | 5.8, 6.4, 4.8 s |
  | /anfs/reports | 15 s | 3.3 s |
  | /anfs/items/waiting | 4-9 s | 7.7 s |
  | /anfs/docs | 3.9 s | 5.6 s |
  | /admin/jobs | 4 s | 5.5 s |

  Warm, every page 0.04-0.06 s (reports 1.4 s). A preview ui on a quieter moment (load 7.6) drew Home cold in 6.6 s with the frame still serial; under load 20-40 the same code took 21-50 s, so the numbers above are bound by the machine's load as much as by the chain.

  Landed on kernel main (merged, not pushed), 11 commits:
  - ui: rpc.discover read in the background, once for both clients, never waited on (it held every cached read behind it: 10 s at boot).
  - agm ui: a space's hooks and guard read at once.
  - wsm ls / repo list, anfs source list: what no column asks is not read (psm's disk state, each clone's git); git status side by side when it is. agm hook list 4.1 to 1.6 s, agm guard show 5.6 to 0.7 s, dsm store show --space anfs 5.3 to 1.2 s, wsm repo list 1.0 to 0.3 s.
  - agm, dsm, the dsm and wim ui plugins: ask wsm and anfs for the columns they read.
  - ui warm-up: each organisation's Home first, then the admin's.
  - ui catalog: every kind in one read (eight `anfs catalog list` processes at boot before); catalog list itself 2.25 to 1.0 s (no fork per file).
  - ui: a page's frame (updates, stale banner, the rail's counts) read at once and from the page's start, beside its content (8 s serial before).

  What is left (Home's chain now, at load ~8): wsm space show anfs (1 s at rest, 3 s loaded) then agm hook list (1.6 s at rest; its yq/jq per space), dsm store show, wim stats show (2.4 s); anfsd answers rpc.discover by running every tool's __schema (6.7 s at rest, 10-46 s at boot), which steals CPU from every first page: serving it from anfsd's own table is the runtime's (not changed here); the poller's ten lists at boot (wsm space list in full 3.3 s at rest) contend with the first page. Holding the poller until the warm-up's Homes were drawn was tried and dropped: Home reads the poller's spaces and kinds, so it would draw incomplete.

### 2026-12-30

- Also cold: /<org>/<space>/reports 15.4 s cold, 0.009 s warm (scholar-ui merged, 2026-12-30); waiting 4-9 s, docs 3.9 s, jobs ~4 s cold (dill 2c's timings). The same cause: tool calls slow at their source on a first read.
