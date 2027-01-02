---
type: item
id: anfs-a173
title: "stack ventoy.bats 3 and 4 fail on main"
kind: idea
state: draft
unit_id: 88snwjneq8
tags: [toolkit]
name: stonewall
created_at: "2026-12-14T14:00:00+08:00"
---

# stack ventoy.bats 3 and 4 fail on main

**stack ventoy.bats 3 and 4 fail on main** (2026-12-14, found by cli/03, with core's lib before
and after it): `ventoy ls --json` rows no longer match the expected objects (`"iso":null,...`,
`"iso":"local/arch","status":"not on disk",...`); iso's list keys moved under it.
