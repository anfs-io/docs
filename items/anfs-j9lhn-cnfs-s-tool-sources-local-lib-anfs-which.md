---
type: item
id: anfs-j9lhn
title: "cnfs's tool sources ~/.local/lib/anfs, which core no longer installs: cnfs does not run"
kind: bug
state: draft
unit_id: toolkit-api
name: gumdrop
created_at: "2026-12-23T13:11:07+08:00"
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

## Log

### 2026-12-25

- cnfs's half is on cnfs/anfs's main and origin/main (b0a3a8e); left: anfs's half, ANFS_LIB said in the anfs-tool skill

### 2026-12-23

- cnfs's half fixed (claude-code), in cnfs/anfs b0a3a8e on branch `anfs-j9lhn-lib`, ff-merged into
  its local main, not pushed: `packages/rails/home/.local/bin/cnfs` finds the library as pcm does
  (ANFS_LIB, else `<prefix>/lib/anfs` beside the `anfs` on PATH, its links followed, else the old
  `~/.local/lib/anfs`); its bats suite finds it the same way (ANFS_TEST_LIB first): 108 of 108,
  none skipped. `cnfs --version`, `cnfs engine list` and `cnfs new` run on this Mac.
- Left: anfs's half, the contract said in the anfs-tool skill (core's AGENTS.md has it, "Where the
  library is"; the skill does not mention ANFS_LIB).
