---
type: item
id: anfs-vkl9
title: "cim network leg add|rm|list: router legs as cim's own interface (ctm calls it)"
kind: task
state: dropped
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-xd44]
name: puma
created_at: "2026-12-17T20:43:04+08:00"
closed_at: "2026-12-29T11:29:27+08:00"
generated: {by: claude-code, at: "2026-12-17T20:43:02+08:00"}
---

# cim network leg add|rm|list: router legs as cim's own interface (ctm calls it)

From anfs-8om8 (ctm), the person's answers 2-12 of 2026-12-17: the design, the research and the
answers are there; this is one of its slices. Layering: ctm depends on cim, never the reverse.

cim's own command and records: `cim network leg add <router> <name> <subnet> [--vnet <id>]`,
`rm`, `list --json`; stored in the site's state (or a drop-in `network.d/`), read by `cim network
plan` for the router kind's legs (anfs-p6yf's router, or vyos). Any caller may use it: ctm at a
tenant's network create/remove, a person by hand. Tests in cim's bats. Replaces anfs-8om8's
recommendation 10 (cim reading `ctm tenant list`).

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-4t7s (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
