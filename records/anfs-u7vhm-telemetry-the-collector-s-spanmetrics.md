---
type: item
id: anfs-u7vhm
title: "telemetry: the collector's spanmetrics connector (request rate, errors, latency from traces)"
kind: task
state: draft
unit_id: g3hz3eprph
name: dentist
created_at: "2026-12-18T11:57:15+08:00"
generated: {by: claude-code, at: "2026-12-18T11:56:42+08:00"}
---

# telemetry: the collector's spanmetrics connector (request rate, errors, latency from traces)

## Spec

From [anfs-37q5x](anfs-37q5x-anfs-ui-and-the-tenant-console.md), recommendation 4 (approved
2026-12-18): stack `containers/telemetry`'s collector adds the contrib `spanmetrics` connector
(dimension `http.response.status_code`, never `url.path`: ids in paths), traces pipeline to
`[otlp/tempo, spanmetrics]`, metrics pipeline takes `spanmetrics` as a receiver. Request rate,
errors and latency per service for every app that sends traces (anfs-ui sends them since core
ui 0.14), with no metrics code in the apps. The configuration and the PromQL are in the
[research](anfs-37q5x-anfs-ui-and-the-tenant-console.research.md), section 4; check the metric
names after remote write with VictoriaMetrics' `/api/v1/export` (the research is unsure of them).
The alert rules on these metrics are anfs-soew's (vmalert, deferred).
