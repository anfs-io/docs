---
type: item
id: anfs-37q5x
title: "anfs-ui and the tenant console: OpenTelemetry to pcm's telemetry stack (evaluation)"
kind: idea
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-18T11:35:15+08:00"
generated: {by: claude-code, at: "2026-12-18T11:33:04+08:00"}
---

# anfs-ui and the tenant console: OpenTelemetry to pcm's telemetry stack (evaluation)

## Spec

The person, 2026-12-18 (in substance), after anfs-1nui0 (chorus UI item pages answered 404 for
valid 5-character ids: no exception, nothing noticed it): evaluate how anfs-ui
(core `containers/ui`, Roda) and later the tenant console (anfs-vg36, Roda) send telemetry to
pcm's `telemetry` stack, with off-the-shelf pieces only.

- No Rack middleware or library of ours where something off the shelf exists.
- GlitchTip/Sentry skipped for now.
- The OpenTelemetry Ruby SDK preferred (cnfs's partitia-telemetry is Rails-bound: reference only).
- Layers: signals (telemetry stack) -> events (the anfs bus) -> work (chorus items filed by an
  agent that dedupes). Signals never are the bug list.

An evaluation: no code changed. The findings, sources and the configuration in full:
[anfs-37q5x research](anfs-37q5x-anfs-ui-and-the-tenant-console.research.md).

## Findings, short

- Roda has no telemetry of its own: `common_logger` (a request line), `error_handler`,
  `not_found`/`status_handler` (hooks), no exporter, no instrumentation plugin.
- OpenTelemetry Ruby: traces Stable; metrics and logs Development. No Roda instrumentation; the
  Rack one (`opentelemetry-instrumentation-rack` 0.32.0) works with a plain Roda app by one `use`
  line in config.ru. It makes one span per request with the status code; only 5xx and exceptions
  it sees are errors (a 404 is not), and it emits no metrics.
- The stack (telemetry 0.5.0) takes OTLP on the collector's 4318/4317: traces to Tempo 3.0,
  metrics to VictoriaMetrics, logs to VictoriaLogs. No auth (127.0.0.1 or a management address),
  no alerting yet (anfs-soew). Proxmox already pushes OTLP metrics to it (cim).
- The ui reaches it at `http://host.containers.internal:4318`, the host's loopback on macOS and
  Linux (anfs-zwoc), as it reaches NATS today.

## Recommendation

1. anfs-ui sends **traces** with `opentelemetry-sdk` 1.14, `opentelemetry-exporter-otlp` 0.37 and
   `opentelemetry-instrumentation-rack` 0.32: a guarded block in config.ru (on only when
   `OTEL_EXPORTER_OTLP_ENDPOINT` is set), `untraced_endpoints: ["/up", "/stream"]`, and one
   `record_exception` line in the existing `error_handler` (it swallows the exception before Rack
   sees it).
2. One setting, `ANFS_UI_OTLP_ENDPOINT` (empty: off) in the ui's `.env.schema`, passed as
   `OTEL_EXPORTER_OTLP_ENDPOINT` with `OTEL_SERVICE_NAME=anfs-ui`; not `x-pcm.depends_on`, which
   would start telemetry with the ui.
3. The **request log** through Roda's `common_logger` with a stdlib `Logger` and the OTel logger
   bridge (`opentelemetry-logs-sdk`, `-exporter-otlp-logs`, `-instrumentation-logger`) to
   VictoriaLogs, with trace ids. Optional: Development status; take it with 1 or after it.
4. **No Ruby metrics.** The stack's collector adds the contrib `spanmetrics` connector (dimension
   `http.response.status_code`): request rate, errors and latency per service for every app that
   sends traces. A stack change, its own item.
5. Alerts (a 404 burst on a path, any 5xx) are vmalert rules on those metrics and on the log,
   when anfs-soew brings vmalert; they become events on the bus; the operations agent dedupes and
   files `anfs report`. Rules and queries are in the research, section 4.
6. The tenant console (anfs-vg36) takes the same lines in its shared Roda base.

**Decided:** the person accepted the recommendation (2026-12-18). 1 and 2 are built (Log); 4 is
anfs-u7vhm; 5 is anfs-soew's; 3 (logs) not taken yet; 6 with anfs-vg36.

## Log

### 2026-12-18

- The person accepted the recommendation. Built 1 and 2 (traces), core@267f40b, ui 0.14.0:
  `opentelemetry-sdk` 1.14.0, `-exporter-otlp` 0.37.1, `-instrumentation-rack` 0.32.0;
  `google-protobuf` 4.37.0 installs precompiled (aarch64-linux-gnu, Ruby 4.0.7): no Containerfile
  change. `Anfs::Telemetry` (lib/anfs/telemetry.rb) in config.ru, on only with
  `OTEL_EXPORTER_OTLP_ENDPOINT` (`ANFS_UI_OTLP_ENDPOINT`, empty by default); `/up` and `/stream`
  untraced; the error_handler records the exception and sets the span's status to error.
- Deviations: `require "rack/events"` before the instrumentation installs, else it falls back to
  its wrapping middleware; `untraced_endpoints` takes a mutable array (it compacts in place); a
  failed instrumentation install leaves the ui untraced rather than failing to boot.
- The collector down, read in the SDK and measured (closed port): spans queue in the
  BatchSpanProcessor (2048, oldest dropped), its own thread exports; the processor's 30 s export
  timeout overrides the exporter's, so both are set to 5 s; the exporter retries a refused
  connection 5 times with `rand(2**n)` s sleeps that the timeout does not cut (an export took
  5 to 17 s; off the request path). Median latency 2.5 vs 2.7 ms (off/on), memory flat, one
  warning a minute (our rate-limited error handler), `podman stop` 3 s (2 s for the last batch).
- Proved against the real stack (`pcm up telemetry`, then down): a 200, a 404 and a forced 500
  landed in Tempo, the 500 with status error and its `exception` event.
- 3 (logs) not taken. 4 filed as anfs-u7vhm (stacks); 5 is anfs-soew's. 6 waits for anfs-vg36.
- 2026-12-18: done (the person). Traces built (core 267f40b, ui 0.14.0); request logs left for later; the tenant-console part moot (anfs-7gf9c).
