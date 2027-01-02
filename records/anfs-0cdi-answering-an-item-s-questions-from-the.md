---
type: item
id: anfs-0cdi
title: "Answering an item's questions from the ui (and seeing mockups)"
kind: idea
state: draft
unit_id: uotja1xh2r
name: catkin
created_at: "2026-12-16T10:35:54+08:00"
generated: {by: claude-code, at: "2026-12-16T10:35:54+08:00"}
---

# Answering an item's questions from the ui (and seeing mockups)

## Spec

Noted by the person (2026-12-16), reading anfs-1fws in anfs-ui on the phone: the item says "reply
with the numbers you change", but the ui has no way to reply; and answers given in chat were
recorded in a separate Decisions section, so the questions themselves still read as open: the
item is static. Decided for now: questions are asked and answered in the chat (the agent asks,
records `**Decided:**` lines); the ui grows this when the use case pops up.

What it would take, when it does:
- **Questions as structure**, not prose: a `## Questions` section dsm parses (number, text,
  options, the recommendation), each showing its answer inline once decided.
- **Answering in the ui**: pick an option or write one, the ui writes the `**Decided:**` line (a
  dsm write verb, `dsm decide <id> <n> <answer>`, through the toolkit API's write grant;
  anfs-4ojg decides whether the phone may), and `needs: person` clears when none is open.
- **Mockups in the item page**: anfs-1fws's `.mockups/` attachment shown as a gallery (its phase 2),
  the first concrete case.

## Notes

- 2026-12-16, the person (on anfs-1fws): the Decided lines were easy to miss: a decision is a
  UX question, not only a format one. Ideas to discuss: questions as a checklist (open `[ ]`,
  decided `[x]` with the answer beside it), as Markdown task lists already render; the section
  split into **Open** and **Decided**, open first; the item's header saying "3 of 12 open".
