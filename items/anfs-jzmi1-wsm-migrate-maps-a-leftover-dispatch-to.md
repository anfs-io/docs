---
type: item
id: anfs-jzmi1
title: "wsm migrate maps a leftover dispatch: to anfsd.rules; the schema's key is routes"
kind: bug
state: draft
unit_id: wsm-spaces
name: curry
created_at: "2026-12-30T18:24:37+08:00"
generated: {by: claude, at: "2026-12-30T18:24:37+08:00"}
---

# wsm migrate maps a leftover dispatch: to anfsd.rules; the schema's key is routes

## Why

Found by metro's agent (anfs-mky5c, 2026-12-30): wsm's migrate maps a leftover `dispatch:` to `anfsd.rules` (bin/wsm, `blk=anfsd new=rules`); the schema's key is `routes`. Fix with a test.
