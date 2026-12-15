---
type: item
id: anfs-skck
title: "A Linear-style ui over chorus items, for people who don't work in chat"
kind: plan
state: ready
unit: toolkit-api
priority: 0
repos: [stack, core]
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

**Decided (the person, 2026-12-16): promoted to a plan, at the top of the roadmap.** The first cut is
the queue only (reports, hosts, news, `delegate:` and live bus updates later). The page refreshes;
no `item.*` events yet.

## Plan

1. **chorus fixes** (anfs-ay5g): valid JSON from `list`; progress counts code repos only.
2. **chorus's read side:** `list --json` and `show --json` carry priority, assignee, closed, tags,
   needs (and its line), after and blocks, progress detail (commits per repo, branches);
   `show --json` the body's sections; `list` filters (`--state --kind --unit --needs --assignee`)
   through the toolkit's list flags where chorus follows them.
3. **chorus's write path** (anfs-zr85): `chorus state`, `chorus promote`, `chorus set <id>
   priority|assignee|unit|after|tags`, each one commit with the trailer.
4. **The ui's plugin seam** (design first, the person reviews): how a package adds pages to
   anfs-ui (it runs in a container from core/ui; plugins live in other packages), how a plugin
   reaches its tool (`anfs rpc` runs only the toolkit's tools: chorus is stack's), navigation,
   assets, tests. Shared later with anfs-zj4i and anfs-pu32.
5. **The Items plugin:** list (group by unit or state, sort by priority, filter, saved views),
   board (draft, ready, active derived and read-only, done), item page (sections, tasks progress,
   blocked by and blocks, a timeline from git and the Log, agent entries marked), "waiting on you"
   (`needs: person`), keyboard (J/K, Enter, /, ?, S, P, ⌘K, ⌘., ⌘⇧.), writes only through step 3's
   commands.

## Tasks

- [ ] T001 chorus: JSON arrays and code-only progress (anfs-ay5g)
- [ ] T002 chorus: richer list/show JSON and filters
- [ ] T003 chorus: state, promote, set (anfs-zr85)
- [ ] T004 [P] ui plugin seam: design for the person's review
- [ ] T005 ui plugin seam: build (after T004's review)
- [ ] T006 Items plugin (after T001-T003, T005)
