---
type: item
id: anfs-ot4qq
title: "wsm repo create: a repository at the organisation's forge, in space.yml, cloned"
kind: plan
state: draft
unit_id: wsm-spaces
name: atlas
created_at: "2026-12-30T18:44:42+08:00"
generated: {by: claude, at: "2026-12-30T18:44:43+08:00"}
---

# wsm repo create: a repository at the organisation's forge, in space.yml, cloned

## Why

rws/technical (report a58a5de2, 2026-12-30), wanted by the person: `wsm repo create <name>` in a space makes the repository at the space's organisation's forge (private unless said), adds it to `space.yml`'s repositories and clones it into the space. Today it is three steps by hand (`gh repo create`, edit `space.yml`, `wsm install`). Met making rws-io/console for rws/technical.

## Shape (to settle in its Plan)

- The forge part is the forge tool's (silo anfs-4tfzx; mesa anfs-zud2s Q1 a: the forge tool is the one home for GitHub and GitLab): `wsm repo create` calls its `repo create` (`--json`), never `gh` itself; the organisation's GitHub owner from `anfs organization list --json`.
- Whose credentials: the person's own login (gh), or the organisation's App once it has Administration permission; creating a repository at a forge is outward-facing: the person runs it, or an agent after their go.
- Then `space.yml`'s repositories (wsm's own writer), then the clone (`wsm install`'s path), with `-n` showing all three steps.
