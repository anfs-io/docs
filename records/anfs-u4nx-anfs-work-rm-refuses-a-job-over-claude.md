---
type: item
id: anfs-u4nx
title: "anfs work rm refuses a job over Claude Code's empty .claude/.cc-writes"
kind: bug
state: done
unit_id: n4ok7gfm9t
created_at: "2026-12-16T08:18:28+08:00"
closed_at: "2026-12-16T18:07:50+08:00"
generated: {by: claude-code, at: "2026-12-16T08:18:28+08:00"}
---

# anfs work rm refuses a job over Claude Code's empty .claude/.cc-writes

## Spec

Sapphire 2026-12-16: `anfs work rm fix-r-20261025-1` refused with "files … in no worktree"; the only such file was an empty `.claude/.cc-writes` directory Claude Code leaves behind. It needed `-f -y`. Expected: empty directories (and harness scratch like `.claude/.cc-writes`) don't count as files in no worktree.

## Log

### 2026-12-16

- state: ready → done (claude-code)
- Built (claude-code): anfs-dev 50ba3dd, anfs-dev/dev 0.1.27. `_job_extras` skips a directory
  holding no file once harness scratch (`JOB_SCRATCH`: `.claude/.cc-writes`) is left out; a real
  file beside it still counts. work.bats remove tests pass (one new).
