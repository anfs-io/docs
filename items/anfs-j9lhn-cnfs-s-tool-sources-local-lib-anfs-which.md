---
type: item
id: anfs-j9lhn
title: "cnfs's tool sources ~/.local/lib/anfs, which core no longer installs: cnfs does not run"
kind: bug
state: draft
unit: toolkit-api
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T13:11:07+08:00"}
---

# cnfs's tool sources ~/.local/lib/anfs, which core no longer installs: cnfs does not run

2026-12-23: `cnfs -h` prints "cnfs: ~/.local/lib/anfs is missing or out of date; install core/anfs
again". cnfs's tool (the cnfs source's rails package, ~/.local/bin/cnfs) sources
`$HOME/.local/lib/anfs/{work,bash,paths}.sh`; core now puts its library beside the `anfs` on PATH
(ANFS_LIB; the formula's <prefix>/lib/anfs), and `~/.local/lib/anfs` is gone on this Mac. Either
core keeps a link at the old path for tools outside anfs (a contract it never stated), or cnfs's
tool finds the library as anfs's own tools do (ANFS_LIB, else beside `anfs`). The fix in cnfs is
cnfs's (agents here do not edit ~/spaces/cnfs); the contract is anfs's: say it in core's tool
docs (the anfs-tool skill) so the next tool outside anfs gets it right.
