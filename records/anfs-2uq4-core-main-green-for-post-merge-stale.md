---
type: item
id: anfs-2uq4
title: "Core main green for post-merge: stale tests and what fails only under anfsd's run"
kind: task
state: done
unit_id: 88snwjneq8
created_at: "2026-12-17T14:56:10+08:00"
generated: {by: claude-code, at: "2026-12-17T14:55:19+08:00"}
---

# Core main green for post-merge: stale tests and what fails only under anfsd's run

## Spec

anfsd's post-merge runs core's whole suite after main moves and files a report per failure, for a
dispatched agent; a main that already fails buries new breakage. Its last record (066a667,
2026-12-15) listed inbox.bats 9, exit-trap.bats 1, registry.bats 68, shell-lib.bats 3 and
shell-events.bats 1-10; the items named anfsd.bats 1-6, settings.bats 1, 2, 4, isolation.bats 9,
upgrade-leftovers.bats 4, 5 and registry.bats 40. Each fixed at its root.

**Done when:** each of those files, and every test file changed since 066a667 (pmm and pcm off),
passes alone under post-merge's conditions: a temp HOME, BATS_TEST_TIMEOUT=60, no HOMEBREW_PREFIX.

## Log

### 2026-12-17

Landed core@c737635 (core/anfs 0.42.0, ppm 0.16.0, anfsd 0.10.0, pmm 0.13.2). Causes:
- anfsd.bats 1-6: the fixture hard-coded v0.5.0; pins.yml pins v0.6.1. Reads the version from
  pins.yml; test 6 checks repo, asset and bin and that the version is a v* tag (anfs-lfmr).
- settings.bats 1, 2, 4: ANFS_LOCK_WHY (files.sh's out-value) and ANFS_WORK_TMP (env only, as
  ANFS_WORK_HOME) under anfs.env's Internal; PPM_APT_LOCK_WAIT, PMM_SSH, PMM_RSYNC,
  PMM_REMOTE_PMM, PMM_REMOTE_PATH documented as settings (anfs-lfmr).
- isolation.bats 9: ppm's check.bats lacked the two unset lines (anfs-dmui).
- upgrade-leftovers.bats 4, 5: matched the link against `*core/packages/...`; now `-ef` this
  checkout's file, whatever the worktree is named (seen in anfs-ycgo).
- registry.bats 40, 41, 76 (new since anfs-7834 and anfs-f03d): ppm check's column was STATE
  (now STATUS: --json `.status`, `--status=`); anfs work's summaries ran on without a blank line;
  anfs work show and anfs agents status were not detail views (now --detail, with --json);
  anfs work list's JOB BRANCH REPOS STATUS NUMBER added to the lists that are not of resources.
- registry.bats 68 (anfs-9690): _cli_list_refresh waited 100 sleeps of 0.02 s, which a loaded
  host stretches past the slow list; now 2 s by EPOCHREALTIME. Not reproduced here.
- inbox.bats 9: an answer through `anfs rpc` passes --json on to anfsd (the code is right).
- exit-trap.bats 1, and anfs-work.bats 22 (new): under tests/all's BATS_TEST_TIMEOUT=60 bats
  starts a timer per test; the nested bats's held run's output, and a bare `wait` waited for it.
  The inner run drops the variable; the job test waits for its own pids.
- shell-events.bats 1-10, shell-lib.bats 3: anfsd has no HOMEBREW_PREFIX, so setup's last
  command `[ -x ... ] && BASH5=...` failed setup; and BASH5=bash under `env -i` was macOS's 3.2.
  Now `BASH5=$(command -v bash)` and an if.
- **Decided:** ppm check's JSON key `state` became `status` (no consumer found in core, stack,
  anfs-dev, runtime), so ppm's minor version moved.
- Flaky on the 066a667 run, passed on its rerun and alone here: rpc.bats 25, lease.bats 2, 8, 15.
