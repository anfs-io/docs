---
type: item
id: anfs-0443o
title: "OKF's generated.at (the last meaningful change) and actors as <harness>/<version> (acorn recs 3, 6)"
kind: task
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-gzh5w]
name: chemist
created_at: "2026-12-29T13:27:12+08:00"
generated: {by: claude, at: "2026-12-29T13:27:04+08:00"}
---

# OKF's generated.at (the last meaningful change) and actors as <harness>/<version> (acorn recs 3, 6)

## Spec

acorn's OKF recommendations 3 and 6 (anfs-gzh5w's research, accepted in its Decided line), left
out of Merge A, which renamed keys only:

- Rec 3: `generated.at` takes OKF's meaning, the last meaningful change: the record writer bumps
  it when an agent rewrites a record's body (wim update, dsm doc update, a log line does not);
  `created_at` stays the creation.
- Rec 6: actors in OKF's form, `<harness>/<version>` (the record writer adds the version of the
  harness ANFS_ACTOR names), `human:`, `team:`, `process:`, for `generated.by`, `verified[].by` and
  every `_by` value; the bare `claude-code` already written stay as history.

The record writer (dsm's format/write.sh) and wim's, their tests, FORMAT.md 3's sections on
`generated` and actors.
