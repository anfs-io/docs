---
type: item
id: anfs-83wb
title: "bare 'anfs inbox' prints nothing and exits 0"
kind: bug
state: done
unit_id: 4oxn1ouk65
created_at: "2026-10-24T14:00:00+08:00"
closed_at: "2026-10-24T14:00:00+08:00"
generated: {by: claude-code, at: "2026-12-15T19:56:42+08:00"}
---

Status: fixed in core 2a25193 (2026-10-24)

Package: `core/anfs`

## What was expected

the usage/help, as bare 'anfs agents' prints (or the list, like 'anfs inbox ls')

## What happened

no output on stdout or stderr; exit 0 — indistinguishable from an empty inbox

## Steps to reproduce

anfs inbox; echo $?   # prints only 0. Compare: anfs agents  # prints usage

## Diagnostics

- anfs: 0.2.19
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 005186c | unpushed |
| anfs-admin | 4413964 | clean |
| lgat | 9d5542b | unpushed |
| roteoh | a9ec35b | clean |
| cnfs | b0fbeb5 | dirty, unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty |
| stack | d53e415 | dirty |
| core | 0eb40c8 | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.18 |
| cnfs/rails | 0.1.4 |
| core/anfs | 0.2.19 |
| core/anfsd | 0.3.3 |
| core/nats | 0.1.1 |
| core/node | 0.1.0 |
| core/pcm | 0.4.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.9 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.13 |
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
2026-10-24T15:22:45-0400 wsm[48845] start: 48845-1792869765 install cnfs/orig
2026-10-24T15:22:46-0400 wsm[48845] end: 48845-1792869765 1
2026-10-24T15:06:34-0400 wsm[63911] start: 63911-1792868794 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T15:23:44-0400 wsm[63911] end: 63911-1792868794 1
2026-10-24T15:29:54-0400 pikvm[57836] error: cannot connect to root@pikvm
2026-10-24T15:33:37-0400 wsm[66939] start: 66939-1792870417 leases ls
2026-10-24T15:33:37-0400 wsm[66939] end: 66939-1792870417 64
2026-10-24T15:33:28-0400 wsm[66785] start: 66785-1792870408 listen --hook --max 86340s --claim 01a16f67-5f1f-76fa-b55c-1484476834df coordinator
2026-10-24T15:33:45-0400 wsm[66785] end: 66785-1792870408 143
2026-10-24T15:33:55-0400 pikvm[68062] error: cannot connect to root@pikvm
2026-10-24T15:34:02-0400 wsm[68280] start: 68280-1792870442 listen --hook --max 86340s --claim 01a16f67-e5ad-7066-a020-eb93478d090b coordinator
2026-10-24T15:34:12-0400 wsm[68280] end: 68280-1792870442 1
2026-10-24T15:35:27-0400 wsm[70661] start: 70661-1792870527 lease sl
2026-10-24T15:35:27-0400 wsm[70661] end: 70661-1792870527 64
2026-10-24T15:35:17-0400 wsm[70497] start: 70497-1792870517 listen --hook --max 86340s --claim 01a16f69-0916-7293-b396-b1cb548ff8d8 coordinator
2026-10-24T15:35:52-0400 wsm[70497] end: 70497-1792870517 143
2026-10-24T15:34:11-0400 wsm[68564] start: 68564-1792870451 listen --hook --max 86340s --claim 01a16f67-e5ad-7066-a020-eb93478d090b coordinator
2026-10-24T15:37:28-0400 wsm[68564] end: 68564-1792870451 1
```
