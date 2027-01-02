---
type: item
id: anfs-1kqgu
title: "core ui's kinds' row actions to the Roda conventions: the verb on the resource, the CSRF token"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-18T14:19:30+08:00"
repo_names: [kernel]
generated: {by: claude-code, at: "2026-12-18T14:18:45+08:00"}
---

# core ui's kinds' row actions to the Roda conventions: the verb on the resource, the CSRF token

## Spec

Found with anfs-n5llj. A kind's row action (core/ui `app.rb`: `r.post("action") { act(kind, verb,
subject) }`, the form in `views/panel.rb`) is still `POST /<kind>/action` with `verb=` and
`subject=`, checked by `Origin` and `may_act?` only. The [Roda apps standard](026wmf03oc-roda-apps.md)
asks for the verb on the resource and the CSRF token: since core/ui 0.16 the app has `all_verbs`,
`route_csrf` (one token per session, `check_header: true`) and the layout's `<meta
name="csrf-token">`, which Turbo already sends with these forms as `X-CSRF-Token`.

- `check_csrf!` in `act` (as `plugin_act` does), specs posting with the token.
- The route as the verb on the row (`POST /packages/<subject>/upgrade`, or `PATCH`/`DELETE` where
  the verb says so), the argv still the kind's `action` for a row it lists.

Acceptance: no `/action` path left in core/ui; a kind's action without the token is 403;
`rspec` and RuboCop pass.

## Log

### 2026-12-18

- (claude-code, with anfs-krb5q) Done in core/ui 0.17.0 (core be75c08): a row's action is
  `POST /<kind>/<subject>/<verb>`, remove `DELETE /<kind>/<subject>` (`Anfs::Kind#action_request`,
  the app's `:row` and `:row_verb` matchers), `check_csrf!` in `act` after the origin and local
  checks; `/action` is gone (404). Specs send the token as Turbo does; a request without it, or with
  another, is 403. The standard's note updated.
