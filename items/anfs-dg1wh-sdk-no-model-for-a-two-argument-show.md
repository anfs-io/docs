---
type: item
id: anfs-dg1wh
title: "sdk: no model for a two-argument show; create's params left out; errors.message on a non-attribute"
kind: bug
state: draft
unit_id: ui
name: jackdaw
created_at: "2026-12-30T19:29:21+08:00"
generated: {by: claude, at: "2026-12-30T19:29:25+08:00"}
---

# sdk: no model for a two-argument show; create's params left out; errors.message on a non-attribute

## Why

rws/technical (report 82a2ab9a, 2026-12-30), building rws-io/console on ctm; neither blocks them.

1. The model generator makes no model for a noun whose show takes two arguments (`ctm instance show <tenant> <name>`) or that has no show, and leaves out create's own params: those are written by hand.
2. anfs-model: `errors.message` raises NoMethodError when the refused field is not an attribute of the model.

Each fixed with a test; after sagebrush-q5 (the SDK's Store object) lands in anfs-model.
