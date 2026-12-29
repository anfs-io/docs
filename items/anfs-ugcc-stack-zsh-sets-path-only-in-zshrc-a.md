---
type: item
id: anfs-ugcc
title: "stack/zsh sets PATH only in .zshrc: a login non-interactive zsh finds no anfs"
kind: bug
state: done
unit_id: shell-frameworks
created_at: "2026-12-16T01:55:11+08:00"
closed_at: "2026-12-24T17:54:24+08:00"
generated: {by: claude-code, at: "2026-12-16T01:55:10+08:00"}
---

# stack/zsh sets PATH only in .zshrc: a login non-interactive zsh finds no anfs

## Spec

Found 2026-12-16 (the clean macOS 27 VM): `zsh -l -c 'anfs ls'` (login, not interactive: what
`pmm exec` and other scripts run) can't find `anfs` or `ppm`; `zsh -il -c` can. stack/zsh puts
PATH in `.zshrc` only. Fix: PATH (and what tools need to be found) in `.zshenv` or `.zprofile`, the
interactive parts staying in `.zshrc`; check bash's equivalent (`.bash_profile`/`.bashrc`) too.

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-24: done (extensions 9b4c041 and 6bf9694, zsh 0.6.0; kernel 99f60ec3, AGENTS.md's
  shell rules). The base environment and anfs's line moved from `.zshrc` to `.base.zsh`; the new
  `.zprofile` sources it when the shell is not interactive, so `zsh -l -c` gets XDG,
  `~/.local/bin` and Homebrew on PATH (after macOS's path_helper) and the `00-env` band alone
  (core's loader's rule), as anfs/bash's `.bashrc` does for `bash -l -c` (anfs-l64j, already
  done: bash needed nothing). `.zshrc` sources it after its early hook; an interactive login
  shell loads every band once. Both rcs source the `.base.zsh` beside their real path (`%x:A`),
  so a source updated before the reinstall never leaves a `.zshrc` without its `.base.zsh`.
  `packages/zsh/tests/zsh.bats` (3 new cases). A machine has the new files after `ppm install
  --reinstall anfs/zsh` (or the update that brings 0.6.0); until then `zsh -l -c` is as before.
  Not covered: `zsh -c` and ssh's remote command (no login) read `~/.zshenv` alone, as `bash -c`
  reads nothing.
