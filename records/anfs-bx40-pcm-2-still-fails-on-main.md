---
type: item
id: anfs-bx40
title: "pcm `anfs/tests/pcm-local-env.bats` 2 still fails on main"
kind: bug
state: done
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# pcm `anfs/tests/pcm-local-env.bats` 2 still fails on main

**Done** (core `375a7ed`, anfs 0.25.2; the test called `cmd_list` directly, which has no `--table`: `cli_call list`, a stale test. edges 8-13, manifest 8, 9, 21, bind 3 (was provision 3), run 11 and toolkit 3 done too, see their entries; pcm's whole suite passes with `ANFS_TESTS_PMM_PCM=1` at core `c4f4e69`): ~~**pcm `anfs/tests/pcm-local-env.bats` 2 still fails on main**~~ (2026-12-15, seen again by
machines/07 at core 6ca4f4b, the file alone): `run cmd_list` directly, status not 0 (already
noted below, "pcm/anfs tests failing on main before machines/03"). The pcm and pmm suites at
6ca4f4b otherwise fail only where already noted: pmm `image-validate.bats` 2, pcm `edges.bats`
8-13, `manifest.bats` 8, 9, 21, `provision.bats` 3, `run.bats` 11, `toolkit.bats` 3. Not
looked into (manifest 8/9, provision 3, run 11 are not in this file before: they fail on main,
the same with 07's changes).

