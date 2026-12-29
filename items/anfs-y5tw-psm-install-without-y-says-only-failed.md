---
type: item
id: anfs-y5tw
title: "psm install without -y says only 'failed' when it cannot prompt"
kind: bug
state: dropped
created_at: "2026-10-25T14:00:00+08:00"
closed_at: "2026-12-16T16:14:49+08:00"
generated: {by: claude-code, at: "2026-12-15T19:56:43+08:00"}
---

Status: closed

Package: `core/psm`

## What was expected

psm install <spec> with no TTY either installs or says it needs -y (or -y to confirm)

## What happened

'psm: skills add ~/.local/share/anfs/sources/core/skills failed' and 'Sources: 0 synced, 0 up to date, 1 failed'; with -y the same install works

## Steps to reproduce

From a non-interactive shell: psm install core/anfs-interactions </dev/null

## Diagnostics

- anfs: 0.2.19
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 30a28ab | unpushed |
| anfs-admin | 4413964 | clean |
| lgat | 9d5542b | unpushed |
| roteoh | a9ec35b | clean |
| cnfs | b0fbeb5 | dirty, unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty |
| stack | 9910c77 | dirty, unpushed |
| core | f2dc1ab | unpushed |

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
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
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
2026-10-24T22:36:57-0400 wsm[35015] start: 35015-1792895817 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T22:44:57-0400 wsm[35015] end: 35015-1792895817 1
2026-10-24T22:44:56-0400 wsm[98729] start: 98729-1792896296 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T23:08:36-0400 wsm[98729] end: 98729-1792896296 1
2026-10-24T23:08:36-0400 wsm[11796] start: 11796-1792897716 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T23:14:44-0400 wsm[11796] end: 11796-1792897716 1
2026-10-24T23:14:44-0400 wsm[62138] start: 62138-1792898084 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T23:15:07-0400 wsm[62138] end: 62138-1792898084 1
2026-10-24T23:15:07-0400 wsm[95638] start: 95638-1792898107 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T23:16:10-0400 wsm[95638] end: 95638-1792898107 1
2026-10-24T23:19:13-0400 psm[55956] start: 55956-1792898353 install core/anfs-interactions
2026-10-24T23:19:14-0400 psm[55956] end: 55956-1792898353 1
2026-10-24T23:19:18-0400 psm[56556] start: 56556-1792898358 install core/anfs-interactions -v
2026-10-24T23:19:18-0400 psm[56556] end: 56556-1792898358 64
2026-10-24T23:19:18-0400 psm[56580] start: 56580-1792898358 --help
2026-10-24T23:19:18-0400 psm[56580] end: 56580-1792898358 141
2026-10-24T23:16:10-0400 wsm[35311] start: 35311-1792898170 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T23:19:49-0400 wsm[35311] end: 35311-1792898170 1
2026-10-24T22:25:56-0400 wsm[21183] start: 21183-1792895156 listen --hook --max 86340s --claim 01a16f6a-5cde-7b4b-876b-87249f12947b coordinator
2026-10-24T23:20:03-0400 wsm[21183] end: 21183-1792895156 1
```

**Log:** 2026-12-16: closed (solana-spike, relaying the person): does not reproduce at core f2dc1ab with skills 1.7.4; no pin wanted; inbox item 9d68e730 dismissed on Sapphire. A text-only report from before the records, so `anfs report close` cannot find it (anfs-hsj3).

## Log

### 2026-12-16

- state: ready → dropped (claude-code)
