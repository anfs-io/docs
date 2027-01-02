---
type: item
id: anfs-hcn1g
title: "ui dev reload: an edit to views/events.rb breaks pages until a restart (no Views::FilterSidebar)"
kind: bug
state: draft
unit_id: 8mw2aomzbf
name: buckle
created_at: "2026-12-18T16:18:06+08:00"
generated: {by: claude-code, at: "2026-12-18T16:17:43+08:00"}
---

# ui dev reload: an edit to views/events.rb breaks pages until a restart (no Views::FilterSidebar)

Found during anfs-kygen (core/ui 0.20.0), in a development ui (the dev image, `RACK_ENV=development`):
after an edit to `views/events.rb` alone, every page answered 500 with
`NameError: uninitialized constant Views::FilterSidebar` until the container restarted. `events.rb`
loads its sidebar with `require_relative "filter_sidebar"`; the reloader (rack-unreloader, which
reloads `views/`) seems to drop `Views::FilterSidebar` when it reloads `events.rb`, and the
`require_relative` does not load it again (already in `$LOADED_FEATURES`). Likely the same for any
view that `require_relative`s another view. The README says views reload on the next request.

**Done when:** an edit to `views/events.rb` in a development ui shows on the next request, no 500.
