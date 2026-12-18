---
type: item
id: anfs-pl69r
title: "ui: drop Commands, rail icons always shown, tooltips beside the icons"
kind: task
state: draft
unit: ui
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T06:17:41+08:00"}
---

# ui: drop Commands, rail icons always shown, tooltips beside the icons

The person (2026-12-19), after anfs-kygen:

1. Remove the Commands page, its top-bar entry and its rail icon: redundant (commands are events).
   Old /commands and /jobs links redirect to /events. The phone's tab bar too.
2. Remove the rail's toggle: the icons are always shown.
3. Bug: a rail icon's tooltip shows below the icon, partly covered by it. Show it to the icon's
   right, above everything (z-index), never clipped by the rail.
