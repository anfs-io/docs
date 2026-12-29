---
type: item
id: anfs-zrmp0
title: "anfs source path and cd: a source's clone directory, and the shell's cd into it"
kind: task
state: done
name: zebra
created_at: "2026-12-25T18:04:28+08:00"
closed_at: "2026-12-25T18:10:49+08:00"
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

## Log

### 2026-12-25

- state: ready → done (claude-code): kernel 2b942b53: anfs source path|cd (path: a clone by <org>/<label> or a label, an org's default source, two with a label 64, not cloned 69; none: the sources' directory; cd through the anfs() shell function in core's sh/10-lib/anfs.sh). cd.bats fixed (it sourced packages/anfs/, failing on main) and covers source cd. Tests: source.bats (3 new, all ok), cd.bats 2, shell-lib, shell, verbs, sources.bats (62 fails on main too: containers/ has fleet-ui); ownership, layering, calls ok; grammar row as main's (anfs's nouns). Live with a new shell (zsrc / . ~/.bashrc): the shell file and anfs are links into the kernel source, no reinstall.
