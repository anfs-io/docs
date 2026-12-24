---
type: item
id: anfs-xk18t
title: "cnfs's cnfs and rjayroach's pjm still source ~/.local/lib/anfs, gone with the distro step"
kind: bug
state: draft
after: [anfs-vlxf0]
alias: [compass]
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T19:33:17+08:00"}
---

# cnfs's cnfs and rjayroach's pjm still source ~/.local/lib/anfs, gone with the distro step

## Spec

The distro step (anfs-vlxf0, core@5bda822) removed `~/.local/lib/anfs`: every tool finds
`lib/anfs` as `ANFS_LIB` when set, else `<prefix>/lib/anfs` beside the `anfs` on PATH (core
AGENTS.md, "Where the library is"). Two entry scripts outside core and stack still name the old
path:

- cnfs's `packages/rails/home/.local/bin/cnfs` (the source `cnfs`, cnfs-io/anfs): its preamble and
  every `source` use `$HOME/.local/lib/anfs` literally. Installed on this Mac
  (`~/.local/bin/cnfs`), it now says the library is missing and exits 69.
- rjayroach's `packages/pjm/home/.local/bin/pjm`: `ANFS_LIB="$HOME/.local/lib/anfs"`. Not installed
  on this Mac.

Each takes core's preamble (the block in core AGENTS.md, under ANFS_WORK) and sources everything
after it from `$_anfs_lib` / `$ANFS_LIB_DIR`. cnfs is edited by cnfs's own agents only: this
item is the pointer for them; rjayroach's is the person's.
