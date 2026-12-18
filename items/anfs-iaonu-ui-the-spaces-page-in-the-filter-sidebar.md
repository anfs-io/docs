---
type: item
id: anfs-iaonu
title: "ui: the Spaces page in the filter-sidebar layout, a rail icon, a space's show page with its skills"
kind: task
state: draft
unit: ui
after: [anfs-ewljy]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T06:30:43+08:00"}
---

# ui: the Spaces page in the filter-sidebar layout, a rail icon, a space's show page with its skills

The person (2026-12-19), built on anfs-8fdma's list-page component:

1. /spaces in the Events/Work layout: the list scrolls, the filters scroll and fold.
2. An icon for Spaces on the rail.
3. Clicking a space opens its show page: the full configuration from its space.yml.
4. On it, the space's skills and repos as lists that scroll on their own; no filter section.
5. Clicking one of the space's skills opens it under a nested route
   (/spaces/:space/skills/:skill): a space's skills are not the global skills. It reuses the
   skill show view from anfs-ewljy (DRY).
