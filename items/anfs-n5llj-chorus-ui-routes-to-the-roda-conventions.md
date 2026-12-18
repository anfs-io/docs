---
type: item
id: anfs-n5llj
title: "chorus ui routes to the Roda conventions: /units/:unit a show page, matchers, path, PATCH"
kind: task
state: draft
unit: chorus
created: 2026-12-18
repos: [stack, core]
after: [anfs-6uzof]
generated: {by: claude-code, at: "2026-12-18T11:46:10+08:00"}
---

# chorus ui routes to the Roda conventions: /units/:unit a show page, matchers, path, PATCH

## Spec

Bring chorus's ui plugin (stack `packages/chorus/ui/plugin.rb`, `ui/lib/chorus_ui.rb`) in line
with the [Roda apps conventions](../standards/roda-apps.md),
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
