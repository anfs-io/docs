---
type: item
id: anfs-x0p2
title: "Claude Code's claude.ai-synced skills land in the shared `~/.agents/skills`"
kind: idea
state: draft
unit_id: cwsm3qeznf
tags: [toolkit]
name: tundra
created_at: "2026-12-14T14:00:00+08:00"
---

# Claude Code's claude.ai-synced skills land in the shared `~/.agents/skills`

**Claude Code's claude.ai-synced skills land in the shared `~/.agents/skills`** (2026-12-14,
found by records/anfs-6jk9-skills.md): on rjayroach's Mac `~/.claude/skills` is a link to
`~/.agents/skills`, so Claude Code's `~/.claude/skills/synced/` (and `.trash/`) is
`~/.agents/skills/synced/`, where pi (which discovers `SKILL.md` recursively) and opencode read
too. Decide whether that link should stay; psm no longer needs it (it links into each harness's
declared folder and skips one that is the shared folder).
