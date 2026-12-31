---
type: item
id: anfs-kuvxx
title: "vrm on one repo: rsm facts crash, gate passes on none, dsm unbound under ANFS_SPACE"
kind: bug
state: draft
unit_id: workflow
name: forest
created_at: "2026-12-31T14:17:43+08:00"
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
