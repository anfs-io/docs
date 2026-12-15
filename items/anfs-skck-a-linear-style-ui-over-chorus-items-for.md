---
type: item
id: anfs-skck
title: "A Linear-style ui over chorus items, for people who don't work in chat"
kind: idea
state: draft
unit: toolkit-api
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T03:02:26+08:00"}
---

# A Linear-style ui over chorus items, for people who don't work in chat

## Spec

**The person's idea, 2026-12-16,** after a talk by Linear's cofounder ("designed for agents,
intuitive for humans"): working in chat with chorus format 2 is productive for the person, but not
everyone works that way; a second ui plugin gives them a Linear-like front end on the same items.
Researched the same day (Linear's docs, changelog, Agent Interaction Guidelines; nothing written).

**What Linear does:** an agent is an app user, set as an issue's `delegate` while a human stays the
accountable `assignee`; delegating or mentioning starts a session whose state Linear derives from
the agent's activities (thought, action, question to the person, response, error) and a plan
checklist; the person steers by prompts and a `stop` signal. Its guidelines: disclose it's an
agent, act natively, acknowledge at once, show internal state, stop when asked, a human is
accountable. Fast because local-first, a ⌘K menu scoped to the selection, single-key verbs (S
status, P priority, A assign, C create, J/K move, ⌘. copy id, ⌘⇧. copy branch name).

**Recommendation: our own ui plugin, not a Linear sync.** Format 2 already holds Linear's issue
model (kind, state, priority, assignee, unit as project, after as blocked-by, Tasks, Log) and
derives progress from git as Linear's GitHub automation does. A one-way export to Linear (FORMAT.md
section 6) only if a client wants to see the work there.

First cut (the Items plugin, on the plugin seam shared with anfs-zj4i and anfs-pu32):
- list grouped by unit or state, sorted by priority, badges (kind, state, progress, needs person,
  the agent on it), the ui's filter syntax, saved views;
- board: draft, ready, active (derived, read-only), done;
- item page: the sections, tasks progress, blocked-by and blocks, a timeline from git (commits,
  branches, state changes) and the Log, agent entries marked as an agent;
- a "Waiting on you" page: `needs: person` items plus agents waiting in the inbox (the most useful page);
- keyboard: J/K, Enter, /, ?, S, P, A, C, ⌘K, ⌘., ⌘⇧. (a branch name that makes progress derive);
- writes only through chorus commands via `anfs rpc` (never editing files); the body edited in an
  editor, not the browser. Left out: cycles, estimates, charts, drag ordering, live agent chat.

Needs first, in order: the JSON bug and progress noise (the bug item beside this one); priority,
assignee, closed, tags, needs and progress detail in `list`/`show --json`, and filters; `chorus
state`/`promote` (anfs-zr85) plus `chorus set <id> <field>`; the plugin seam; `delegate:` in
format 2 (agent) beside `assignee` (human), and a chorus `item.*` event on the bus.
Adopt Linear's guidelines as rules for how our agents appear (anfs-8qa9 has the inbox side).
