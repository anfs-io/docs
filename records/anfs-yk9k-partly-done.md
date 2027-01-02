---
type: item
id: anfs-yk9k
title: "Partly done"
kind: idea
state: done
unit_id: vyc5p2ov6a
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-17T00:21:41+08:00"
---

# Partly done

**Partly done** (core 3fc21a7): pmm-runtime.bats 6: the test sourced pmm's libraries but not
`project.sh`, where 07 put `mach_flat` (the Host line was `Host ` and an error); it sources it
now. runner.bats (7 by name: "no test line starts with a bare !") is not pmm's: tool.bats' two
lines are `not` now (and one was a check that always passed: the generated plain tool's tests do
say "installed", in a comment; it looks for an install test now); the others' were made `not`
by core 375a7ed, and runner.bats passes at 3fc21a7. exit-trap.bats not looked into. Was:
**Three core tests fail on main in a temp HOME/XDG run of `tests/all`** (2026-12-14, found by
cli/07, core 55262f2 and after): runner.bats 7 (bare `!` test lines in log.bats 287, pins.bats
70-84, wsm skills.bats 375), pmm-runtime.bats 6 (`ssh_config_write`: no `Host web1`), ppm
exit-trap.bats 1 (a 60 s timeout; passes run alone with the person's HOME). Not looked into.

- 2026-12-17: Finished: runner.bats 7 passes after core 5d4ddf7 (five new bare ! lines made not); pmm-runtime.bats (6/6) and ppm exit-trap.bats (3/3) pass.

## Log

### 2026-12-17

- state: draft → done (claude-code)
