---
type: item
id: anfs-mszto
title: "Observing the ui: traces on, errors to GlitchTip, alerts to an agent that fixes (the loop)"
kind: plan
state: draft
unit: operations
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T19:21:42+08:00"}
---

# Observing the ui: traces on, errors to GlitchTip, alerts to an agent that fixes (the loop)

The person, 2026-12-22, after a ui page timed out (`wsm show failed (exit 124)`, the cnfs/partitia
space page; `wsm show` takes 8 s, the page 30 s): instrument the ui, send it to our Grafana, add
Sentry to GlitchTip, all local, and have agents told of performance problems and bugs, then fix
and deploy. The motivating case for the loop.

## What exists

- Traces from the ui: built (anfs-37q5x, ui 0.14.0: opentelemetry-sdk, rack instrumentation,
  exceptions recorded), off by default (`ANFS_UI_OTLP_ENDPOINT` empty).
- The stack: proven on rws-lab (anfs-9rxb's design; anfs-k1ur's log, 2026-12-18): Grafana,
  VictoriaMetrics, VictoriaLogs, the collector; the cluster's hosts send to it. On this Mac the
  `telemetry` and `glitchtip` containers are installed, not running.
- Spanmetrics (rate, errors, latency from traces): anfs-u7vhm, draft.
- Alerts to the bus for the operations agent: anfs-soew, draft (was deferred).

## The plan, in order

1. Traces on: the ui sends to the lab's collector (proposed: the stack that already runs; a local
   stack only offline). Request logs (anfs-37q5x's 3) to VictoriaLogs with trace ids.
2. Sentry's Ruby SDK in the ui, to GlitchTip (where it runs: with the stack); grouped errors with
   their stack traces, releases tagged with the ui's version.
3. Spanmetrics (anfs-u7vhm): a slow route or a 5xx rate becomes a metric.
4. Alerts (anfs-soew): vmalert rules (a route's p95 over a threshold, any 5xx, a new GlitchTip
   issue) as events on the bus.
5. The loop: an alert or a new issue starts the operations agent with the trace or the error in
   hand; it investigates, fixes on a branch, tests, and asks the person to approve; then deploys
   (the ui restart). Unattended only when the policy (anfs-m1y4f) allows it.

## Open

1. Where the ui sends: the lab's stack, or a local one on each machine?
2. GlitchTip with the lab's stack, or beside the ui?
3. Thresholds for "slow" per route.

**Decided:** (the person, 2026-12-22) open question 1: the ui sends to a telemetry stack on this machine (pcm's `telemetry` and `glitchtip` containers, local), not the lab's.

**Decided:** (the person, 2026-12-22) no hurry on the bug: it stays unfixed on purpose, the end-to-end
test's case. Three stages, each its own item:
1. This item: the ui sends traces (and request logs) and errors (Sentry's Ruby SDK to GlitchTip);
   pcm's `telemetry` and `glitchtip` containers on, on this machine; proven by a trace and a
   triggered error arriving (a deliberate test error, not the slow page).
2. An agent is told: alerts and new issues become events, and an agent is notified (spanmetrics,
   anfs-u7vhm; alerts, anfs-soew).
3. The end-to-end test: an agent finds the slow space page from telemetry alone and fixes it,
   unprompted, the person approving the change.
Nothing about the slow page's cause is written down before stage 3: the agent must find it.
