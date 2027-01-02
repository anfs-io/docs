---
type: item
id: anfs-zceo
title: "pcm logs: no public command; 'podman compose --pcm logs' is a zsh function only"
kind: bug
state: done
unit_id: rrj1q1u17g
created_at: "2026-10-23T14:00:00+08:00"
closed_at: "2026-10-22T14:00:00+08:00"
---

Status: fixed in core f54fb97 (2026-10-22)

Package: `core/pcm`

## What was expected

pcm logs [-f] [-s NAME] <service> works from any shell or script, like exec/show

## What happened

Logs need 'podman compose --pcm logs', a function in ~/.config/zsh/pcm.zsh, which fails in non-interactive or bash shells (agents and tools like pt have to source the zsh file)

## Steps to reproduce

bash -c 'podman compose --pcm logs telemetry'

## Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 44aa594 | unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty, unpushed |
| stack | 29e13fb | unpushed |
| core | 4d8cf0e | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.1 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.3.2 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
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
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.0 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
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
2026-10-22T18:09:41-0400 pcm[99278] start: 99278-1792706981 down valkey
2026-10-22T18:09:47-0400 pcm[99278] end: 99278-1792706981 1
2026-10-22T18:09:47-0400 pcm[7230] start: 7230-1792706987 down valkey
2026-10-22T18:09:53-0400 pcm[7230] end: 7230-1792706987 1
```
