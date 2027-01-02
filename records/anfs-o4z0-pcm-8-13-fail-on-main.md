---
type: item
id: anfs-o4z0
title: "pcm `edges.bats` 8-13 fail on main"
kind: task
state: done
unit_id: 88snwjneq8
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-14T14:00:00+08:00"
---

# pcm `edges.bats` 8-13 fail on main

**Done** (core `375a7ed`, anfs 0.25.2; the provider sources `~/.local/lib/anfs/bash.sh` and died under a temp HOME: the test gives it a HOME with the checkout's lib, as logs.bats does; stale test): ~~**pcm `edges.bats` 8-13 fail on main**~~ (2026-12-14, found by cli/03 phase 3, with
`ANFS_TESTS_PMM_PCM=1`): the cloudflare-tunnel tests. Not looked into.

