---
type: item
id: anfs-u2r9o
title: "Fresh 0.52 host: shell init leaves XDG unset, so zsh writes /zsh; the rc line is never named"
kind: bug
state: draft
unit_id: setup
name: blossom
created_at: "2026-12-29T17:51:56+08:00"
generated: {by: claude, at: "2026-12-29T17:51:56+08:00"}
---

# Fresh 0.52 host: shell init leaves XDG unset, so zsh writes /zsh; the rc line is never named

## Bug

On a fresh 0.52.0 host (the package root layout: `ANFS_PACKAGE_ROOT=~/.local/share/anfs/extensions`, BP1 2026-12-29) a login zsh with `eval "$(anfs shell init zsh)"` prints `mkdir: cannot create directory /zsh` and `anfs_complete:40: no such file or directory: /zsh/completions/_anfs.tmp` for every tool. anfs/zsh's config uses bare `$XDG_STATE_HOME/zsh/history` (10-lib/history.zsh) and `$XDG_DATA_HOME/zsh/completions` (00-env/zsh.zsh), and nothing exports the XDG variables there: in the old layout the home's own files did (this Mac has them), and the root's `.zshenv` is not read (only `ZDOTDIR`).

## Fix

`anfs shell init <shell>` exports the four XDG base directories with their spec defaults when unset (core: every tool reads them), with its test; anfs/zsh also defaults each it uses. And install.sh's closing output, the README and `anfs setup --check`'s shell line name the rc line (`eval "$(anfs shell init zsh)"`), which a fresh install needs and never said.
