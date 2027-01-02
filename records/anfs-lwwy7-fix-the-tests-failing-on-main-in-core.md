---
type: item
id: anfs-lwwy7
title: "Fix the tests failing on main in core and stack, at their cause"
kind: task
state: done
unit_id: g3hz3eprph
created_at: "2026-12-21T22:26:58+08:00"
closed_at: "2026-12-21T22:26:58+08:00"
generated: {by: claude-code, at: "2026-12-21T22:10:14+08:00"}
---

# Fix the tests failing on main in core and stack, at their cause

Reproduced alone in a temp HOME (XDG inside, PCM_* unset, `ANFS_TEST_UNSET=CLAUDE`), fixed at the
cause, the files and their neighbours rerun. Core `0ccfd28 6aaee9e 6fbde02 6130788`; stack
`0351f46 a0984bd d38f5eb 61426bf`; both merged to main, nothing pushed.

## Core

- settings 1, 4, 5: `settings.bats` read the code of anfs and ppm from the packages' homes, but
  both live in `distro/` now (on macOS the empty `find` made BSD `xargs` skip the check, so ppm
  passed by accident). The test reads `distro/`; the env files document ANFS_SETUP_CORE_URL,
  ANFS_SRC_OLD_QUIET, PPM_HOME_PLACES, PMM_PROXMOX_CONTAINER_IMAGE and list the internal ones
  (ANFS_SETUP_*, PPM_ROOT, PMM host facts, WSM_SCHEMA).
- config 17: `config list --all` starts with ANFS_LIB and ANFS_PACKAGE_ROOT now; the test no longer
  expects the first row.
- onboard 3: a code bug. `onboard_user_repo_url` read the source lists in a subshell that had not
  set them up (`ppm_user_repo` ran in another); a step saw no repo. Fixed in `distro/lib/ppm/onboard.sh`.
- upgrade-leftovers 4, 5: core/anfs ships `anfs-hooks` since today, and the fixture's dev package
  shipped a file of that name; renamed to `anfs-devtool`.
- pcm-local-env 5: varlock prints `X='local'`; the test accepts the quote.
- runner 7: bare `!` mid-test in ten files (errexit ignores them): now `not`. Running them for real
  showed dvm's nats stub made the public key from the seed's own letters, so "the seed is in no
  record" always failed; the stub reverses it. dvm bus.bats's changed lines are in tests that skip
  on this Mac (no pinned nats); pcm bind and pmm snapshot-project were only parsed (`bats --count`),
  not run.
- work 13: asserted "no anfs on PATH" while the machine's own anfs was on it; the PATH is filtered.
- Neighbour, same cause as the distro move: registry 32, 33, 37 (the ppm stub must be in the distro
  prefix, which anfs and ppm run from) and 43 (config group is declared in `distro/`).

## Stack

- ventoy 3, 4: a code bug; `human_size` used `ls -lh` (macOS: 1B, GNU: 1), so `--json` sizes
  differed by platform. One awk, GNU's form.
- vsm files 2, init 13, and 1password and bitwarden vsm-plugin 1 (they run vsm's suites): a code
  bug; yq 4.55 reports true line numbers, vsm still added the comment lines back. Offset removed
  (needs a yq that counts them: brew's latest).
- obsidian docs 23: a command `tasks` wins over a topic `tasks`, so the topic was unreachable;
  topic renamed `task-lines`. init 13: `ovm new --json` is `{"result":{...}}`, empty null.
- pikvm (1, 11, 17, 26, 29, 31): same result envelope; msd's help is core's sections now.
- portable 4: `cc` is a function since claude 0.2.0; no alias. Also test 6: the rcs under `env -i`
  need ANFS_LIB. Needs the other sources linked in the HOME to run (it skips otherwise).
- git onboard: passes since the core onboard fix.

## Left

- cim: needs iproute2 and GNU stat; no Linux bench at hand here, not run.
- The live stack checkout has an untracked `packages/op/home/...` leftover (op was renamed
  1password); `zsh/bash` helper tests that link every package fail on it there. Not in git, not touched.

## Log

### 2026-12-21

- state: ready → done (claude-code)
