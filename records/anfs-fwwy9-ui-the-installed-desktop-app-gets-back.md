---
type: item
id: anfs-fwwy9
title: "ui: the installed desktop app gets back and reload in its title bar (minimal-ui)"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T06:48:52+08:00"
generated: {by: claude-code, at: "2026-12-19T06:48:37+08:00"}
---

# ui: the installed desktop app gets back and reload in its title bar (minimal-ui)

The person (2026-12-19): Gemini's installed Chrome app has back and reload in its title bar; ours
has none. That comes from the manifest's display mode: `standalone` has no browser controls,
`minimal-ui` has them. iOS has no `minimal-ui` (it would fall back to opening in the browser), so
the manifest keeps `display: standalone` and adds `display_override: ["minimal-ui"]`, which Chrome
reads and Safari ignores. Reload is a page reload (Cmd-R works today too), not a reinstall.

## Log

- 2026-12-19: core ui 0.22.1. Chrome picks up a changed manifest on its own when the app next
  loads (checked at most about once a day); reinstalling picks it up at once.
