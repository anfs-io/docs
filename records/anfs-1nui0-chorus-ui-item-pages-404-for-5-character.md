---
type: item
id: anfs-1nui0
title: "chorus UI: item pages 404 for 5-character ids (the id route allows 4 only)"
kind: bug
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-18T11:16:31+08:00"
generated: {by: claude-code, at: "2026-12-18T11:15:51+08:00"}
---

# chorus UI: item pages 404 for 5-character ids (the id route allows 4 only)

Found by the person (2026-12-18): `/items/anfs-m8dwu` says Not found; `/items/anfs-dnae` works.
chorus now makes 5-character ids (anfs-m8dwu, anfs-1nui0), and the UI's `ChorusUi::ID` and
`ROUTE_ID` (stack packages/chorus/ui/lib/chorus_ui.rb) match `[a-z0-9]{4}` only, so every newer
item's page, state and priority change 404s. **Fix:** `[a-z0-9]{4,}`; a spec for a 5-character id.
- 2026-12-18: fixed in stack chorus 0.18.1 (`{4,}`, a spec); 53 examples pass, rubocop clean.
