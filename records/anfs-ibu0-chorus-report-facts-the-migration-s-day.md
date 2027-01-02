---
type: item
id: anfs-ibu0
title: "rsm's facts: the migration's day lists every item as added"
kind: idea
state: draft
unit_id: rrj1q1u17g
name: hermit
created_at: "2026-12-15T19:37:20+08:00"
generated: {by: claude-code, at: "2026-12-15T19:36:49+08:00"}
---

# rsm's facts: the migration's day lists every item as added

In the facts of the period that holds the migration (2026-12-15), every item counts as added: the diff runs with `--no-renames`. Facts for any period after the migration are right. The fix is to read renames from `items/`, or to skip a commit whose message is the migration's.
