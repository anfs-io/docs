---
type: item
id: anfs-5yyp
title: "anfs agents show prints yq 'default output is now auto' warnings"
kind: bug
state: done
unit_id: 4oxn1ouk65
created_at: "2026-10-24T14:00:00+08:00"
closed_at: "2026-10-24T14:00:00+08:00"
generated: {by: claude-code, at: "2026-12-15T19:56:42+08:00"}
---

Status: fixed in core 6d5753b (2026-10-24)

Package: `core/anfsd`

## What was expected

no yq warnings on stderr

## What happened

every 'yq -p json -r' in anfs-agents (lines 244-254, show) logs level=WARN 'yq default output is now auto ... use -oy'; about 9 lines per show

## Steps to reproduce

anfs agents show <id>   # with yq 4.48+; fix: add -o json (or -oy) to each yq -p json -r call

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
2026-10-24T15:37:27-0400 wsm[80431] start: 80431-1792870647 listen --hook --max 86340s --claim 01a16f67-e5ad-7066-a020-eb93478d090b coordinator
2026-10-24T15:37:59-0400 wsm[80431] end: 80431-1792870647 1
2026-10-24T15:38:01-0400 anfs[84218] start: 84218-1792870681 report status r-20261024-1
2026-10-24T15:38:01-0400 anfs[84218] end: 84218-1792870681 1
2026-10-24T15:37:58-0400 wsm[84050] start: 84050-1792870678 listen --hook --max 86340s --claim 01a16f67-e5ad-7066-a020-eb93478d090b coordinator
2026-10-24T15:38:08-0400 wsm[84050] end: 84050-1792870678 1
2026-10-24T10:19:01-0400 anfs[88066] start: 88066-1792851541 events ls -f --all --type r* --since 2026-10-24T14:19:01
2026-10-24T15:38:12-0400 anfs[88066] end: 88066-1792851541 1
2026-10-24T10:18:52-0400 anfs[87689] start: 87689-1792851532 events ls -f --all --type r*
2026-10-24T15:38:12-0400 anfs[87689] end: 87689-1792851532 1
2026-10-24T15:38:30-0400 anfs[85119] start: 85119-1792870710 report check
2026-10-24T15:38:31-0400 anfs[85119] end: 85119-1792870710 1
2026-10-24T15:38:14-0400 wsm[84551] start: 84551-1792870694 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T15:38:42-0400 wsm[84551] end: 84551-1792870694 2
2026-10-24T15:38:08-0400 wsm[84435] start: 84435-1792870688 listen --hook --max 86340s --claim 01a16f67-e5ad-7066-a020-eb93478d090b coordinator
2026-10-24T15:38:42-0400 wsm[84435] end: 84435-1792870688 1
2026-10-24T15:38:42-0400 wsm[85528] start: 85528-1792870722 listen --hook --max 86340s --claim 01a16f67-e5ad-7066-a020-eb93478d090b coordinator
2026-10-24T15:39:46-0400 wsm[85528] end: 85528-1792870722 1
2026-10-24T15:38:46-0400 wsm[85703] start: 85703-1792870726 listen --hook --max 86340s --claim 01a16ef3-2b28-741b-91ff-2c375094aea9 coordinator
2026-10-24T15:40:22-0400 wsm[85703] end: 85703-1792870726 2
```
