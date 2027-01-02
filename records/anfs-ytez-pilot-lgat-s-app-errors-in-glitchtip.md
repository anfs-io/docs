---
type: item
id: anfs-ytez
title: "Pilot: LGAT's app errors in GlitchTip become bus events and items in its backlog"
kind: plan
state: draft
unit_id: ov6mkzcl1q
name: comb
created_at: "2026-12-16T22:13:03+08:00"
generated: {by: claude-code, at: "2026-12-16T22:13:03+08:00"}
---

# Pilot: LGAT's app errors in GlitchTip become bus events and items in its backlog

## Spec

The first operations pilot (records/ov6mkzcl1q-operations.md), levels 0 and 1 only, proving the pipe end to
end before any agent touches code or production:
1. LGAT's Rails app reports errors to GlitchTip (Sentry-compatible SDK; GlitchTip already a pcm
   container, its data volume on mbp2), on a host LGAT's app can reach.
2. A GlitchTip webhook (issue created, regression) reaches a webhook receiver (a pcm container)
   that publishes `io.anfs.ops.error.*` events on the bus (the event spec's catalog, anfs-orrt).
3. A dispatch rule wakes a headless agent in LGAT's space; it reads the issue through GlitchTip's
   API, deduplicates, and files or updates an item in LGAT's backlog; and notifies.
4. Resolved in GlitchTip closes the item; a regression reopens it.
Pass: a deliberate error in a staging build becomes one item in LGAT's backlog within a minute,
a second occurrence updates it, resolving closes it. Needs: dispatch working (anfs-6gjf), the app
running somewhere (anfs-j9p7's lgat-rails VM), LGAT's consent to items in its backlog.
