---
type: item
id: anfs-3cypa
title: "The person layer: email and feeds are the person's, scoped by organisation"
kind: idea
state: draft
tags: [christmas-2026]
name: caper
created_at: "2026-12-23T02:32:54+08:00"
generated: {by: claude-code, at: "2026-12-23T02:32:44+08:00"}
---

# The person layer: email and feeds are the person's, scoped by organisation

The person's idea (2026-12-23), as Claude summarised it back:

A person layer, distinct from the machine and from organisations:
- The machine runs anfs (the host scope).
- Organisations are shared: over the tailnet other team members (a consultant, a colleague) work
  in the same organisations from their own nodes; what is in an organisation is its team's.
- The person (e.g. rjayroach) owns what is personal: their email, their own feed and reading. It
  goes with the person, not an organisation, and is never shared with an organisation's members.

A unified view without blurring: the ui shows the person everything in one place, each item
keeping where it belongs.
- Email (e.g. Google Workspace, an address per organisation: one for Roteoh, LGAT, cnfs, anfs) is
  the person's data, tagged with the organisation its address belongs to ("LGAT: 3 new"); it
  stays in the person's scope.
- The person's feed is the union of the organisations' and spaces' feeds they belong to, plus what
  only they follow.

A feed is driven by a context kept with its organisation or space; a child space's is its own plus
its organisation's. Examples: LGAT (personal development and training) and LGAT's marketing space
(marketing in general and as it applies to training); Roteoh (AI and IT consulting) and its
marketing space (marketing in general and as it applies to consulting).

Contexts improve themselves: the reports tool runs periodically with an organisation or space as
its target, reads what the team has been doing (its document store), and updates that scope's
context, so its feed gets more relevant as the work moves on.

Open: where the person's data lives (on the person's own node, never in an organisation's sources);
how the ui knows who is looking (the tailnet identity); what a context is on disk and who may edit
it; mail through which interface (IMAP, Gmail's API, an MCP server), read only at first.
Related: anfs-4s9vo (scoping containers and VMs).

**Decided:** (the person, 2026-12-23) the reports own a space's context file: they prompt for it
the first time and prompt again to refresh it; wsm owns none of it. Claude's note: at `wsm new -i`
the reports' contributor (the space-sections contract: wsm calls each registered tool for its
part) is what asks; dsm owns only the file's type in the store.
