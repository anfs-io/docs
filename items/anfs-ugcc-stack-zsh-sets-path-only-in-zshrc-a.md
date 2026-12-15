---
type: item
id: anfs-ugcc
title: "stack/zsh sets PATH only in .zshrc: a login non-interactive zsh finds no anfs"
kind: bug
state: ready
unit: shell-frameworks
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T01:55:10+08:00"}
---

# stack/zsh sets PATH only in .zshrc: a login non-interactive zsh finds no anfs

## Spec

Found 2026-12-16 (the clean macOS 27 VM): `zsh -l -c 'anfs ls'` (login, not interactive: what
`pmm exec` and other scripts run) can't find `anfs` or `ppm`; `zsh -il -c` can. stack/zsh puts
PATH in `.zshrc` only. Fix: PATH (and what tools need to be found) in `.zshenv` or `.zprofile`, the
interactive parts staying in `.zshrc`; check bash's equivalent (`.bash_profile`/`.bashrc`) too.
