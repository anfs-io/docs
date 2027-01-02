---
type: item
id: 0ric1quwe8
title: "Kernel tests under agm job run fail at main: seed_kinds sees /private/tmp against /tmp"
kind: bug
state: done
unit_id: docs-cleanup
name: kettle
created_at: "2027-01-02T06:54:40+08:00"
closed_at: "2027-01-02T11:04:59+08:00"
generated: {by: claude, at: "2027-01-02T06:54:40+08:00"}
---

# Kernel tests under agm job run fail at main: seed_kinds sees /private/tmp against /tmp

## What

Under `agm job run`, many kernel test files fail at main as well: `seed_kinds` reports "/private/tmp/anfs-job-501-<n>/... is not in the test's temp directory". A job's TMPDIR is `/tmp/anfs-job-...`, and `/tmp` is a link to `/private/tmp` on macOS, so the canonical path and the test's check disagree. Seen by the fix-056be652 agent on wsm/tests/reserved.bats (2027-01-02); it makes a job's fix suite fail widely for a reason unrelated to the change.

## Wanted

The check compares canonical paths (or the job sets TMPDIR canonical), with a test run under a linked TMPDIR.

## Log

### 2027-01-02

- state: draft → done (claude): kernel 583e3ea2
- fixed in kernel 583e3ea2
  - fixed: job kettle-fix, kernel 583e3ea2: seed_kinds compares canonical paths (packages/core/tests/kinds.bash); new kinds-seed.bats 5/5 (2 s), wsm reserved.bats 4/4 (5 s), rerun by the coordinator after rebase. Also affected outside jobs (macOS /var/folders is a link). By: claude (coordinator), 2027-01-02.
