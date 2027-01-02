---
type: item
id: anfs-6kdf7
title: "A searched list of a kind with no action is a 500 (Admin's Stacks, status:partial)"
kind: bug
state: ready
unit_id: 8mw2aomzbf
priority: 2
name: heifer
created_at: "2026-12-31T10:02:30+08:00"
generated: {by: claude, at: "2026-12-31T10:02:31+08:00"}
---

# A searched list of a kind with no action is a 500 (Admin's Stacks, status:partial)

Found by the console sweep of every rail page (fix-demo-links, 2026-12-31): `/admin/stacks?q=status:partial`,
the link Admin's Home gives for a partial stack, is a 500, "NoMethodError: undefined method '[]' for nil"
at the ui-kit's `lib/views/panel.rb:190` (`Views::Panel#text`).

A kind that declares no `action` (stacks: `KIND_DEFAULTS` `action: nil`) crashes `text(row)`, which runs only
when the list is searched (`?q=`): `@kind.action[row]&.first`. The same at line 199 (`column_cell`, with
jobs): `@kind.action[row]&.last`.

The fix is in the sdk's `ui-kit/` (`@kind.action&.call(row)`, both places, with a test of a kind with no
action searched), then `bin/vendor-ui-kit` into kernel `containers/ui` (and the fleet ui's), whose suite and a
headless load of `/admin/stacks?q=status:partial` prove it.
