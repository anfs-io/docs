---
type: item
id: anfs-1ai3z
title: "wsm: a space move leaves the old space's source links behind"
kind: bug
state: draft
unit_id: 5lzols7sd3
name: seahorse
created_at: "2026-12-27T11:52:50+08:00"
generated: {by: claude-code, at: "2026-12-27T11:52:42+08:00"}
---

# wsm: a space move leaves the old space's source links behind

The person moved the space `anfs` to `anfs/technical` (2026-12-27; the organisation's root space
`anfs` is now a space.yml with an id only). The old space's source links (`anfs`, `kernel`,
`extensions` in `spaces/anfs/`, made 2026-12-22) stayed behind in the new root space's directory,
which declares no repositories: nothing owned them, and `rg -L` from the organisation's directory
searched each source twice. The coordinator removed them by hand (the person's go, reorg Q1).

Expected: a space move (`wsm space move`, or `wsm install` after a space.yml moved) takes the
moved space's links and clones with it, and `wsm install` of a space removes links and directories
its space.yml no longer declares, as it already removes skill links "no longer declared" (wsm ls's
`incomplete` for anfs/marketing). Reproduce in a temp HOME: a space with source links, its
space.yml moved one level down, `wsm install` of both; the old links must be gone.
