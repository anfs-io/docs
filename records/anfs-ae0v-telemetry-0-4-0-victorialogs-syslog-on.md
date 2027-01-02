---
type: item
id: anfs-ae0v
title: "telemetry 0.4.0: VictoriaLogs, syslog on 1514, the journald endpoint"
kind: plan
state: done
unit_id: ov6mkzcl1q
blocked_by_ids: [anfs-wesi]
created_at: "2026-12-17T22:17:29+08:00"
closed_at: "2026-12-17T22:41:50+08:00"
generated: {by: claude-code, at: "2026-12-17T22:17:25+08:00"}
---

# telemetry 0.4.0: VictoriaLogs, syslog on 1514, the journald endpoint

A slice of anfs-9rxb (telemetry for an RWS site), accepted by the person 2026-12-17; the design and
answers are there.

## Log

### 2026-12-17

- state: ready → done (claude-code)
stack@0fafd29 (stack/telemetry 0.4.0; not pushed). `pcm validate telemetry` and the bind bats
pass; nothing was started on the Mac. Left: node2's proof (`pcm up telemetry` healthy, a
synthetic OTLP log and a syslog line read back: README's "Verifying ingest without an app"),
then `state: done`.

- **VictoriaLogs v1.56.0** single-node (`docker.io/victoriametrics/victoria-logs`), 9428:
  OTLP logs from the collector's new logs pipeline (`otlphttp` to
  `/insert/opentelemetry/v1/logs`), journald upload at `/insert/journald`. Syslog on **1514**
  TCP and UDP with VictoriaLogs' own listener (RFC 3164 and 5424 detected, `useRemoteIP`), not
  the collector's syslog receiver: one protocol per receiver there, and a format to fix.
- **Grafana plugin** `victoriametrics-logs-datasource` 0.36.1 (Apache-2.0, LICENSE checked;
  Grafana-signed), pinned by `VL_PLUGIN_VERSION`, `GF_PLUGINS_PREINSTALL` with
  `GF_PLUGINS_PREINSTALL_ASYNC=false` (Grafana 11.6's keys; 12+ renames async to sync: check on
  `pcm upgrade`), kept in the volume's `grafana-plugins`. Needs grafana.com reachable on the
  first start.
- `VL_RETENTION` (1d; a site 30d), `VL_MEMORY_ALLOWED=128MiB`, memory: 1536m (estimate).
- **bind** adds `OTLP_LOGS`, `SYSLOG`, `JOURNALD`.
- cim's telemetry kind still outputs syslog on UDP 514 (anfs-9rxb slice 4 fixes it to 1514).

## Log: proven on node2 (2026-12-17)

telemetry 0.4.1 (stack a912f9a; pcm 0.17.1's allowed-mount fix, core 1f94bdb, and 0.4.1's
victorialogs without a healthcheck were needed first: its image is scratch). `pcm up telemetry`
on node2: grafana and victoriametrics healthy; tempo, otel-collector, victorialogs running
(victorialogs' /health 200 from the host). Memory unchanged (8 GB used of 27). An OTLP metric read
back from VictoriaMetrics (`smoke_test` 42), an OTLP log and a syslog line (rfc5424, port 1514)
read back from VictoriaLogs, a trace from Tempo. `pcm bind telemetry` printed its eight keys and
the warning that telemetry is not on the shared network (anfs-38x8q). pve1-3 pushing to it is
anfs-gw0g's (node2's address, `TELEMETRY_LISTEN` off loopback).
