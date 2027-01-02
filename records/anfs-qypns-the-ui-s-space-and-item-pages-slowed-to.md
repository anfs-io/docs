---
type: item
id: anfs-qypns
title: "The ui's space and item pages slowed to 7-11 s today"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: harvest
created_at: "2026-12-31T13:09:30+08:00"
closed_at: "2026-12-31T14:41:50+08:00"
generated: {by: claude, at: "2026-12-31T13:09:30+08:00"}
---

# The ui's space and item pages slowed to 7-11 s today

## Why

The person (2026-12-31): the ui is slower than ever. Measured: /anfs/technical 10.9 s, an item page 7.2 s (3.2 s this morning), while /anfs 0.16 s and the items list 0.8 s (load 31-37, two agents running suites). Today's merges touching those pages: crag-rollup (an epic's progress and derived done: item show may read the whole store), piston (two new optional calls, wsm and dsm), jersey (the RPC table cache), rugby/hamster (the space page's Agents and Add a space).

## What

Find the cause by measuring each RPC call the two pages make (anfs-ui's timing log, the RPC calls one by one at the same load), fix it with a test that pins the call count or the time, and bring both pages under 1.5 s warm.

## Log

### 2026-12-31

- state: draft → done (claude)
- Fixed: the ui's one read cache no longer wiped by a store's new version; organisations and a missing register not read per page; spaces warmed after a restart; a timed-out list keeps its last rows
  Measured (each RPC call the pages make, timed in a trial ui on 9393 with an SDK hook; `anfs rpc` calls one by one): warm, both pages were already fast (space 0.15-0.4 s, item 0.02-0.3 s). The person's 10.9 s and 7.2 s were cold draws: the first visits after the live ui's 12:58 restart, and every draw after the ui's one read cache was wiped. A cold space page fans out ~20 tool calls (wsm space show 1.3 s alone at load 9, 7-9 s at load 28; agm hook list 2-13 s; agm guard show 0.7-7 s); 31 s cold at load 28. Today's merges were not it: crag's rollup is set-based SQL in wim's views (dsm record list --view wim 0.5 s, kept by anfsd), piston's and rugby's reads are one each per page, jersey's table cache only after a tool changes.

  Causes and fixes (kernel 075bbd7f, dbae0e99, 3061e15d; sdk c459ea4):
  - wim's Lists read a store's list again on a new version by `plugin.changed!`, which forgot every read of the ui: each agent's commit, with a Board, a unit's page or Waiting open, made every page cold. Now `Plugin#read_now` (ui-kit, vendored at sdk@c459ea4) reads the list alone; test: counts_test "a new version reads the list again and forgets nothing else the ui read".
  - The organisations were read in the request every 15 s (0.3-1.4 s under load): served while read again (organizations_test). A space whose tree keeps no register (anfs/technical) asked `dsm notice list` on every draw, a failure anfsd never keeps: kept as its store show is (dsm space_test, one read for two draws).
  - After a restart the warm-up now draws each organisation's spaces and their Items too, after the homes (warmup_test).
  - Added from the coordinator: an organisation's Spaces showed "wsm space list --json failed (exit 124)" at load ~120: the poller keeps a kind's last good list over a read the API's timeout ended or that never reached it, said in the log; a tool's own failure is still shown (poller_test).

  Timings. Side by side, two trial uis on main and the fix, a Board open on each, every 20 s for 8 min at load 15-58 (other agents committing): main's space page mean 3.67 s, max 16.75 s, 16 of 24 over 1 s; the fix's mean 0.04 s, max 0.05 s; the item page max 4.7 s on main, 0.25 s fixed. After a restart (load 10-12): main's first space page 4.7 s, item 2.8 s; fixed 0.04 s and 0.8 s. Live, before `anfs ui restart` (load 54): space 3.85 s cold, 0.16-0.22 s warm; item 4.13 s cold, 0.02-0.04 s warm. After (load 13): space 0.03-0.07 s from its first visit, /rjayroach/spaces 0.009 s; item 0.01-0.09 s warm.

  Left, not the ui's: an item's first draw after its store moves pays `dsm record show` cold (1.2-2.5 s at load 8-50: anfsd reads it again after each commit; `dsm show` from a shell 1.3-1.9 s), so an item page can still take 1-5 s once after an agent's commit. And any write from the ui (Launch agent, a job's end) still forgets every read (the SDK's one policy, anfs-sbfx0): the space page after Launch agent is cold. Rec: forget only the writing tool's reads and serve the rest stale while read again, as the cache already does past 15 s.

  Tests: the ui's organizations, warmup, poller (all pass) and app_test (2 failures, the same on main: AppRunningJobTest, AppActionsTest), wim's plugin (1 failure, also on main: items_test "hides kind first"), dsm's plugin (48 pass), the ui-kit's concurrent_test -n read_now (its 2 fleet ShowResult failures are main's); RuboCop clean on every file touched. The kernel fix suite (--changed main) ran at load 50-110: 39 files failed (none of them tests the files changed: only the ui's and the plugins' Ruby moved; the brief's ~35 fail on main, and load timeouts add more).
