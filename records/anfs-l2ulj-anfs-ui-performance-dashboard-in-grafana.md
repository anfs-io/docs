---
type: item
id: anfs-l2ulj
title: "anfs UI performance dashboard in Grafana: span metrics by http.route, provisioned from files"
kind: task
state: done
created_at: "2026-12-23T07:24:48+08:00"
generated: {by: claude-code, at: "2026-12-23T07:19:24+08:00"}
---

# anfs UI performance dashboard in Grafana: span metrics by http.route, provisioned from files

Approved by the person 2026-12-23. Done 2026-12-23 (extensions 4357a5e, telemetry 0.9.0 applied
with `pcm up telemetry`; the collector restarted for its config).

- **Span metrics** (`containers/telemetry/otel-collector-config.yaml`): the spanmetrics connector
  was already there, by `url.path` (a series per page: 110 for the ui, every item id). Its
  dimension is now `http.route` (plus `span_name`, method, status code): a bounded set once the
  ui sets it (anfs-d0ple). Names unchanged: `traces_span_metrics_calls_total`,
  `traces_span_metrics_duration_milliseconds_{bucket,sum,count}`. The old `url_path` series age
  out with VM's retention.
- **Alerts**: the rules group by `http_route` and `label_replace` it into `url_path`, the label
  anfsd's receiver (runtime `internal/hooks/hooks.go`) reads as the event's route. Follow-up for
  runtime: read `http_route` and drop the bridge.
- **Dashboard**: `dashboards/anfs/anfs-ui.json`, uid `anfs-ui`, the site provider, folder anfs
  (the alert rules' folder): requests/s, requests, p95, 5xx rate; requests/s and p95 by route;
  p50/p95/p99; 4xx/5xx by status; a routes table; Tempo's slow recent traces (TraceQL, `$slow`).
  `/grafana/d/anfs-ui/anfs-ui`. Every VictoriaMetrics panel answers through `/api/ds/query`; the
  Tempo table is searched by the browser (Grafana 11.6's backend refuses TraceQL search through
  `/api/ds/query`), its query checked through the datasource proxy.
- Until the ui restarts with anfs-d0ple, its spans have no `http.route`: the by-route panels show
  one `(none)` series and the traces are still named GET.
