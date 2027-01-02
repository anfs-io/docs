---
type: item
id: anfs-n1et1
title: "The order of epics, seen in the ui: the person's roadmap by epic, not by item"
kind: idea
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-s38n0]
name: shale
created_at: "2026-12-27T11:35:56+08:00"
generated: {by: claude-code, at: "2026-12-27T11:35:48+08:00"}
---

# The order of epics, seen in the ui: the person's roadmap by epic, not by item

The person (2026-12-27) is writing down, in their Obsidian notes, the order the work should go in:
not item by item, but by epic (fleet's three use cases tomorrow, then the work that waits on them,
such as their own testing of pocket after fleet). That order should live in anfs and be seen in the
ui, not only in a private note.

## What it needs (to design, not now)

- **The epic as something the store knows**: settled in the items round of pasture (anfs-s38n0, section 7; venture's, moved there:
  a kind the store adds, or a parent of items; tags from a declared vocabulary).
- **The order between epics**: which comes before which, and what of an epic's work may start
  early (pocket is built before fleet, tested after it), as `after:` does between items today.
- **A view in the ui**: the epics in order, each with its progress derived from its items, what is
  under way and what waits; the roadmap's own page in place of `ROADMAP*.md` and `DELIVERABLE.md`
  (venture's `roadmap/`), the command first (a `wim` read of it), the ui on top.
- **From the person's notes**: their Obsidian page is the first input; the format may adopt its
  shape (a plain Markdown list of epics in order), so the person can keep writing it as they do.

Done when the person can open the ui and see the epics in their order, and changing the order is one
command.
