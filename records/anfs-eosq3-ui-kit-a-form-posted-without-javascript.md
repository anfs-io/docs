---
type: item
id: anfs-eosq3
title: "ui-kit: a form posted without JavaScript gets a 403 (Origin null under no-referrer)"
kind: bug
state: draft
unit_id: 8mw2aomzbf
tags: [security]
name: lockbox
created_at: "2026-12-29T13:10:40+08:00"
generated: {by: claude, at: "2026-12-29T13:10:31+08:00"}
---

# ui-kit: a form posted without JavaScript gets a 403 (Origin null under no-referrer)

A form posted without JavaScript in the anfs ui (seen on lizard's Settings page, /admin/settings)
gets a 403: the page is served with `Referrer-Policy: no-referrer`, so the browser sends `Origin:
null`, and the ui-kit's origin check refuses it. The check belongs to the ui-kit (every plugin's
forms go through it): accept a same-origin post whose Origin is null only when no-referrer is ours,
or send `Referrer-Policy: same-origin`. Found by the updater-prod agent (anfs-x3638).
