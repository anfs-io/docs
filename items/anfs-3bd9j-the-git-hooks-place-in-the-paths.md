---
type: item
id: anfs-3bd9j
title: "The git hooks' place in the paths register: ~/.local/lib/anfs/git-hooks, moved by anfs migrate"
kind: task
state: draft
unit_id: platform
name: jackal
created_at: "2026-12-29T15:28:25+08:00"
generated: {by: claude, at: "2026-12-29T15:28:26+08:00"}
---

# The git hooks' place in the paths register: ~/.local/lib/anfs/git-hooks, moved by anfs migrate

The git hook runner's fixed place is `~/.local/lib/anfs-git-hooks` (paths.sh's `_ANFS_GIT_HOOKS`, a
link into the core source's `distro/lib/anfs/git-hooks`), outside anfs's own directory and not in
the paths register (`anfs path list` has `lib.tool` and `lib.updater` under `~/.local/lib/anfs/`).
The person, 2026-12-29: it belongs in anfs's directory: `~/.local/lib/anfs/git-hooks`, a register
path (`lib.git_hooks`), which `anfs migrate` moves (the link, and every repo's `core.hooksPath`
that names the old place: anfs source pull sets the sources', wsm the spaces' repos), and implode
takes. Found when events' and runtime's `core.hooksPath` still named the pre-rename
`sources/core/...` and vrm's gate failed them (fixed by hand: both now the fixed place).
