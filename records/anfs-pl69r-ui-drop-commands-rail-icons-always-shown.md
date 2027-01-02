---
type: item
id: anfs-pl69r
title: "ui: drop Commands, rail icons always shown, tooltips beside the icons"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T06:17:48+08:00"
generated: {by: claude-code, at: "2026-12-19T06:17:41+08:00"}
---

# ui: drop Commands, rail icons always shown, tooltips beside the icons

The person (2026-12-19), after anfs-kygen:

1. Remove the Commands page, its top-bar entry and its rail icon: redundant (commands are events).
   Old /commands and /jobs links redirect to /events. The phone's tab bar too.
2. Remove the rail's toggle: the icons are always shown.
3. Bug: a rail icon's tooltip shows below the icon, partly covered by it. Show it to the icon's
   right, above everything (z-index), never clipped by the rail.

## Log

### 2026-12-19

- (claude-code) Done: core/ui 0.22.0 (core 5687a37); stack untouched (chorus plugin-spec 75, 0
  failures). **Commands:** no top-bar place, rail icon or phone tab; `/commands` and `/jobs` answer
  301 to `/events`, an old `/jobs/<id>` to `/commands/<id>`. A command's output page stays (its row,
  Home's "commands failed today", now linked to the latest failure, and a plugin's flash link it),
  under Events › the command, Esc back to its owner's page. `Views::JobList` and its specs are gone.
  **Rail:** always shown on a desktop (`md:pl-14`); the switch, `rail_controller.js`, the `RAIL` pref,
  `?rail=` and the `rail-on`/`rail-off` variants are gone; `theme.js` drops the old `anfs.rail` key.
  **Tooltip:** the rail's icons use `tip` with `data-tip-side-value="right"` (`beside` in
  `public/place.js`: right of the icon, centred, kept in the viewport, flips left without room);
  `.tooltip` z-index 100, above the bars; on the body, so nothing clips it. Checked in headless
  Chrome at 1440x900 and 390x844 (scratch container, then the live ui): no Commands, redirects,
  rail on every page, each icon's tooltip right of it, centred, fully visible and topmost; no page
  errors. Note: Items' ⌘K palette button is labelled "Commands" (chorus's own, not this page).
