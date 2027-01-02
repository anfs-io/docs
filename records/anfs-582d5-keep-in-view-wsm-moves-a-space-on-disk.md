---
type: item
id: anfs-582d5
title: "Keep in view: wsm moves a space on disk and tells others (Claude Code's per-folder state follows)"
kind: idea
state: draft
unit_id: 5lzols7sd3
name: chimney
created_at: "2026-12-22T03:50:44+08:00"
generated: {by: claude-code, at: "2026-12-22T03:50:37+08:00"}
---

# Keep in view: wsm moves a space on disk and tells others (Claude Code's per-folder state follows)

The person, 2026-12-22: keep in view. When a space's directory moves (anfs-pydub's
`~/spaces/<org>/`), Claude Code's per-folder state (its conversations and memory, kept under a
name made from the folder's path, `~/.claude/projects/-Users-...-spaces-anfs-dev`) stays behind.
Idea: a wsm command that moves a space on disk (today's `wsm move` moves a space to another source)
announces the move (old path, new path, the space's id); stack's claude package reacts: if a state
directory for the old path exists, it is renamed for the new one. Other harnesses' adapters do the
same for theirs. Layering: core's wsm announces, never names Claude; the adapter is stack's.

To check then: whether Claude Code needs more than the directory renamed (paths recorded inside its
transcripts, its project settings) for a resumed session to find its history.
