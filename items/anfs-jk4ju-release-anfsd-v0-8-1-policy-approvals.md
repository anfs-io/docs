---
type: item
id: anfs-jk4ju
title: "anfsd reads approvals: at the top of space.yml only: drop runtime@27565cf's policy.approvals"
kind: task
state: draft
unit: agents
created: 2026-12-19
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
