---
type: item
id: anfs-ru1pn
title: "One operators list per machine for the ui and Grafana (ANFS_UI_OPERATORS set twice)"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: skylark
created_at: "2026-12-19T13:23:08+08:00"
generated: {by: claude-code, at: "2026-12-19T13:18:50+08:00"}
---

# One operators list per machine for the ui and Grafana (ANFS_UI_OPERATORS set twice)

anfs-3u87v proposes `ANFS_UI_OPERATORS` (tailnet logins) for the ui. telemetry's Grafana
(anfs-wt5vv, stack/telemetry 0.6.0) reads the same name for its Admins, from its own
`~/.config/pcm/containers/telemetry/local.env`. Until there is one machine-wide setting the
person keeps two copies in step (the ui's local.env and telemetry's). Options: a machine-wide
anfs setting pcm exports to every service that declares it, or the ui's value read by others.
