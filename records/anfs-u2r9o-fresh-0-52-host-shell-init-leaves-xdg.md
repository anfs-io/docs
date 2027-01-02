---
type: item
id: anfs-u2r9o
title: "Fresh 0.52 host: shell init leaves XDG unset, so zsh writes /zsh; the rc line is never named"
kind: bug
state: done
unit_id: 4s0uotm6r0
name: fable
created_at: "2026-12-29T17:51:56+08:00"
closed_at: "2026-12-29T18:16:10+08:00"
generated: {by: claude, at: "2026-12-29T17:51:56+08:00"}
---

# Fresh 0.52 host: shell init leaves XDG unset, so zsh writes /zsh; the rc line is never named

## Bug

On a fresh 0.52.0 host (the package root layout: `ANFS_PACKAGE_ROOT=~/.local/share/anfs/extensions`, BP1 2026-12-29) a login zsh with `eval "$(anfs shell init zsh)"` prints `mkdir: cannot create directory /zsh` and `anfs_complete:40: no such file or directory: /zsh/completions/_anfs.tmp` for every tool. anfs/zsh's config uses bare `$XDG_STATE_HOME/zsh/history` (10-lib/history.zsh) and `$XDG_DATA_HOME/zsh/completions` (00-env/zsh.zsh), and nothing exports the XDG variables there: in the old layout the home's own files did (this Mac has them), and the root's `.zshenv` is not read (only `ZDOTDIR`).

## Fix

`anfs shell init <shell>` exports the four XDG base directories with their spec defaults when unset (core: every tool reads them), with its test; anfs/zsh also defaults each it uses. And install.sh's closing output, the README and `anfs setup --check`'s shell line name the rc line (`eval "$(anfs shell init zsh)"`), which a fresh install needs and never said.

## Log

### 2026-12-29

- state: draft → done (claude)
- Fixed: anfs shell init exports the four XDG base directories first (spec defaults where unset or empty, a set one kept); anfs/zsh 0.6.1 defaults each XDG it uses, zsrc reloads the package root's bands; install.sh ends with the rc's line (anfs by its path, unless the rc has it), the README shows it for macOS and Debian/Fedora, setup --check's shell row checks the home's rc under a package root (it had read an undefined _login_shell: always n/a). kernel 1b7f4a6a, extensions af1a9ae; tests: shell.bats, onboard.bats, install-brew.bats, setup.bats (8 fails as on main), zsh.bats.
