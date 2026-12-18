---
type: item
id: anfs-1kqgu
title: "core ui's kinds' row actions to the Roda conventions: the verb on the resource, the CSRF token"
kind: task
state: draft
unit: ui
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T14:18:45+08:00"}
---

# core ui's kinds' row actions to the Roda conventions: the verb on the resource, the CSRF token

## Spec

Found with anfs-n5llj. A kind's row action (core/ui `app.rb`: `r.post("action") { act(kind, verb,
subject) }`, the form in `views/panel.rb`) is still `POST /<kind>/action` with `verb=` and
`subject=`, checked by `Origin` and `may_act?` only. The [Roda apps standard](../standards/roda-apps.md)
asks for the verb on the resource and the CSRF token: since core/ui 0.16 the app has `all_verbs`,
`route_csrf` (one token per session, `check_header: true`) and the layout's `<meta
name="csrf-token">`, which Turbo already sends with these forms as `X-CSRF-Token`.

- `check_csrf!` in `act` (as `plugin_act` does), specs posting with the token.
- The route as the verb on the row (`POST /packages/<subject>/upgrade`, or `PATCH`/`DELETE` where
  the verb says so), the argv still the kind's `action` for a row it lists.

Acceptance: no `/action` path left in core/ui; a kind's action without the token is 403;
`rspec` and RuboCop pass.
