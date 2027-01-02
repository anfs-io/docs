---
type: item
id: anfs-ch4yp
title: "Link URL pill on hover/focus when the ui runs as an installed app"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T08:01:48+08:00"
generated: {by: claude-code, at: "2026-12-19T07:42:16+08:00"}
---

# Link URL pill on hover/focus when the ui runs as an installed app

The person (2026-12-19): the installed Chrome app (minimal-ui/standalone) shows no URL when a link
is hovered, as a tab's status bubble does; then also no back/reload in its title bar, and never
forward.

## Spec

Only in the installed app's display modes (`standalone`, `minimal-ui`, `window-controls-overlay`):

1. A hovered or keyboard-focused `a[href]` shows its address in a fixed pill at the bottom-left:
   this origin's path, query and fragment, another origin's whole address, decoded; nothing for
   `#` or `javascript:`, nothing on touch. Bottom-right while the pointer is near it there.
   Hidden ~300 ms after leave/blur, at once on scroll, Esc, a Turbo visit or render. One
   controller on `<body>`, document listeners; above everything, `pointer-events: none`;
   light/dark; reduced motion.
2. Back, forward and reload before "anfs" in the top bar (lucide icons, tooltips naming ⌘[, ⌘],
   ⌘R); back/forward disabled from the Navigation API's `canGoBack`/`canGoForward`.

## Log

### 2026-12-19

- state: draft → done (claude-code): core a5ba61b, ui 0.30.0: `link-status` controller
  (`public/link_status.js`, node-tested) and `history` controller in the top bar; display modes
  in CSS (`@media (display-mode: ...)`) for the buttons, `matchMedia` for the pill. Headless
  Chrome 159 (Playwright from the npx cache) against a trial ui: display-mode tested with a
  launched app window (`--app=<url>`, persistent context), which reports `display-mode:
  standalone` even headless (CDP `Emulation.setEmulatedMedia` does not take display-mode). Rail
  entry `/packages`, an Events row `/events/<id>` and an external link
  (`https://anfs.io/architecture/`) show the right text bottom-left; pointer at (30, 885) moves it
  bottom-right; hidden 300-500 ms after leaving, on scroll and at `turbo:before-visit`; in a plain
  tab (`display-mode: browser`) no pill and the buttons `display: none`; back disabled on a fresh
  window, enabled after a visit, back/forward go and toggle, reload is a full load; Back's tooltip
  shows; light and dark; no page errors. Found on the way: Turbo's snapshot cloned the pill, so it
  is `data-turbo-temporary` and a stray one is removed on connect.
