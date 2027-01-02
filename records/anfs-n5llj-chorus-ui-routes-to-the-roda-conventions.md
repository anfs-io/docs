---
type: item
id: anfs-n5llj
title: "chorus ui routes to the Roda conventions: /units/:unit a show page, matchers, path, PATCH"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-18T11:53:16+08:00"
repo_names: [extensions, kernel]
generated: {by: claude-code, at: "2026-12-18T11:46:10+08:00"}
---

# chorus ui routes to the Roda conventions: /units/:unit a show page, matchers, path, PATCH

## Spec

Bring chorus's ui plugin (stack `packages/chorus/ui/plugin.rb`, `ui/lib/chorus_ui.rb`) in line
with the [Roda apps conventions](026wmf03oc-roda-apps.md),
with what core/ui needs for it (`containers/ui/app.rb`, `plugin_routes.rb`, `lib/anfs/plugin.rb`).

- **`/units/:unit` is a real show page**, replacing `/items/units/:unit` (which shows only the
  feature catalog): the unit's description (its file's objective and body), its items through the
  existing `Views::Items::List` component filtered to the unit, its feature catalog as a section
  (`Views::Items::Catalog`), and a link to `/items?unit=<unit>`. The old path redirects.
  A plugin today owns one prefix (`/items`); a plugin route at a second top-level path is part of
  this (core/ui's `Anfs::Plugin` DSL), or the unit page lives in the plugin under a prefix the
  person agrees.
- **Ids and unit names through `symbol_matchers`**, defined once (`ChorusUi::ROUTE_ID` and
  `ROUTE_UNIT` are regexps used inline today); the item id pattern in one place for routes and
  actions (`ChorusUi::ID`).
- **URLs through the `path` plugin**: `item_path`, `unit_path`, `items_path(filters)`; no
  interpolated `"/items/#{id}"` in views or `attention` lines.
- **Writes as PATCH on the resource**: `PATCH /items/:id` (state, priority) mapped onto the
  existing job/action mechanism (`plugin_act`: same origin, `may_act?`, the argv from typed,
  checked params, run as a job, the Turbo Stream answer), replacing `POST /items/action` with
  `verb=`. core/ui gains `all_verbs` and a way for a plugin route to run an action as a job.

Acceptance: the Items pages behave as today; the new unit page shows the three sections; no
route has an inline regexp for an id; `rubocop` and both suites (`containers/ui` rspec,
`bin/plugin-spec` on chorus's ui) pass.

Not to be implemented with anfs-6uzof (the person, 2026-12-18): filed for later.

## Log

### 2026-12-18

- (claude-code, with anfs-v19zc) Done of this: `/units/:unit` is a show page (objective, its items
  through `Views::Items::List`, the catalog, its documents, its text, a link to `/items?unit=`),
  `/items/units/:unit` redirects (301), through core/ui 0.15's `Anfs::Plugin#branch` (core b14ea86;
  stack d133b4b); every URL from `ChorusUi::Paths` (item_path, unit_path, items_path, doc_path), the
  id pattern in one place (`ChorusUi::ID_PATTERN`: ID, ROUTE_ID, ITEM_FILE). Left: Roda's own
  `symbol_matchers` and `path` plugins in core (the routes match constants, not named symbols), and
  the writes as `PATCH /items/:id` with `all_verbs` (still `POST /items/action`, `verb=`).
- (claude-code) Done: the rest. core/ui 0.16 (core 2132776) loads Roda's `all_verbs`,
  `symbol_matchers`, `path`, `typecast_params` (a wrong shape: 400), `sessions` and `route_csrf`;
  a plugin declares `matcher` and `path` in its `define` block and `Anfs::Plugins#mount` registers
  them on the app as Roda's, so routes match by name and call `item_path`; views reach the same
  through their Phlex context (`context[:app]`), an attention's lines through `plugin.paths`. Writes:
  a plugin route of its own calls `plugin_act(verb, subject)` (same origin, the session's CSRF token,
  `may_act?` as before: `ANFS_UI_REMOTE_ACTIONS` unchanged), the action blocks kept as the
  mechanism (what a write may run); `POST /<plugin>/action` removed. chorus 0.20.1 (stack 6a213d2):
  matchers `:item_id`, `:unit`, `:doc_path` and its six paths in plugin.rb (`ChorusUi::Paths`,
  `ROUTE_*` gone), `PATCH /items/:id` with `state=` or `priority=`, the S/P/⌘K menus a `method="patch"`
  form whose action is the selected row's `data-write` (Turbo sends the meta token). Specs: core
  236 examples, chorus 67, JS 3, RuboCop clean; the running ui answers 200 on /items,
  /items/anfs-m8dwu, /units/ui, /docs; PATCH without or with a bad token or from another origin
  403, with the page's token and a bogus state 422 (no job), `POST /items/action` 404. The standard
  says what this taught (route_csrf's `check_header`, a session-wide token for a list's one form,
  Turbo's `method="patch"`, the action as the mechanism). Left: anfs-1kqgu (core's kinds' row
  actions, still `POST /<kind>/action`), anfs-km1rx (chorus docs outside ui/ naming the old names).
- 2026-12-19, `after: anfs-6uzof` taken out: what this needed from 6uzof was the Roda conventions
  page (`records/026wmf03oc-roda-apps.md`, written there and here since), not 6uzof's own plan (its
  T001-T010, consumers' docs), which "not to be implemented with" this says it is apart from.
