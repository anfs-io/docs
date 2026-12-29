---
type: item
id: anfs-m62lr
title: "Review Claude Code's capabilities against anfs, and compare OpenCode, Antigravity and bosun"
kind: idea
state: draft
unit: agm
after: [anfs-gu7u9, anfs-05orl, anfs-y3c91]
needs: person
alias: [skiing]
created: 2026-12-29
generated: {by: claude, at: "2026-12-29T10:36:24+08:00"}
---

# Review Claude Code's capabilities against anfs, and compare OpenCode, Antigravity and bosun

## Spec

The person's idea (2026-12-29): once the main kit has landed (the updater, fleet, the launcher, and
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

**Needs the person:** Q1, which item is "the launcher" the person named beside the updater and fleet (b5z1z, a button that starts a coordinator; c55mm, tmuxinator; or one not filed yet), so this item waits on it too.
