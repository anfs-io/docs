---
type: item
id: anfs-m62lr
title: "Review Claude Code's capabilities against anfs, and compare OpenCode, Antigravity and bosun"
kind: idea
state: draft
unit_id: 65cb1y2n5d
blocked_by_ids: [anfs-gu7u9, anfs-x3638, anfs-y3c91]
name: skiing
created_at: "2026-12-29T10:36:33+08:00"
generated: {by: claude, at: "2026-12-29T10:36:24+08:00"}
---

# Review Claude Code's capabilities against anfs, and compare OpenCode, Antigravity and bosun

## Spec

The person's idea (2026-12-29): once the main kit has landed (the updater, fleet, and
bosun as the coordinator harness of the first release), review everything Claude Code can do today
and where anfs could use it, and compare the other harnesses anfs supports.

- **Claude Code**: every capability, read from its current docs and changelog at the time (it
  changes often): agent teams and subagents, background agents and their hand-backs, hooks, skills,
  plugins, MCP, the Agent SDK, scheduled and cloud sessions, Remote Control, worktrees, permission
  and auto modes, status line, output styles. For each: what it does, what anfs does today in its
  place (agm, the coordinator, jobs, dispatch, sandboxes, the bus), and whether to use it, wrap it,
  or keep ours.
- **The other harnesses**, as a comparison: OpenCode (anfs/opencode), Antigravity (anfs/antigravity,
  "AGY"), pi and hermes where they are packaged, and **bosun** (anfs-y3c91, anfs-z4jh4), anfs's own
  coordinator harness: what each offers that the others lack, and what bosun should take.
- **The result**: a research document (the `project-eval` skill) with numbered recommendations,
  each one an item when the person accepts it.

Not before the main kit lands: the review is of what to change in a working whole, not a redesign.

**Decided:** (the person, 2026-12-29) "the launcher" was the updater: this item waits on its formula, anfs-05orl, already in after.
