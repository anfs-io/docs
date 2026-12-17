---
type: item
id: anfs-ae0v
title: "telemetry 0.4.0: VictoriaLogs, syslog on 1514, the journald endpoint"
kind: plan
state: ready
unit: operations
after: [anfs-wesi]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T22:17:25+08:00"}
---

# telemetry 0.4.0: VictoriaLogs, syslog on 1514, the journald endpoint

A slice of anfs-9rxb (telemetry for an RWS site), accepted by the person 2026-12-17; the design and
answers are there.

## Log

### 2026-12-17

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
