---
type: item
id: anfs-zrmp0
title: "anfs source path and cd: a source's clone directory, and the shell's cd into it"
kind: task
state: ready
alias: [zebra]
created: 2026-12-25
generated: {by: claude-code, at: "2026-12-25T18:04:24+08:00"}
---

# anfs source path and cd: a source's clone directory, and the shell's cd into it

`anfs source path [source]` prints a source's clone directory (`<org>/<label>` as `anfs source ls`
shows it; a bare word: an organisation's default source as every lookup by id takes it, else the
one source with that label; none: the sources directory, `~/.local/share/anfs/sources`), and
`anfs source cd [source]` changes into it through the `anfs()` shell function (core's
`sh/10-lib/anfs.sh`, `_anfs_cd -s source anfs`), as `ppm cd`, `iso source cd` do. The REST
grammar's `path` and `cd` verbs (anfs-gptfs); completion from `complete_source`.

Tests: core's `source.bats` (path) and `cd.bats` (the wrapper, bash and zsh).
