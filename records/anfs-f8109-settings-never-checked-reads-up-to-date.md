---
type: item
id: anfs-f8109
title: "Settings: never checked reads Up to date: say Not checked yet until the first check"
kind: bug
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-x3638]
name: encore
created_at: "2026-12-29T13:31:26+08:00"
generated: {by: claude, at: "2026-12-29T13:31:17+08:00"}
---

# Settings: never checked reads Up to date: say Not checked yet until the first check

The Settings page (/admin/settings), before the host's first check, says "Up to date · not checked
yet" while `anfs upgrade -n` finds 3 packages and 5 software ready (this Mac, 2026-12-29, right
after `stm install anfs/system`). After one check it says "8 updates are ready". Never checked is
not up to date: say "Not checked yet" (with Check now) until a check has run.
