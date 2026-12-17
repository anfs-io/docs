---
type: item
id: anfs-dre3
title: "cim: yq prints 'default output is now auto' 4x per run; pass -oy"
kind: task
state: ready
unit: machine-images
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T22:08:22+08:00"}
---

# cim: yq prints 'default output is now auto' 4x per run; pass -oy

Seen on node2 (cim 0.6.0, anfs-xd44's log): newer yq warns that its default output format is
`auto`; cim's yq calls should say `-oy` (or `-oj`) explicitly. Check core's tools for the same.
