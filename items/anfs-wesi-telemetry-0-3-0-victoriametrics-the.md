---
type: item
id: anfs-wesi
title: "telemetry 0.3.0: VictoriaMetrics, the metrics pipeline, Grafana source, bind hook"
kind: plan
state: done
unit_id: operations
created_at: "2026-12-17T22:17:29+08:00"
closed_at: "2026-12-17T22:41:49+08:00"
generated: {by: claude-code, at: "2026-12-17T22:17:25+08:00"}
---

# telemetry 0.3.0: VictoriaMetrics, the metrics pipeline, Grafana source, bind hook

A slice of anfs-9rxb (telemetry for an RWS site), accepted by the person 2026-12-17; the design and
answers are there.

## Log

### 2026-12-17

- state: ready → done (claude-code)
stack@79c9575 (stack/telemetry 0.3.0; not pushed). `pcm validate telemetry` passes (a temp
HOME), the bind hook's bats pass (podman stubbed); nothing was started on the Mac. Left: node2's
proof (`pcm up telemetry` healthy, a synthetic OTLP metric read back: README's "Verifying ingest
without an app"), then `state: done`.

- **VictoriaMetrics v1.158.0** single-node (`docker.io/victoriametrics/victoria-metrics`, the
  alpine image). OTLP through the collector's new metrics pipeline (`prometheusremotewrite`,
  resource attributes as labels: Prometheus names, what dashboard 23855 queries); Influx line
  protocol on its own listener (8089 TCP/UDP, or HTTP on 8428); Graphite on 2003 (TCP/UDP);
  Prometheus scraping from `vm-scrape.yml` (VictoriaMetrics, the collector's :8888) plus
  `scrape_config_files: scrape.d/*.yml` in the volume, re-read every 30 s: cim and dependents
  add files there. Grafana: a Prometheus datasource.
- **Ports** bind `TELEMETRY_LISTEN` (default 127.0.0.1; a site its management address).
  Grafana's anonymous access is `GRAFANA_ANONYMOUS`: Viewer (never admin) and localhost-only in
  dev, off on a site.
- **Retention**: `TEMPO_RETENTION` (1h; Tempo's config now expands env) and `VM_RETENTION` (1d,
  VictoriaMetrics' least); a site's in local.env (README "A site": 168h, 90d).
- **memory: 1280m** (estimate), with `VM_MEMORY_ALLOWED=256MiB`: pcm makes `memory:` every
  compose service's limit, and VictoriaMetrics would take 60% of it for caches.
- **bind**: `OTLP_HTTP`, `OTLP_GRPC`, `OTLP_TRACES`, `OTLP_METRICS`, `PROMETHEUS_REMOTE_WRITE`;
  the containers' names by default, `host=` for the published ports; `scrape=<host:port>,...`
  writes the job `pcm-<dependent>` into scrape.d, `unbind` removes it.
- **Gap (pcm):** a dependency is not put on the shared network for its dependents; only
  `PCM_ATTACHED_SERVICES` (default `postgres valkey`) or having dependencies of its own does.
  A dependent of telemetry cannot reach its container names unless the person adds telemetry
  there; bind warns. pcm could attach any service that something depends on.

## Log: proven on node2 (2026-12-17)

telemetry 0.4.1 (stack a912f9a; pcm 0.17.1's allowed-mount fix, core 1f94bdb, and 0.4.1's
victorialogs without a healthcheck were needed first: its image is scratch). `pcm up telemetry`
on node2: grafana and victoriametrics healthy; tempo, otel-collector, victorialogs running
(victorialogs' /health 200 from the host). Memory unchanged (8 GB used of 27). An OTLP metric read
back from VictoriaMetrics (`smoke_test` 42), an OTLP log and a syslog line (rfc5424, port 1514)
read back from VictoriaLogs, a trace from Tempo. `pcm bind telemetry` printed its eight keys and
the warning that telemetry is not on the shared network (anfs-38x8q). pve1-3 pushing to it is
anfs-gw0g's (node2's address, `TELEMETRY_LISTEN` off loopback).
