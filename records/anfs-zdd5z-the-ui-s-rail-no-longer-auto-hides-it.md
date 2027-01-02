---
type: item
id: anfs-zdd5z
title: "The ui's rail no longer auto-hides: it should show on hover and slide back"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: beige
created_at: "2026-12-28T18:15:22+08:00"
closed_at: "2026-12-28T18:42:05+08:00"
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

## Log

### 2026-12-28

- state: draft → done (claude-code)
- Broken by sdk d9ca5d1 (anfs-0ha10 styling step 2, vendored into kernel by 029d4501): from 64rem the rail was a labelled sidebar always open (lg:pl-60). Undone in sdk d8fa0c9, vendored by kernel f42a786d (ui and fleet-ui): the icons alone at every desktop width, the labelled menu over the page on hover, closing after the grace; sidebar colour tokens kept. Checked headless (Playwright's chromium-headless-shell, a trial ui of the job beside the live one) at 1440 and 1100, light and dark: 56px idle, 240px and labels on hover, 56px after; no page errors. ui-kit shell_test and rail_test.mjs pass; the ui's suite in its dev image: only main's own 4 failures. Takes effect at the next anfs ui restart.
