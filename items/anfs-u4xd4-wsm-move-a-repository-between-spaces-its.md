---
type: item
id: anfs-u4xd4
title: "wsm: move a repository between spaces, its clone and local work with it (no wsm repo move)"
kind: task
state: draft
unit: wsm-spaces
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T04:09:41+08:00"}
---

# wsm: move a repository between spaces, its clone and local work with it (no wsm repo move)

Found 2026-12-23 (the person, restructuring the anfs space: the website moves from the default
space into a new marketing sub-space). Today: edit both space.yml files, `wsm install` clones the
repository afresh under the new space, and the old clone stays where it was (wsm never deletes a
clone), with any local branches, stashes or uncommitted work left there. Proposed: `wsm repo move
<repo> <space>`: refuses when the clone has unsaved work (unless --force, as implode's scan:
anfs-g3v89), edits both space.yml files, moves the clone (and its worktrees' links) to the new
space's tree, and reinstalls both spaces. CLI first; the ui's drag and drop (anfs-veglg) calls it.
