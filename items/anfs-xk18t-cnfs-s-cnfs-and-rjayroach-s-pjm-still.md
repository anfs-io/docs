---
type: item
id: anfs-xk18t
title: "cnfs's cnfs and rjayroach's pjm still source ~/.local/lib/anfs, gone with the distro step"
kind: bug
state: dropped
blocked_by_ids: [anfs-vlxf0]
name: compass
created_at: "2026-12-21T19:37:59+08:00"
closed_at: "2026-12-29T15:39:15+08:00"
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

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done in cnfs's repos (see the log), where the reconcile cannot see

### 2026-12-25

- state: draft → done (claude-code): cnfs's cnfs finds lib/anfs as anfs's tools do: cnfs/anfs b0a3a8e, on main and origin/main; rjayroach's pjm entry script no longer sources lib/anfs (only its tests/helper.bash still defaults to ~/.local/lib/anfs, the person's)
