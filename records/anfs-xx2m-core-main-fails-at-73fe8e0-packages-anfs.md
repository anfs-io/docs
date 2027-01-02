---
type: item
id: anfs-xx2m
title: "core main fails at 73fe8e0: packages/anfs/tests/shell-lib.bats (14 tests)"
kind: bug
state: done
unit_id: 88snwjneq8
created_at: "2026-12-15T19:57:24+08:00"
closed_at: "2026-12-17T00:21:39+08:00"
generated: {by: claude-code, at: "2026-12-15T19:56:44+08:00"}
---

Status: open

Package: `core/anfs`

The full suite failed on core's main at 73fe8e07ddff2e7cf9c69469e2e2c4af3df5a463 (anfsd's post-merge run, after source.updated 01a278bb-54a5-7f29-866a-a18177299636).

Summary: `1209 passed, 14 failed, 78 files (pmm and pcm off), 8 at a time, 540s`

Failing tests:

- `packages/anfs/tests/shell-lib.bats`: anfs_complete: an anfs tool is regenerated when lib/anfs/cli.sh or its own completion.sh is newer
- `packages/anfs/tests/shell-events.bats`: handlers run in registration order, with the args
- `packages/anfs/tests/shell-events.bats`: registering twice is once, and keeps the first position
- `packages/anfs/tests/shell-events.bats`: anfs_off unregisters one handler and leaves the others in order
- `packages/anfs/tests/shell-events.bats`: a before-event (…ing) stops at the first failing handler and returns its status
- `packages/anfs/tests/shell-events.bats`: an after-event runs every handler, ignores failures and returns 0
- `packages/anfs/tests/shell-events.bats`: a handler changes the emitting function's locals (the ssh pattern)
- `packages/anfs/tests/shell-events.bats`: --once: a later anfs_on is called at once, with the args, spaces and quotes intact
- `packages/anfs/tests/shell-events.bats`: sourcing the library again keeps registrations and --once events
- `packages/anfs/tests/shell-events.bats`: an invalid event name is refused with status 2
- `packages/anfs/tests/shell-events.bats`: a handler that is not a function is skipped, with one warning per name
- `packages/ppm/tests/exit-trap.bats`: a suite that sources core.sh reports a failing test as not ok, and runs the rest
- `packages/anfs/tests/registry.bats`: lists: completion gives up on a run after 2 s: the stale cache, or nothing
- `packages/anfsd/tests/inbox.bats`: the toolkit API: ls and show are reads; approve, refuse, redispatch and dismiss refused under --grant read

Command: `packages/anfs/tests/all --slow --rerun --no-timing` in a scratch checkout of 73fe8e0. The output: `/Users/roberto/.local/state/anfsd/post-merge/core/73fe8e07ddff2e7cf9c69469e2e2c4af3df5a463/output.log`

## Diagnostics

- anfs: 0.26.0
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | e16c6c6 | clean |
| anfs-admin | 4413964 | clean |
| lgat | 2d13820 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 7c35fd9 | clean |
| rws | 857dc99 | clean |
| user | fa1e94c | clean |
| stack | 625903f | clean |
| core | 73fe8e0 | clean |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.18 |
| cnfs/rails | 0.1.4 |
| core/anfs | 0.2.19 |
| core/anfsd | 0.3.3 |
| core/nats | 0.1.2 |
| core/node | 0.1.0 |
| core/pcm | 0.4.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.10 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.14.0 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| roteoh/tmuxinator | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.2 |
| stack/bash | 0.1.1 |
| stack/beads | 0.1.0 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/go | 0.1.0 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.7.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/orca | 0.1.0 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.1 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.3 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-12-15T14:42:03+0800 wsm[77699] start: 77699-1797316923 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T14:45:06+0800 wsm[77699] end: 77699-1797316923 1
2026-12-15T14:45:05+0800 wsm[81164] start: 81164-1797317105 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T14:46:55+0800 wsm[81164] end: 81164-1797317105 1
2026-12-15T14:46:54+0800 wsm[83178] start: 83178-1797317214 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T14:51:04+0800 wsm[83178] end: 83178-1797317214 1
2026-12-15T14:51:03+0800 wsm[87053] start: 87053-1797317463 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T14:55:59+0800 wsm[87053] end: 87053-1797317463 1
2026-12-15T14:55:58+0800 wsm[92219] start: 92219-1797317758 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T15:01:30+0800 wsm[92219] end: 92219-1797317758 1
2026-12-15T15:01:30+0800 wsm[98998] start: 98998-1797318090 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T15:03:10+0800 wsm[98998] end: 98998-1797318090 1
2026-12-15T15:03:10+0800 wsm[309] start: 309-1797318190 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T15:05:55+0800 wsm[309] end: 309-1797318190 1
2026-12-15T15:05:54+0800 wsm[4159] start: 4159-1797318354 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T15:08:55+0800 wsm[4159] end: 4159-1797318354 1
2026-12-15T15:08:54+0800 wsm[6860] start: 6860-1797318534 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T16:04:11+0800 wsm[6860] end: 6860-1797318534 1
2026-12-15T16:04:11+0800 wsm[61987] start: 61987-1797321851 listen --hook --max 86340s --claim 01a21c1e-b46f-71af-a173-cd1b28ee7c72 coordinator
2026-12-15T16:11:21+0800 wsm[61987] end: 61987-1797321851 1
```

## Note (2026-12-15)

Failed again on core's main at 159e43eef15c5358fbdf329618566301cd432083 (anfsd's post-merge run).

Summary: `1233 passed, 14 failed, 79 files (pmm and pcm off), 8 at a time, 510s`

Failing tests:

- `packages/anfs/tests/registry.bats`: lists: completion gives up on a run after 2 s: the stale cache, or nothing
- `packages/anfsd/tests/inbox.bats`: the toolkit API: ls and show are reads; approve, refuse, redispatch and dismiss refused under --grant read
- `packages/anfs/tests/shell-events.bats`: handlers run in registration order, with the args
- `packages/anfs/tests/shell-events.bats`: registering twice is once, and keeps the first position
- `packages/anfs/tests/shell-events.bats`: anfs_off unregisters one handler and leaves the others in order
- `packages/anfs/tests/shell-events.bats`: a before-event (…ing) stops at the first failing handler and returns its status
- `packages/anfs/tests/shell-events.bats`: an after-event runs every handler, ignores failures and returns 0
- `packages/anfs/tests/shell-events.bats`: a handler changes the emitting function's locals (the ssh pattern)
- `packages/anfs/tests/shell-events.bats`: --once: a later anfs_on is called at once, with the args, spaces and quotes intact
- `packages/anfs/tests/shell-events.bats`: sourcing the library again keeps registrations and --once events
- `packages/anfs/tests/shell-events.bats`: an invalid event name is refused with status 2
- `packages/anfs/tests/shell-events.bats`: a handler that is not a function is skipped, with one warning per name
- `packages/anfs/tests/shell-lib.bats`: anfs_complete: an anfs tool is regenerated when lib/anfs/cli.sh or its own completion.sh is newer
- `packages/ppm/tests/exit-trap.bats`: a suite that sources core.sh reports a failing test as not ok, and runs the rest

The output: `/Users/roberto/.local/state/anfsd/post-merge/core/159e43eef15c5358fbdf329618566301cd432083/output.log`

## Log

### 2026-12-17

- state: ready → done (claude-code)

### 2026-12-15

One of the 14 failing tests, inbox.bats's toolkit API test, is [anfs-jn9z](anfs-jn9z-core-anfsd-inbox-bats-the-toolkit-api.md),
found on this Mac the same day.

- 2026-12-17: Stale: shell-lib.bats and shell-events.bats pass on core main (c9f94a5, temp HOME); nothing left.
