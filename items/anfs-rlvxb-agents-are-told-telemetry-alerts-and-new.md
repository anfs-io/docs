---
type: item
id: anfs-rlvxb
title: "Agents are told: telemetry alerts and new GlitchTip issues become events an agent acts on"
kind: plan
state: draft
unit: operations
after: [anfs-mszto]
created: 2026-12-22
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
