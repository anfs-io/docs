---
type: item
id: anfs-veglg
title: "The anfs space organised into departments: technical and marketing, each with its own skills"
kind: plan
state: draft
unit_id: wsm-spaces
name: opal
created_at: "2026-12-22T19:03:05+08:00"
generated: {by: claude-code, at: "2026-12-22T19:02:57+08:00"}
---

# The anfs space organised into departments: technical and marketing, each with its own skills

The person, 2026-12-22, after moving the website into the anfs space: the anfs organisation's
default space is a flat pile today; organise it into two departments (child spaces):
- technical: kernel, extensions, sdk, runtime, events, homebrew-tap, infra; the engineering
  skills (anfs-tool, ux-design, ruby-ui, web-design-guidelines, ponytail-audit, and the security
  audits security-audit and sharp-edges, which were declared on the root space in anfs 7a3d1df
  and belong here).
- marketing: website (anfs.io, docs.anfs.io's build), the marketing pages (the security page,
  anfs-ca45b), lead collection; its own skills.
- The root keeps what is the organisation's: docs (the store), prompts, the policy for the whole.

To design when it is taken up:
1. What stays at the root vs moves; how `wsm move` (anfs-hsgz6) does the moves (links, forwarding).
2. Skills per department: each child space's `space.yml` declares its own; what a child space inherits.
3. The document store: one for the organisation, or one per department (units by department?).
4. The ui's spaces pages (anfs-ky0g6) show the departments.

**Decided:** (the person, 2026-12-22) after the current work (the audits, the skills); then a
refactor.

## The ui plugin (the person, 2026-12-22)

**Decided:** organising spaces is done end to end in the ui, the person testing it there; the ui
delegates to the CLI (wsm), which does the work.
- On the organisation's spaces page: the spaces as a tree; drag a space onto another to move it
  (`wsm move`, anfs-hsgz6), with a preview of what changes (paths, links, repositories, the
  space.yml entries) and a confirm; New space (a form: name, parent, description; `wsm new` or
  its equivalent), into the tree where it is made.
- Each action a job over RPC, its progress shown; the CLI's errors shown as they are.
- First the CLI: `wsm move` and creating a space, tested; then the plugin on top.
- The pattern, for most end-user features from now on: the command first, then its ui, the person
  the end-to-end tester (anfs space AGENTS.md).

The person (2026-12-23): anfs should get a technical space, beside its separate marketing space (anfs-r569a).
