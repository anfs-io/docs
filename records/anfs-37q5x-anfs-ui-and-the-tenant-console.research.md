---
type: document
kind: research
created_at: "2026-12-18T11:35:15+08:00"
---

# anfs-37q5x research: anfs-ui (and the tenant console) to pcm's telemetry stack, off the shelf

For [anfs-37q5x](anfs-37q5x-anfs-ui-and-the-tenant-console.md). Written 2026-12-18. An evaluation:
no code changed in core or stack, nothing installed or run. Gem versions are rubygems.org's API
that day; anything not read in a source that day is marked *unsure*.

What was read (ours):

- core `containers/ui` 0.13.1: `Gemfile`, `config.ru`, `app.rb` (its Roda plugins), `compose.yml`,
  `.env.schema`, `container.yml`, `config/puma.rb`, `bin/serve`, `lib/anfs/bus.rb`.
- core AGENTS.md, pcm: "`host.containers.internal` is the host's loopback on both platforms"
  (anfs-zwoc), binding, `x-pcm.depends_on`.
- stack `containers/telemetry` 0.5.0: `compose.yml`, `.env.schema`, `otel-collector-config.yaml`,
  `container.yml`, `README.md`, `bind`.
- cim's kinds `pcm-telemetry` (README) and `telemetry` (`main.tf`, `variables.tf`).
- Items: anfs-9rxb (+ research), anfs-soew (vmalert to the bus, deferred), anfs-vg36 (tenant
  console), anfs-l00k and anfs-syxu (the bus), anfs-1nui0 (the motivating 404 bug), anfs-glhg.
- cnfs `partitia/partitia/telemetry` (README, gemspec), for reference only.

## 1. Roda's own plugins

From Roda's plugin list (roda.jeremyevans.net/documentation.html) and `common_logger.rb`'s source.
The ui already uses `heartbeat` (`/up`), `not_found` and `error_handler`.

| Plugin | Gives | For us |
|---|---|---|
| `common_logger` | One line per request, Common Log Format plus elapsed seconds, written by an after hook (`_roda_after_90__common_logger`). Takes any logger: `plugin :common_logger, Logger.new($stdout), method: :info`; without `method:` it calls `write` or `<<` | The request log. Given a stdlib `Logger` and `method: :info`, each line goes through `Logger#format_message`, which OTel's logger bridge hooks (section 2), so it lands in VictoriaLogs with the request's trace id |
| `filter_common_logger` | Skips lines for chosen requests | Leave `/up` and `/stream` (the SSE stream) out |
| `error_handler` | A block for any exception the routes raise; the response is the block's, status 500 | Already the ui's (`failure_page`). It swallows the exception before Rack sees it, so the OTel Rack span only gets status 500, not the exception: one line here records it (section 4) |
| `not_found` | A block for a response with status 404 and an empty body (no route matched, or a route left it empty) | Already the ui's. This is where anfs-1nui0 showed: the route's id pattern did not match, so `not_found` ran. No exception, just a 404 |
| `status_handler` | `not_found` generalised: a block per status (403, 404, 405, ...) | Same signal for other statuses, if wanted |
| `hooks` | `before` / `after` blocks around every request | Not needed: the Rack instrumentation times the request |
| `match_hook`, `match_hook_args` | A hook on every matched path segment (with the matchers and captures for `_args`) | The only way Roda could name a span by route (Roda has no route table). Our own code: not recommended now |
| `exception_page` | A debugging page for an exception | Dev only; unrelated to telemetry |
| `error_mail`, `error_email` | Mail on an exception | No (alerts go to the bus, anfs-soew) |
| `heartbeat` | `/up` | Excluded from tracing (`untraced_endpoints`) |

Roda has no instrumentation plugin and no ActiveSupport::Notifications integration (none in the
plugin list). Its own plugins give a request log and hooks for 404s and exceptions; none of them
exports anything.

## 2. OpenTelemetry Ruby today

### Signal status

opentelemetry.io/docs/languages/ruby (read 2026-12-18): **Traces Stable, Metrics Development, Logs
Development.**

### Gems (rubygems.org, 2026-12-18)

| Gem | Version | Date | Status / note |
|---|---|---|---|
| `opentelemetry-sdk` | 1.14.0 | 2026-12-08 | stable (traces); Ruby >= 3.3 |
| `opentelemetry-api` | 1.12.0 | 2026-12-08 | stable; pulled in by the SDK |
| `opentelemetry-exporter-otlp` | 0.37.1 | 2026-12-01 | traces over OTLP; default protocol `http/protobuf`; depends on `google-protobuf` (native) |
| `opentelemetry-instrumentation-rack` | 0.32.0 | 2026-11-17 | Rack server spans |
| `opentelemetry-logs-sdk` | 0.8.1 | 2026-10-13 | development |
| `opentelemetry-logs-api` | 0.7.0 | 2026-10-13 | development |
| `opentelemetry-exporter-otlp-logs` | 0.7.1 | 2026-12-01 | "Experimental OTLP Logs exporter" |
| `opentelemetry-instrumentation-logger` | 0.5.0 | 2026-10-06 | stdlib Logger -> OTel logs bridge |
| `opentelemetry-metrics-sdk` | 0.24.0 | 2026-12-16 | alpha ("things may break and APIs may change") |
| `opentelemetry-exporter-otlp-metrics` | 0.15.1 | 2026-12-01 | |
| `opentelemetry-instrumentation-all` | 0.103.0 | 2026-12-08 | every contrib instrumentation; not needed |
| `opentelemetry-instrumentation-roda` | none | | no such gem |

There is no Roda instrumentation: opentelemetry-ruby-contrib's `instrumentation/` has rack,
sinatra, grape, rails's parts and others, no roda. Vendors' Roda guides (Last9) use the Rack
instrumentation as below.

### The Rack instrumentation with a plain Roda app

It works: Roda is a Rack app. Sinatra's and Rails's instrumentations insert the middleware
themselves; for plain Rack it is one line in `config.ru`, from the instrumentation's own source
comment:

```ruby
use(*OpenTelemetry::Instrumentation::Rack::Instrumentation.instance.middleware_args)
```

What it does (`instrumentation.rb` and `middlewares/stable/event_handler.rb`, main, read
2026-12-18):

- Since 0.24 it is `Rack::Events` with an `EventHandler` (`use_rack_events: true`), not a wrapping
  middleware. One SERVER span per request, stable HTTP semantic conventions by default since 0.30
  (`http.request.method`, `url.path`, `http.response.status_code`, `client.address` since 0.32).
- Span name: the method (`GET`) unless `url_quantization:` (a lambda) is given. No route name:
  Roda has none to give.
- Span status error only on 5xx (`response.server_error?`) or an exception reaching
  `on_error` (`record_exception`). **A 404 is not an error**: it is a span with
  `http.response.status_code = 404` and status unset.
- Options: `untraced_endpoints` (exact `PATH_INFO`s), `untraced_requests` (a lambda),
  `allowed_request_headers`, `allowed_response_headers`, `url_quantization`,
  `record_frontend_span`, `response_propagators`, `use_rack_events`.
- **It emits no metrics** (CHANGELOG to 0.32.0 mentions none; the handler creates spans only).
- `OpenTelemetry::Instrumentation::Rack.current_span` returns the request's span; the handler
  attaches the span's context for the request, so `OpenTelemetry::Trace.current_span` is it too.

### Configuration from the environment

The SDK reads the standard variables (`sdk/configurator.rb`, `logs_sdk/.../configurator_patch.rb`,
`metrics_sdk/.../configurator_patch.rb`):

- `OTEL_TRACES_EXPORTER`, `OTEL_LOGS_EXPORTER`, `OTEL_METRICS_EXPORTER`: each defaults to `otlp`
  when its SDK gem is loaded (`none`, `console` too).
- `OTEL_EXPORTER_OTLP_ENDPOINT` (the base, `/v1/<signal>` appended), per-signal
  `..._TRACES_ENDPOINT` etc., `OTEL_EXPORTER_OTLP_PROTOCOL` (default `http/protobuf`),
  `OTEL_SERVICE_NAME`, `OTEL_RESOURCE_ATTRIBUTES`, `OTEL_PROPAGATORS`.
- `OTEL_SDK_DISABLED=true`: `OpenTelemetry::SDK.configure` logs a warning and returns. With the
  SDK not configured the API is a no-op (a span is a non-recording one).
- The SDK would otherwise send to `localhost:4318` when no endpoint is set, so "off when unset" is
  our guard: configure only when `OTEL_EXPORTER_OTLP_ENDPOINT` is set.

### cnfs's partitia-telemetry (reference only)

It bridges `ActiveSupport::Notifications` to spans (API only) and has a Rails generator that adds
`opentelemetry-sdk`, `-exporter-otlp`, `-instrumentation-rack`, `-action_pack`, `-action_view`.
Its Rack part is the same off-the-shelf piece we would use; the ActionPack part is what names a
Rails span by route, which Roda has no equivalent of. Nothing of it applies to Roda without Rails;
not used.

## 3. What our telemetry stack accepts

stack `containers/telemetry` 0.5.0 (compose.yml, otel-collector-config.yaml, .env.schema):

| Port (host, binds `TELEMETRY_LISTEN`, 127.0.0.1 in dev) | Service | Takes |
|---|---|---|
| 4318 | otel-collector (contrib 0.128.0) | OTLP/HTTP `/v1/traces`, `/v1/metrics`, `/v1/logs` (protobuf and JSON) |
| 4317 | otel-collector | OTLP/gRPC |
| 8428 | VictoriaMetrics v1.158.0 | PromQL, remote write, Influx; its own OTLP `/opentelemetry/v1/metrics` exists but the stack sends through the collector |
| 9428 | VictoriaLogs v1.56.0 | LogsQL, `/insert/opentelemetry/v1/logs`, `/insert/journald`, jsonline |
| 8080 | Grafana 11.6.16 | Tempo, VictoriaMetrics, VictoriaLogs datasources |
| 1514, 2003, 8089 | syslog, Graphite, Influx | devices |

The collector's pipelines: traces -> `otlp/tempo` (**Tempo 3.0.2 is the trace store**, monolithic,
TraceQL, recent-data TraceQL metrics from its live-store); metrics -> `prometheusremotewrite` to
VictoriaMetrics with `resource_to_telemetry_conversion` (so `service.name` becomes the label
`service_name`, names get Prometheus suffixes); logs -> `otlphttp` to VictoriaLogs (resource
attributes become stream fields: `service.name` is a stream field; the body is `_msg`; `trace_id`,
`span_id`, `severity_text` are fields: VictoriaLogs' OpenTelemetry ingestion docs).

- **Auth**: none on any ingest port; the address is the guard (127.0.0.1 in dev, a site's
  management address). TLS and auth are "Not yet" in its README.
- **Alerts**: none in the stack. vmalert and Alertmanager are deferred (anfs-soew, anfs-9rxb's
  design: vmalert -> Alertmanager -> a webhook that puts an alert event on the bus).
- **Binding**: `pcm bind telemetry --as <app> host=...` or `x-pcm.depends_on: {telemetry: {}}`
  gives `PCM_TELEMETRY_OTLP_HTTP` (for `OTEL_EXPORTER_OTLP_ENDPOINT`) and per-signal URLs. A
  `depends_on` makes telemetry a dependency that starts with the dependent: not "off when unset".
- **Proxmox** already sends OTLP metrics to the collector's 4318 (cim's `telemetry` kind:
  `proxmox_metrics_server` type `opentelemetry`, path `/v1/metrics`, gzip; and `pcm-telemetry` on a
  site host), so the OTLP/HTTP path is proven end to end on a site; the stack's README has curl
  smoke tests for all three signals.
- VictoriaTraces (VictoriaMetrics' trace store, OTLP in, Jaeger and Tempo-style query APIs) exists
  as an alternative to Tempo; not needed while Tempo is in the stack.

## 4. The minimal setup (anfs-ui; the tenant console the same)

### Gems

```ruby
# Telemetry, off unless OTEL_EXPORTER_OTLP_ENDPOINT is set (config.ru)
gem "opentelemetry-sdk", "~> 1.14"
gem "opentelemetry-exporter-otlp", "~> 0.37"
gem "opentelemetry-instrumentation-rack", "~> 0.32"
# Logs (development status in Ruby): the request log through stdlib Logger
gem "opentelemetry-logs-sdk", "~> 0.8"
gem "opentelemetry-exporter-otlp-logs", "~> 0.7"
gem "opentelemetry-instrumentation-logger", "~> 0.5"
```

No metrics gems: request metrics come from the spans in the collector (below). The three logs
gems are optional; traces alone already answer the motivating bug.

### config.ru (before `run`)

```ruby
if ENV["OTEL_EXPORTER_OTLP_ENDPOINT"].to_s != ""
  require "opentelemetry/sdk"
  require "opentelemetry/exporter/otlp"
  require "opentelemetry/instrumentation/rack"
  require "opentelemetry-logs-sdk"
  require "opentelemetry/exporter/otlp_logs"
  require "opentelemetry/instrumentation/logger"
  OpenTelemetry::SDK.configure do |c|
    c.use "OpenTelemetry::Instrumentation::Rack", untraced_endpoints: ["/up", "/stream"]
    c.use "OpenTelemetry::Instrumentation::Logger"
  end
  use(*OpenTelemetry::Instrumentation::Rack::Instrumentation.instance.middleware_args)
end
```

*Unsure*: the exact require paths of the logs gems (`opentelemetry-logs-sdk` vs
`opentelemetry/sdk/logs`); check against each gem's README when it is built. `OTEL_SERVICE_NAME`
names the service; `c.service_name` is not needed.

### app.rb (two lines)

```ruby
plugin :common_logger, Logger.new($stdout), method: :info   # the request log; to VictoriaLogs via the bridge
# in the existing error_handler block, first line:
OpenTelemetry::Trace.current_span.record_exception(error) if defined?(OpenTelemetry::Trace)
```

`record_exception` adds the span event `exception` (`exception.type`, `.message`, `.stacktrace`);
the 500 already makes the span's status error. With telemetry off the API is not loaded (guard)
or is a no-op. Plus `filter_common_logger` for `/up` and `/stream` if those lines are noise.

### Settings (pcm: .env.schema and compose.yml)

```sh
# .env.schema
## Telemetry: the OTLP/HTTP collector (stack/telemetry). Empty: off.
# On this machine: http://host.containers.internal:4318 (the host's loopback, both platforms).
# @type=string
ANFS_UI_OTLP_ENDPOINT=
```

```yaml
# compose.yml, ui.environment
OTEL_EXPORTER_OTLP_ENDPOINT: "${ANFS_UI_OTLP_ENDPOINT}"
OTEL_SERVICE_NAME: anfs-ui
OTEL_RESOURCE_ATTRIBUTES: "deployment.environment=${RACK_ENV:-development}"
```

The person turns it on with `ANFS_UI_OTLP_ENDPOINT=http://host.containers.internal:4318` in
`~/.config/pcm/containers/ui/local.env` and `pcm up telemetry`. Not `x-pcm.depends_on`: that would
make telemetry start with the ui (section 5).

### One change in the stack (later, its own item): span metrics

The collector-contrib `spanmetrics` connector (alpha) turns spans into RED metrics, so alerting on
the ui needs no metrics code in Ruby:

```yaml
connectors:
  spanmetrics:
    dimensions:
      - name: http.response.status_code
service:
  pipelines:
    traces:  {receivers: [otlp], processors: [batch], exporters: [otlp/tempo, spanmetrics]}
    metrics: {receivers: [otlp, spanmetrics], processors: [batch], exporters: [prometheusremotewrite/victoriametrics]}
```

It produces `traces.span.metrics.calls` (a counter) and `traces.span.metrics.duration` (a
histogram), by `service.name`, `span.name`, `span.kind`, `status.code` plus the dimensions. After
remote write *unsure* of the exact names: expect `traces_span_metrics_calls_total` and
`traces_span_metrics_duration_milliseconds_bucket`, with `service_name`, `status_code`,
`http_response_status_code`; check with `/api/v1/export` once it runs. It serves every app that
sends traces (the tenant console, cnfs's Rails apps), not only the ui.

### Where it lands

| Signal | Path | Store | Query |
|---|---|---|---|
| A request (any status) | Rack span -> collector | Tempo | TraceQL `{ resource.service.name = "anfs-ui" && span.http.response.status_code = 404 }` |
| An exception | `record_exception` in `error_handler`, status 500 | Tempo (span event); span metrics with `status_code="STATUS_CODE_ERROR"` | TraceQL `{ resource.service.name = "anfs-ui" && status = error }` |
| The request log | `common_logger` -> Logger -> logs bridge | VictoriaLogs (`service.name` stream, `trace_id`) | LogsQL below |
| Request rate, errors, latency | span metrics (connector) | VictoriaMetrics | PromQL below |

### The 404 burst (anfs-1nui0) and an exception, queried and alerted

LogsQL (VictoriaLogs; the line is Common Log Format, `"GET /items/anfs-m8dwu HTTP/1.1" 404 ...`):

```
service.name:"anfs-ui" _time:15m
  | extract '"<method> <path> <proto>" <status> '
  | filter status:=404
  | stats by (path) count() as hits
  | sort by (hits desc)
```

PromQL (VictoriaMetrics, with span metrics):

```
sum by (service_name) (rate(traces_span_metrics_calls_total{http_response_status_code="404"}[5m]))
```

vmalert rules, once anfs-soew adds vmalert (VictoriaLogs rules need a group of `type: vlogs` and
`-datasource.url` at VictoriaLogs, per VictoriaLogs' vmalert docs; metrics rules the default type):

```yaml
groups:
  - name: anfs-ui-logs
    type: vlogs
    interval: 5m
    rules:
      - alert: UiNotFoundBurst
        expr: 'service.name:"anfs-ui" | extract ''"<method> <path> <proto>" <status> '' | filter status:=404 | stats by (path) count() as hits | filter hits:>10'
        annotations: {summary: "anfs-ui: {{ $labels.path }} answered 404 {{ $value }} times in 5m"}
  - name: anfs-ui-metrics
    rules:
      - alert: UiServerErrors
        expr: sum by (service_name) (increase(traces_span_metrics_calls_total{status_code="STATUS_CODE_ERROR"}[5m])) > 0
        for: 0m
```

A 404 is normal (a typo, a scanner); a burst on one path, or 404s on paths the app itself links,
is the signal. The rule says "many 404s on `/items/<id>`"; whether it is a bug is the agent's call
(section 6).

## 5. Gaps and risks

1. Ruby OTel logs and metrics are Development (logs exporter: "Experimental"; metrics SDK alpha).
   Traces are stable. Mitigation: traces carry everything the motivating bug needs; logs are
   optional; no Ruby metrics at all (span metrics in the collector instead).
2. No route names: spans are `GET` with `url.path`. Span metrics by `span.name` are per method,
   not per route; `url.path` as a metrics dimension is high-cardinality (ids in paths): keep it
   out of span metrics, query it in Tempo or VictoriaLogs. `url_quantization` (a lambda of ours)
   or a `match_hook` could name routes later.
3. `error_handler` hides exceptions from the Rack handler: the one `record_exception` line is
   needed, or exceptions are a bare 500.
4. A 404 is not an error status anywhere in OTel: alerting on it is a rule on status codes
   (span metrics or the log), not on errors.
5. No alerting in the stack yet (anfs-soew deferred). Until then: Grafana Explore, and the
   queries above by hand or by an agent.
6. No auth or TLS on ingest; fine on 127.0.0.1 and a management network, not for a tenant console
   reached across sites (the tenant console's telemetry is the site's: anfs-5l2i).
7. Reaching it from podman on this Mac: the ui is a container, telemetry publishes on the Mac's
   127.0.0.1. `host.containers.internal` is the host's loopback on macOS (gvproxy) and on Linux
   (core/podman's pasta mapping, anfs-zwoc), the same way the ui already reaches NATS on
   127.0.0.1:47222. So `http://host.containers.internal:4318` works on both, with nothing on the
   shared network. Telemetry is not running on this Mac today (`pcm ps` shows only ui).
8. `/stream` (SSE) is a request that never ends: untraced, or every open page is a span open for
   hours.
9. Long-lived threads: the batch processors export from a background thread; Puma here is single
   mode (threads 4..32, no workers), so no fork re-init is needed. `force_shutdown_after 1` may
   drop the last batch on shutdown: acceptable.
10. `google-protobuf` (the OTLP exporters) is a native gem: Ruby 4.0.7-slim needs a precompiled
    platform gem or a build toolchain in the dev image. *Unsure* until `bundle install` runs there.
11. The rack instrumentation's `use_rack_events` with Roda's `freeze` and the Unreloader in
    development: expected fine (it is outside the app), *unsure* until run.
12. Memory: the stack is 1536m in all on the Mac's podman machine; pcm resizes the machine when
    needed.

## 6. Layers: signals -> events -> work

The person's agreed model: signals are not the bug list. Telemetry holds signals; the bus carries
events; work is chorus items, filed by an agent that dedupes.

```mermaid
flowchart LR
  subgraph S[signals: stack/telemetry]
    UI[anfs-ui / tenant console<br/>OTel Rack spans, request log] -->|OTLP/HTTP 4318| COL[otel-collector]
    PVE[Proxmox, hosts, devices] --> COL
    COL --> TEMPO[(Tempo: traces)]
    COL -->|spanmetrics| VM[(VictoriaMetrics)]
    COL --> VL[(VictoriaLogs)]
  end
  subgraph E[events: the anfs bus, NATS JetStream]
    VMA[vmalert rules<br/>anfs-soew] --> AM[Alertmanager] -->|webhook| RX[receiver] --> BUS{{stream ANFS}}
  end
  subgraph W[work: chorus]
    AG[operations agent<br/>dedupes] -->|anfs report / chorus new item| ITEMS[(items in docs)]
  end
  VM --> VMA
  VL --> VMA
  BUS --> AG
  BUS --> UIEV[anfs-ui /events, notifications]
  AG -.reads.-> TEMPO
  AG -.reads.-> VL
```

- **Signals** (logs, metrics, traces with their exceptions) stay in the telemetry stack, with its
  retention. Nothing reads them as a list of bugs.
- **Events**: a rule that fires becomes one event on the bus (anfs-9rxb's design: vmalert ->
  Alertmanager -> a webhook receiver that publishes; anfs-soew). anfs-ui already reads the bus as
  NATS's `reader` (durable consumer `ui` on stream `ANFS`, `lib/anfs/bus.rb`) and shows events, so
  an alert shows there with no new ui code. Alertmanager's grouping and repeat interval are the
  first dedupe.
- **Work**: the operations agent (woken on the alert event) reads the signals behind it (the
  LogsQL and TraceQL above), decides whether it is a bug, and files one with `anfs report` or
  `chorus new item`, deduping against open items (same service, path pattern, status). One item
  per cause, not per alert. anfs-1nui0 would have been: alert "404 burst on /items/<id>" ->
  agent sees 5-character ids failing, 4-character ones working -> one bug.

## Sources (read 2026-12-18)

- https://opentelemetry.io/docs/languages/ruby/ (status table)
- https://github.com/open-telemetry/opentelemetry-ruby-contrib/blob/main/instrumentation/rack/README.md
- https://raw.githubusercontent.com/open-telemetry/opentelemetry-ruby-contrib/main/instrumentation/rack/lib/opentelemetry/instrumentation/rack/instrumentation.rb
- https://raw.githubusercontent.com/open-telemetry/opentelemetry-ruby-contrib/main/instrumentation/rack/lib/opentelemetry/instrumentation/rack/middlewares/stable/event_handler.rb
- https://raw.githubusercontent.com/open-telemetry/opentelemetry-ruby-contrib/main/instrumentation/rack/CHANGELOG.md
- https://raw.githubusercontent.com/open-telemetry/opentelemetry-ruby-contrib/main/instrumentation/logger/README.md and its `patches/logger.rb`, `instrumentation.rb`
- https://api.github.com/repos/open-telemetry/opentelemetry-ruby-contrib/contents/instrumentation (no roda)
- https://github.com/open-telemetry/opentelemetry-ruby/tree/main/metrics_sdk (README)
- opentelemetry-ruby main: `sdk/lib/opentelemetry/sdk.rb`, `sdk/lib/opentelemetry/sdk/configurator.rb`, `logs_sdk/lib/opentelemetry/sdk/logs/configurator_patch.rb`, `metrics_sdk/lib/opentelemetry/sdk/metrics/configurator_patch.rb`
- https://rubygems.org/api/v1/gems/<name>.json for every gem in section 2
- https://roda.jeremyevans.net/documentation.html; https://raw.githubusercontent.com/jeremyevans/roda/master/lib/roda/plugins/common_logger.rb
- https://raw.githubusercontent.com/open-telemetry/opentelemetry-collector-contrib/main/connector/spanmetricsconnector/README.md
- https://docs.victoriametrics.com/victorialogs/data-ingestion/opentelemetry/
- https://docs.victoriametrics.com/victorialogs/vmalert/
- https://docs.victoriametrics.com/victoriametrics/integrations/opentelemetry/
- https://docs.victoriametrics.com/victoriatraces/
- https://last9.io/docs/integrations/frameworks/ruby/roda/ (a vendor's Roda guide: Rack instrumentation; search result only)
