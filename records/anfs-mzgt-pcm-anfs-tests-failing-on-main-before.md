---
type: item
id: anfs-mzgt
title: "pcm/anfs tests failing on main before machines/03"
kind: bug
state: done
unit_id: 4s0uotm6r0
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-14T14:00:00+08:00"
---

# pcm/anfs tests failing on main before machines/03

**Done** (core `375a7ed`, anfs 0.25.2: manifest's resize test expects 77, the contract since setup/01; toolkit's runner is a script (pcm execs it); pcm-local-env uses `cli_call list`; all stale tests): ~~**pcm/anfs tests failing on main before machines/03**~~ (2026-12-14, core 7473942, seen again at
c2ab284): `packages/pcm/tests/manifest.bats` 20 ("machine resize: running containers and no
terminal, without -y: nothing done") expects 1 and gets another status; `toolkit.bats` 3
("macOS: compose runs with the grant's token in its environment") runs `compose_run a/ui`, which
exits 127 (command not found: the `showenv` RUNNER, or varlock, is not there under the test);
`packages/anfs/tests/pcm-local-env.bats` 2 runs `cmd_list` directly rather than `cli_call list`,
and fails. pcm's suites are off by default (ANFS_TESTS_PMM_PCM), so nobody saw them.

