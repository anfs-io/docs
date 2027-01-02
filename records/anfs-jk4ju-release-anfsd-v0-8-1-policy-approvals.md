---
type: item
id: anfs-jk4ju
title: "anfsd reads approvals: at the top of space.yml only: drop runtime@27565cf's policy.approvals"
kind: task
state: draft
unit_id: 4oxn1ouk65
tags: [security]
name: wildfire
created_at: "2026-12-19T18:05:52+08:00"
generated: {by: claude-code, at: "2026-12-19T18:05:41+08:00"}
---

# anfsd reads approvals: at the top of space.yml only: drop runtime@27565cf's policy.approvals

Found by anfs-49apq; rewritten 2026-12-20 for anfs-pvkbg. `policy:` goes: `space.yml`'s top-level
keys are resources, and `approvals:` is a top-level key anfsd reads (anfs-hgiui decision 11).
runtime@27565cf (untagged, CHANGELOG `v0.8.1`) reads `policy.approvals` first: take that back
before v0.8.1 is tagged, so anfsd reads `approvals:` at the top only, as anfs-dev already has it
(nothing to move; the accepted approvals stay as they are). Then tag and release, move core/anfsd's
pin, and make `wsm validate` stop asking for `policy.approvals`. Done with or before the
`space.yml` reshape in anfs-hgiui.

Waiting on the pin: anfsd v0.9.0 (runtime@22240c4, not pushed or tagged) reads only top-level
`approvals:`, and `rules:` (`wake:` for `as:`; `dispatch:` read with a warning while there is no
`rules:`); `go test ./...` passes; wsm 0.23.0's validate warns of `policy:` and `dispatch:`. Left:
push runtime main and tag v0.9.0 (the release workflow builds the assets), then in core
`packages/anfsd/tests/pins --print`, `version: v0.9.0` and its sums in pins.yml, core/anfsd's
version bumped; then anfs-dev's `dispatch:` becomes `rules:` (`wsm migrate anfs-dev`).
