---
type: item
id: anfs-5y0ck
title: "herdr: its zsh completion calls compdef before compinit (a fresh user: command not found)"
kind: bug
state: done
unit_id: docs-cleanup
name: vole
created_at: "2027-01-01T14:33:12+08:00"
closed_at: "2027-01-01T14:39:11+08:00"
generated: {by: claude, at: "2027-01-01T14:33:13+08:00"}
---

# herdr: its zsh completion calls compdef before compinit (a fresh user: command not found)

Seen on Cherry (a clean macOS, a new user, `install.sh --dev`, 2027-01-01): a new zsh prints `command not found: compdef` twice, from anfs/herdr's `~/.config/sh/20-tools/herdr.sh` lines 67-68 (`compdef _hc_complete hc`, `compdef _precommand hca`).

The snippet calls compdef whenever ANFS_CLI_SHELL is zsh, but compdef exists only after compinit, which a fresh user's shell has not run at 20-tools. This Mac hides it (compinit already ran). herdr's test stubs compdef, so it never saw the real order.

## Log

### 2027-01-01

- state: draft → done (claude): fixed in extensions 5c741a0
- fixed: job vole-fix, extensions 5c741a0 (herdr 0.7.1)
  shell.bats 11/11 (the new real-zsh test among them); packages/herdr/tests 46/47, session-host.bats 35 fails on main too. by claude, 2027-01-01
