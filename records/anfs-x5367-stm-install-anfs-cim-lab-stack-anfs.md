---
type: item
id: anfs-x5367
title: "stm install anfs/cim-lab: stack anfs/system not found from extensions"
kind: bug
state: done
unit_id: g3hz3eprph
name: bluegrass
created_at: "2026-12-30T01:40:32+08:00"
closed_at: "2026-12-30T04:54:09+08:00"
generated: {by: claude, at: "2026-12-30T01:40:33+08:00"}
---

# stm install anfs/cim-lab: stack anfs/system not found from extensions

Report 9e6ff27d from rws/technical (2026-12-29T17:39Z): on 0.52.0, fresh Debian 13 (BP1), `stm install anfs/cim-lab` fails: stack 'anfs/system' not found (needed by anfs/cim-lab: a stack depends on its own source or a lower-priority one). anfs/system is installed, in anfs/kernel, which `anfs source list` puts above anfs/extensions, cim-lab's source. The rule (stm tests/stacks.bats:223, core resolve.bats:97) lets a dependency resolve to the same or a lower-priority source; the kernel, the base every source builds on, should be reachable from extensions: either the sources' order gives the kernel the wrong priority, or the check reads it the wrong way. rws installs the stack's packages with ppm meanwhile.

## Log

### 2026-12-30

- state: draft → done (claude): fixed by 9e6ff27d, bc4dab0f
- fixed: job bluegrass-fix, kernel bc4dab0f (stm's stack_find passes the dependent's index as own, as ppm's resolve does: a stack reaches any of its own organisation's sources), merged ff-only; its test passes; stacks.bats 50/51 (test 50 fails on main too).
