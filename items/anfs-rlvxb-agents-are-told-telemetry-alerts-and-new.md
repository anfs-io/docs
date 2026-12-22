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
