---
type: item
id: anfs-0326r
title: "An item's page and its questions scroll together: each pane should scroll on its own"
kind: bug
state: draft
unit: ui
alias: [wayside]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:15:30+08:00"}
---

# An item's page and its questions scroll together: each pane should scroll on its own

## Spec

The person (2026-12-28): an item's page with its questions on the right scrolls as one page, so the
questions move away with the item's body. The page shall be a fixed-height layout (an app shell)
whose panes are each their own scroll container: the item's content in the middle scrolls on its
own, the questions' side panel on its own, the rail and the header staying put. A headless browser
check that scrolling one pane leaves the other where it was. Before dill's (anfs-l3ntf) work,
committed on its own.
