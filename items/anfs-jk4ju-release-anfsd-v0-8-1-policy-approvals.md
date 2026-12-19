---
type: item
id: anfs-jk4ju
title: "Release anfsd v0.8.1 (policy.approvals), then move anfs-dev's approvals: into policy:"
kind: task
state: draft
unit: agents
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T18:05:41+08:00"}
---

# Release anfsd v0.8.1 (policy.approvals), then move anfs-dev's approvals: into policy:

Found by anfs-49apq. runtime@27565cf reads `policy.approvals` (else the top-level `approvals:`)
and says so in CHANGELOG `v0.8.1`, untagged. Tag and release it, move core/anfsd's pin, install,
then move anfs-dev's `approvals:` into its `policy:` (and check the accepted approvals carry over:
anfsd keeps the one the person accepted at a terminal). `wsm validate anfs-dev` then stops
warning.
