---
type: item
id: anfs-s9ddq
title: "telemetry: Grafana's database is not on a volume, so a recreate drops tokens and alert state"
kind: bug
state: draft
unit_id: operations
name: mouse
created_at: "2026-12-22T22:11:35+08:00"
generated: {by: claude-code, at: "2026-12-22T22:11:27+08:00"}
---

# telemetry: Grafana's database is not on a volume, so a recreate drops tokens and alert state

Found during anfs-mszto's cutover (2026-12-22). `pcm up telemetry` recreated `telemetry_grafana_1`;
its mounts are provisioning files and dashboards only, and `/var/lib/grafana` (grafana.db) is in
the container's own layer. So a recreate loses the service accounts and their tokens, the alert
rules' state and anything made in the UI.

Seen: the `grafana` MCP server (started at session start with a Viewer token from `pcm bind
telemetry --as anfs-agents token=read`) answered 401 to every call afterwards; a fresh bind made a
new token (200). `grafana-token`'s KEPT path cannot help when the database is gone.

Fix: a named volume for `/var/lib/grafana` (its database), keeping the bind mounts under it; a
test that recreates the container and checks a kept token still answers 200. Until then: after
`pcm up telemetry`, reconnect the `grafana` MCP server (`/mcp`).
