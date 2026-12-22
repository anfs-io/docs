---
type: item
id: anfs-d0ple
title: "The ui's traces are all named GET: name root spans by route"
kind: task
state: draft
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T06:28:59+08:00"}
---

# The ui's traces are all named GET: name root spans by route

Found 2026-12-23 while the person clicked through the ui: every anfs-ui trace in Tempo has root
name `GET` (rootTraceName), so Grafana's trace list cannot tell pages apart; the path is only in
the `url.path` attribute. Name the root span by the route's pattern (`GET /:org`,
`GET /:org/items/:id`), not the raw path (bounded cardinality), and set `http.route`.
Seen in the same window: `/anfs` (Home) took 21.2 s and 8.6 s; most requests 20–50 ms.
