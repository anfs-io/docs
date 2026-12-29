---
type: item
id: anfs-3x0ts
title: "anfs/zsh: a $ZDOTDIR/.zshenv, so ssh's remote commands find Homebrew and ~/.local/bin"
kind: task
state: dropped
unit_id: cross-platform
name: butter
created_at: "2026-12-28T10:18:53+08:00"
closed_at: "2026-12-28T16:09:44+08:00"
generated: {by: claude-code, at: "2026-12-28T10:18:11+08:00"}
---

# anfs/zsh: a $ZDOTDIR/.zshenv, so ssh's remote commands find Homebrew and ~/.local/bin

**Needs the person:** your go before the merge: the file changes your live shell (every `zsh -c`
reads it). Build and test it on a branch; stop there.

From shebang (anfs-s6ld2) Q6, the person's yes (2026-12-28): its own item.

## Spec

`ssh mac 'cmd'` runs `zsh -c cmd` with sshd's PATH (`/usr/bin:/bin:/usr/sbin:/sbin`).
`~/.zshenv` (anfs/zsh) only sets ZDOTDIR, and there is no `$ZDOTDIR/.zshenv`, so the command finds
macOS's `/bin/bash` 3.2 and not even `~/.local/bin`'s tools. Reproduction:
`env -i HOME=$HOME PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/zsh -c 'command -v pcm; bash --version'`
prints no pcm and bash 3.2.57.

- When zsh starts a non-interactive, non-login shell (`zsh -c`, ssh's remote command), PATH shall
  have Homebrew's bin and sbin and `~/.local/bin` first, in the order `.base.zsh` gives them.
- It shall print nothing (scp and rsync read stdout) and fork at most `brew shellenv` once, behind
  the `HOMEBREW_PREFIX` guard, as `.base.zsh` does.
- An interactive or login shell shall behave as now (`.zprofile`, `.zshrc` and `.base.zsh` run
  after it and keep their order).

## Plan

anfs/zsh ships `home/.config/zsh/.zshenv`: the environment half of `.base.zsh` that has to come
first (XDG, `ensure_path`, Homebrew, `~/.local/bin`), or `.base.zsh` split so both source one file.
Tests in the package's suite: `zsh -c` under `env -i` with a temp HOME finds the floor's bash and
the temp HOME's bin first; nothing on stdout; a login shell's PATH unchanged.

## Log

### 2026-12-28

- state: ready → dropped (claude-code)
- Dropped (the person, 2026-12-28): not needed. Work between machines goes over the bus (mayfly, anfs-nxnc8), ssh's own uses (bootstrap, recovery, configuration) get bash 5 and PATH from fleet's remote-call design (the Ansible eval), interactive logins already read .zshrc, and a hand-typed 'ssh mac pcm list' is to be discouraged anyway: this is automation. The misleading 3.2 message stays its own bug, anfs-v8s0y.
