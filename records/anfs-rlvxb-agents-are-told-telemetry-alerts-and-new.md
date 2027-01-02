---
type: item
id: anfs-rlvxb
title: "Agents are told: telemetry alerts and new GlitchTip issues become events an agent acts on"
kind: plan
state: draft
unit_id: ov6mkzcl1q
blocked_by_ids: [anfs-mszto]
name: stagecoach
created_at: "2026-12-22T19:25:09+08:00"
generated: {by: claude-code, at: "2026-12-22T19:24:59+08:00"}
---

# Agents are told: telemetry alerts and new GlitchTip issues become events an agent acts on

Stage 2 of anfs-mszto (the person, 2026-12-22). Spanmetrics (anfs-u7vhm) and alert rules (anfs-soew: a route's latency over its threshold, 5xx, a new GlitchTip issue) become events on the bus; a dispatch rule starts the operations agent with the alert, its trace or issue, and the space it belongs to. Proven with a deliberate test error and a deliberate slow test route, not the real slow page.

## How it reaches an agent (proposed, Claude, 2026-12-22; discussed with the person, not decided)

1. Push (the trigger): GlitchTip project alerts (a new issue, a spike) and vmalert or Grafana
   alerting (a route's p95 over its threshold, any 5xx) post to webhooks; a small receiver in anfsd
   (localhost) turns each into an event on the bus (`telemetry.alert`, `error.created`: service,
   route, trace or issue link, fingerprint); a dispatch rule starts the operations agent with it.
2. Pull (the fallback): an anfsd rule queries GlitchTip's API and VictoriaMetrics every few minutes
   and raises the same events; no inbound endpoint, a delay, logic duplicated.
3. MCP (the investigation): the agent queries the data itself: Grafana's MCP server (traces, logs,
   metrics) and GlitchTip through Sentry's API or MCP server.
4. The inbox only: alerts to the person, who starts the agent (the safe default; not the
   unprompted test).
Proposed: 1 to trigger, 3 to investigate; a fingerprint dedupe (one bug, one agent), a rate and
the dispatch budget, the policy (anfs-m1y4f) deciding what the agent does alone (investigate,
fix on a branch) and what waits for the person (merge, the ui restart); the job closed when the
alert clears. Dispatch is paused on this machine (since 2026-12-16): stage 3 needs it resumed,
the person's call.

Open: 1) webhooks plus MCP, polling as fallback? 2) the receiver in anfsd or its own service?
3) the operations agent through dispatch, or a dedicated site-reliability agent?

## Built (Claude, 2026-12-22, on branch mszto; not merged)

Options 1 and 3, as proposed. Open question 2 is answered by the build: the receiver is in anfsd,
because it fits its design: it is one more writer into the machine scope of the event log, like
its podman follower, and the shipper puts what it writes on the bus; no new service, no new
credentials to NATS.

- The receiver: runtime's `internal/hooks`, on with `ANFSD_HOOKS_PORT` (off by default), on
  127.0.0.1 only, a token in every path (`anfsd hooks url glitchtip|grafana`), 10 posts a second, 1
  MiB a body. GlitchTip's new issue becomes `error.created` (subject `glitchtip:<org>/issues/<id>`:
  service, issue link, title, culprit, release, environment, trace_id); Grafana's alert
  `telemetry.alert` (subject `grafana:<fingerprint>`: status, alert, service, route, status_code,
  summary, value, link). Deduped by fingerprint: written again when its status changes or a day
  later. Both types are in anfs-io/events' REGISTRY.md. `anfsd hooks serve` runs it alone.
- The sources: GlitchTip's project alert (glitchtip bind `webhook=anfsd`, with the issue's
  trace_id tag); Grafana alerting (not vmalert: Grafana is already there and provisions from
  files) over spanmetrics from the collector (anfs-u7vhm's metrics): a slow route (p95 over 5
  minutes above 1 s) and any 5xx, one webhook contact point.
- MCP: Grafana's (mcp-grafana `--disable-write`, a Viewer service account's token) and
  GlitchTip's own built-in MCP server (a read-scoped API token in a header its helper prints),
  declared in the anfs space's `space.yml` (`mcp:`, new in wsm: handed to each harness adapter;
  Claude Code's writes the space's `.mcp.json`). A dispatched run gets neither
  (`--strict-mcp-config`); which servers a run gets is open.
- No dispatch rule (dispatch is paused on this machine; the person decides).

Proven: anfs-mszto's Log. Open still: 1 (polling as a fallback: not built), 3, and which MCP
servers a dispatched run gets (its action level, anfs-3cvx's "the level is the set of tools").

Log, 2026-12-22: MCP proven from the coordinator session in ~/spaces/anfs (the person approved both servers): glitchtip `get_issue 1` (ANFS-UI-1, Anfs::TelemetryTestError, app.rb test_error!) and grafana `get_tempo_trace 53242492b4dc4f8bdcfc5020dcac63d6` (POST /admin/telemetry/test-error, 500, the exception event with its stack trace, app.rb:558): an agent gets from an alert to the file and line.

**Decided:** (the person, 2026-12-22) which agent acts on `error.created` and `telemetry.alert` is
configuration, per organisation: it depends on how many agents an organisation runs.
Open, explained to the person: which MCP servers a dispatched run gets (today none, so a run sent
to fix an error has only the event's fields, not the GlitchTip issue or the Tempo trace). Claude's
lean: the dispatch rule names the servers it needs, else the space's declared list.
