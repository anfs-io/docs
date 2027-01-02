---
type: item
id: sz90dzelby
title: "Kernel test files failing at main: config, system, resolve, registry, stacks, sources"
kind: bug
state: draft
unit_id: docs-cleanup
name: pike
created_at: "2027-01-02T11:05:09+08:00"
generated: {by: claude, at: "2027-01-02T11:05:10+08:00"}
---

# Kernel test files failing at main: config, system, resolve, registry, stacks, sources

## What

Kernel test files that fail at main, outside jobs too (found by the kettle-fix agent, 2027-01-02,
each file run alone): config.bats 17 (ANFS_JOB with a job at $HOME/work/j: the old jobs location);
system.bats 6 (anfs setup's first line no longer `stm install system -y`); resolve.bats 31, 33 (the
expected kinds list is stale); registry.bats 41 (columns.yml cannot be read), 43, 79, 80 (cxm: the
schema package is not installed), 44 (__schema failed for pcm and pmm), 53 (the demo's help line),
77 (iso: function missing in zsh); stm stacks.bats 50 (the log not empty after a source install);
sources.bats 23 (provides: containers/ is ui only, but main has containers/fleet-ui). Also
distro/lib/anfs/cli.sh:3271 (cli_list_cache) compares the cache path with BATS_*TMPDIR as plain
strings: with a canonical HOME and a linked TMPDIR it skips the list cache quietly.

## Wanted

Each test brought in line with what main does (or main fixed where the test is right), so a fix's
suite has no failures it did not cause.

## Log

### 2027-01-02

- more tests failing at main
  - Also failing at main: core kinds-cache.bats 9, 10, 11 (ppm answers [] or nothing while a manifest declares kinds; manifest_declaring line 133), found by canal-fix, 2027-01-02; dvm.bats 12 ('anfs device is dvm': unknown command device).
