---
type: item
id: anfs-a173
title: "stack ventoy.bats 3 and 4 fail on main"
kind: idea
state: draft
unit: cli
tags: [toolkit]
alias: [stonewall]
created: 2026-12-14
---

# stack ventoy.bats 3 and 4 fail on main

**stack ventoy.bats 3 and 4 fail on main** (2026-12-14, found by cli/03, with core's lib before
and after it): `ventoy ls --json` rows no longer match the expected objects (`"iso":null,...`,
`"iso":"local/arch","status":"not on disk",...`); iso's list keys moved under it.
