---
type: item
id: anfs-6n2kp
title: "vrm part update before a part is tagged leaves the cut behind: freeze reads CI at the old commit"
kind: bug
state: draft
unit_id: rrj1q1u17g
name: cottage
created_at: "2026-12-29T16:37:29+08:00"
generated: {by: claude, at: "2026-12-29T16:37:29+08:00"}
---

# vrm part update before a part is tagged leaves the cut behind: freeze reads CI at the old commit

## Bug

`vrm part update <release> <part> head=<fix>` before the part is tagged moved `.head` but not `.cut`, and the freeze reads CI at `.cut // .head`: the release kept stopping at the old commit's CI failure (0.52.0: runtime ad858e8 gofmt, fixed in f5c2a82, whose CI passed).

## Fix

Before the part's tag, part update moves `.cut` with `.head`; after the tag it moves `.head` alone, as before. A test in `ci.bats`.
