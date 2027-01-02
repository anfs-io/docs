---
type: item
id: anfs-wh85
title: "Runs file reports by event"
kind: idea
state: draft
unit_id: 4oxn1ouk65
tags: [toolkit]
name: barley
created_at: "2026-10-24T14:00:00+08:00"
---

# Runs file reports by event

**Runs file reports by event** (from agents/02d's "Out of scope", 2026-10-24): inside a
dispatched run, `anfs report new` cannot write its record in STATE (outside the sandbox). The
run emits `report.filed` into its own spool instead; anfsd ingests and stamps it, and a consumer
records it (the review's projection, `../AGENT-NATIVE-REVIEW.md` 4.2), replacing `anfs report
new`'s STATE write when it runs inside a run. A plan in `../units/agents` after 02d.
