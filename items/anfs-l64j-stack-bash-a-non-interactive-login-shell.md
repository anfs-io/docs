---
type: item
id: anfs-l64j
title: "stack/bash: a non-interactive login shell loses ~/.local/bin"
kind: bug
state: done
unit_id: shell-frameworks
created_at: "2026-12-16T05:39:29+08:00"
closed_at: "2026-12-16T07:14:33+08:00"
generated: {by: claude-code, at: "2026-12-16T05:30:25+08:00"}
---

# stack/bash: a non-interactive login shell loses ~/.local/bin

## Spec

Found 2026-12-16 trying anfs-c0gi's option B (a core/debian-13 machine, the toolkit installed by
pmm's `anfs` provisioner, which installs stack/bash with core/system).

stack/bash stows `~/.bash_profile` (`. ~/.bashrc`), and its `.bashrc` starts with
`case $- in *i*) ;; *) return ;; esac`. A login shell reads `~/.bash_profile` first, so Debian's
`~/.profile` (which puts `~/.local/bin` on PATH) is no longer read, and a non-interactive login
shell then gets nothing at all. After the install:

```
su -l pmm -c 'bash -l -c "command -v anfs"'   # nothing; PATH=/usr/local/bin:/usr/bin:/bin:...
```

So `pmm exec <m> -- anfs ...`, `ssh host anfs ...`, a provision step that runs the toolkit as the
user (`su -l <user> -c 'bash -l -s'`, as pmm's anfs provisioner itself does), and cron/systemd
lines through `bash -l` cannot find any tool after the toolkit is installed, though they could
before (Debian's `.profile`). Nor brew's PATH (`/home/linuxbrew/.linuxbrew/bin`: yq) nor mise's: with only `~/.local/bin` added, `anfs install chorus` then failed (anfs-5if9). The trial's step ran the tool through `bash -i -c` instead.

Fix: the login half (PATH and the XDG/ppm variables, the `00-env` band) for every login shell, the
interactive rest behind the `$-` check: e.g. `.bash_profile` loads `~/.profile` or the env band
before `.bashrc`'s interactive guard. A bats test: `bash -l -c 'command -v anfs'` finds it.

## Log

### 2026-12-16

- state: draft → done (claude-code): stack f69a6c3: .bashrc's environment half (XDG, brew, ~/.local/bin, 00-env) runs for every shell, the rest interactive only (su -l -c anfs found the tool on the fresh guest)
