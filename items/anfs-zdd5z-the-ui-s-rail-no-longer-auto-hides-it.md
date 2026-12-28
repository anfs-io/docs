---
type: item
id: anfs-zdd5z
title: "The ui's rail no longer auto-hides: it should show on hover and slide back"
kind: bug
state: draft
unit: ui
alias: [beige]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:15:13+08:00"}
---

# The ui's rail no longer auto-hides: it should show on hover and slide back

## Spec

The person (2026-12-28): the ui's rail (the icon menu on the left) used to hide itself, appear
when the pointer reached it, and slide back when the pointer left (auto-hide). It no longer does:
it is always on the page. It shall auto-hide again, as it did. Find the change that stopped it (git
history of the rail's view, its Stimulus controller and its CSS) and restore the behaviour, with a
headless browser check (the anfs-ui-page skill) that the rail is hidden, shows on hover, and hides
after. Before dill's (anfs-l3ntf) work, committed on its own.
