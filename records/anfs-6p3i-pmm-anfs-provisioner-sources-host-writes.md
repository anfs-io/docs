---
type: item
id: anfs-6p3i
title: "pmm anfs provisioner (sources: host) writes user.list as a file; a source's anfs layer shipping…"
kind: bug
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-15T19:57:24+08:00"
generated: {by: claude-code, at: "2026-12-15T19:56:44+08:00"}
---

Status: open

Package: `core/pmm`

## What was expected

a sources: host image build installs the toolkit when a user source has an anfs layer that ships .config/anfs/user.list (rws/anfs, user/anfs: the --repo customization pattern)

## What happened

the provisioner's run step writes ~/.config/anfs/user.list as a plain file, then install.sh's anfs install system links every anfs layer: 'WARNING! stowing rws/anfs would cause conflicts: existing target is in the way (a file): .config/anfs/user.list', all operations aborted; core/pcm psm wsm podman node varlock failed; step exits 69. Log: ~/.local/state/pmm/logs/lgat-solana-arm64/provision.log line 1203

## Steps to reproduce

host sources include rws (packages/anfs/home/.config/anfs/user.list). An image with provision/50-toolkit.anfs = 'sources: host'. pmm image build <image>  (here lgat/lgat-solana; anfs-dev/anfs-dev should hit the same). Possible fix: pass install.sh --sources (it links local checkouts and needs no user.list), or write user.list only when no installed source's anfs layer ships one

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
| lgat | 8dd08e8 | unpushed |
| roteoh | a9ec35b | clean |
| cnfs | 7c35fd9 | clean |
| rws | 857dc99 | clean |
| user | fa1e94c | clean |
| stack | 4b0eea8 | unpushed |
| core | 73fe8e0 | clean |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.24 |
| cnfs/rails | 0.1.9 |
| core/anfs | 0.26.0 |
| core/anfsd | 0.4.0 |
| core/nats | 0.1.2 |
| core/node | 0.1.2 |
| core/pcm | 0.12.1 |
| core/pmm | 0.7.0 |
| core/podman | 0.1.4 |
| core/ppm | 0.11.2 |
| core/psm | 0.5.2 |
| core/qemu | 0.1.2 |
| core/varlock | 0.1.4 |
| core/wsm | 0.17.0 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| roteoh/tmuxinator | 0.1.0 |
| rws/anfs | 0.1.2 |
| rws/git | 0.1.0 |
| rws/ssh | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.2 |
| stack/bash | 0.2.1 |
| stack/beads | 0.1.0 |
| stack/claude | 0.1.7 |
| stack/cli | 0.1.3 |
| stack/firstmate | 0.1.5 |
| stack/fnox | 0.4.7 |
| stack/ghostty | 0.1.3 |
| stack/git | 0.4.1 |
| stack/go | 0.1.2 |
| stack/herdr-tui | 0.2.0 |
| stack/herdr | 0.3.0 |
| stack/nvim | 0.1.9 |
| stack/obsidian | 0.9.1 |
| stack/oh-my-zsh | 0.1.1 |
| stack/op | 0.1.5 |
| stack/opencode | 0.2.1 |
| stack/orca | 0.1.0 |
| stack/pi | 0.1.5 |
| stack/pikvm | 0.3.0 |
| stack/python | 0.1.3 |
| stack/rails | 0.1.5 |
| stack/remotefs | 0.3.1 |
| stack/ruby | 0.1.7 |
| stack/ssh | 0.3.0 |
| stack/surfpool | 0.1.0 |
| stack/tmux | 0.1.3 |
| stack/ventoy | 0.5.0 |
| stack/zsh | 0.3.0 |
| user/anfs | 0.1.1 |
| user/claude | 0.1.0 |
| user/fnox | 0.1.1 |
| user/git | 0.1.2 |
| user/pjm | 0.1.3 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-12-15T16:44:49+0800 pmm[57098] start: 57098-1797324289 help A
2026-12-15T16:44:49+0800 pmm[57098] end: 57098-1797324289 64
2026-12-15T16:44:49+0800 pmm[57117] start: 57117-1797324289 help A
2026-12-15T16:44:49+0800 pmm[57117] end: 57117-1797324289 64
2026-12-15T16:30:03+0800 wsm[39735] start: 39735-1797323403 listen --hook --max 86340s --claim 01a278ce-f586-71a9-be41-82306c63a0ed coordinator
2026-12-15T16:45:33+0800 wsm[39735] end: 39735-1797323403 1
2026-12-15T16:45:32+0800 wsm[59031] start: 59031-1797324332 listen --hook --max 86340s --claim 01a278ce-f586-71a9-be41-82306c63a0ed coordinator
2026-12-15T16:51:09+0800 wsm[59031] end: 59031-1797324332 1
2026-12-15T16:39:55+0800 wsm[51446] start: 51446-1797323995 listen --hook --max 86340s --claim 01a278cd-febc-7775-b012-43a8144c8dfa coordinator
2026-12-15T16:56:01+0800 wsm[51446] end: 51446-1797323995 1
2026-12-15T16:56:00+0800 wsm[74400] start: 74400-1797324960 listen --hook --max 86340s --claim 01a278cd-febc-7775-b012-43a8144c8dfa coordinator
2026-12-15T16:57:40+0800 wsm[74400] end: 74400-1797324960 1
2026-12-15T16:58:01+0800 pmm[79176] start: 79176-1797325081 image build lgat-solana
2026-12-15T16:58:40+0800 pmm[79176] end: 79176-1797325081 130
2026-12-15T16:51:09+0800 wsm[65132] start: 65132-1797324669 listen --hook --max 86340s --claim 01a278ce-f586-71a9-be41-82306c63a0ed coordinator
2026-12-15T16:59:09+0800 wsm[65132] end: 65132-1797324669 1
2026-12-15T17:02:56+0800 pmm[82489] error: 50-toolkit.anfs failed; the whole output is in ~/.local/state/pmm/logs/lgat-solana-arm64/provision.log
2026-12-15T16:58:55+0800 pmm[82489] start: 82489-1797325135 image build lgat-solana
2026-12-15T17:02:56+0800 pmm[82489] end: 82489-1797325135 1
```

## Log

### 2026-12-15

Landed in core@066a667 (pmm 0.9.1), on core@a9a5f44: the fix cherry-picked from core@159e43e,
which is b9e6f3f recovered from the other Mac's reflog and pushed to anfs-io/system's branch
`r-20261215-2-fix`. Host mode copies the host's sources to the guest's
`~/.local/share/anfs/host-sources/` and runs `install.sh --sources` (and `--repo`, which may name
a host source's alias); no `user.list` is written. The pick onto main (cloud-init's pmm 0.9.0 and
after) had no conflicts; 066a667 bumps pmm to 0.9.1 and updates `pmm help definition`. Tests:
pmm's provision.bats, image-sources.bats, image-validate.bats and anfs's install-sources.bats
pass. Not pushed; the branch `r-20261215-2-fix` can go once main is.

Reopened. anfsd's report sink recorded it fixed in core b9e6f3f ("the provisioner predated
install.sh --sources; it now passes --sources and --repo instead of writing user.list, and the
docs say so"; other Mac, docs 62d9020), then open again (2e3fdc4). b9e6f3f is not in this Mac's
core checkout.
