---
type: item
id: anfs-56vab
title: "The ui's Observe: rail links to Grafana, deep links from hosts, events and traces, Home tiles"
kind: plan
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-wt5vv]
name: plow
created_at: "2026-12-19T12:46:16+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:54+08:00"}
---

# The ui's Observe: rail links to Grafana, deep links from hosts, events and traces, Home tiles

The ui does not rebuild telemetry; it links into Grafana with context, and shows a few numbers.

1. Rail, Observe section: Metrics, Logs, Traces, Dashboards → Grafana (same origin, /grafana),
   only when Grafana is configured (ANFS_UI_GRAFANA_URL or discovered).
2. Deep links: a host → its dashboard (`var-host=`); an event → Logs Explore around its time; an
   error event or a ui request → its Tempo trace; built by one helper, specced.
3. Home tiles from the VictoriaMetrics HTTP API (a few PromQL queries, cached briefly): hosts up,
   error rate, the ui's p95; native components, no iframes.
4. Follow the anfs-ui-page skill.
