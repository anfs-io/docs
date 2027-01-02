---
type: item
id: anfs-kuvxx
title: "vrm on one repo: rsm facts crash, gate passes on none, dsm unbound under ANFS_SPACE"
kind: bug
state: done
unit_id: cqcsqv8hpd
name: forest
created_at: "2026-12-31T14:17:43+08:00"
closed_at: "2026-12-31T15:13:17+08:00"
generated: {by: claude, at: "2026-12-31T14:17:44+08:00"}
---

# vrm on one repo: rsm facts crash, gate passes on none, dsm unbound under ANFS_SPACE

## Reports

rws/technical, its first vrm release (rws-94cq) on kernel e43f36f6 (outpost's fix), 2026-12-31:
1. **5c0c3bb6**: `rsm fact list release-notes --repos <clone>` fails with "jq: Cannot use null (null) as object key", prints no facts, exits 0. facts.sh's open_items rows are {id, title, unit, state}, but the `--repos` branch does `group_by(.kind)` on them: it fails whenever an open plan is in the release's scope. Wanted: a test with an open plan in scope.
2. **7502a24b**: vrm's gate reconcile row says ok when rsm gave no facts ("passed:  blocking, 0 minor", the count missing). It must fail when rsm returns no JSON or a count is absent: a gate that could not look must not pass.
3. **be1edb93**: with ANFS_SPACE set (every agm job), `dsm doc list --type release` stops at format.sh line 47, "L_COMMON: unbound variable"; `vrm cut` then exits 1 with no message. Two things: the variable, and vrm saying why it stopped.

## Fix

Each with a test failing before: rsm's narrowed branch uses the rows' fields and exits non-zero on a jq failure; the gate fails on missing or malformed facts; dsm's format.sh with ANFS_SPACE set; vrm names the failing step and its stderr whenever a call it makes fails.

## Log

### 2026-12-31

- state: draft → done (claude)
- Fixed the three reports from rws/technical; merged to kernel main (dbf0bc47), not pushed
  - 5c0c3bb6 (kernel e0e48276): rsm's narrowed facts carry kind on open_items and count the scope's open items of every kind from the units; a jq that fails putting the facts together warns and fact list exits 1. Test: rsm facts.bats, an open plan in scope, and an injected jq failure.
  - 7502a24b (kernel 9d6807f8): vrm gate's reconcile row fails, and the release stops (-n too), when rsm gives no facts, no JSON object, no findings list or a count missing (_vr_facts_ok). Test: vrm.bats, five bad facts.
  - be1edb93 (kernel df4f8604, dbf0bc47): dsm's _project_here locates the current directory under ANFS_SPACE too (L_COMMON was unbound in _fmt_source); vrm's calls to dsm and rsm go through _vr_call, which names the step, the command, its exit and its stderr's last lines. Tests: dsm active.bats with ANFS_SPACE (doc list --type release, show; a job's worktree); vrm.bats cut with ANFS_SPACE and a failing dsm doc list.
  - Suites: rsm, vrm, dsm bats all pass (217); anfs tool validate rsm vrm ok (rsm's kinds warn as on main), dsm's 5 fails as on main; kernel fix suite: 722 passed, the files still failing are none of these packages' (registry, isolation, wsm list, rpc-declared, system, settings).
