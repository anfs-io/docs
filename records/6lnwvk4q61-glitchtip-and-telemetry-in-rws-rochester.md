---
type: item
id: 6lnwvk4q61
title: "GlitchTip and telemetry in RWS Rochester; the new user's Mac reports to them"
kind: plan
state: draft
unit_id: ov6mkzcl1q
name: brisket
created_at: "2027-01-02T14:11:20+08:00"
needs: person
tags: [demo]
generated: {by: claude, at: "2027-01-02T14:11:21+08:00"}
---

# GlitchTip and telemetry in RWS Rochester; the new user's Mac reports to them

## What

The person, 2027-01-02, for the demo: run GlitchTip and a telemetry collector where the fleet can reach them, in RWS Rochester (node3) and "Roberto" (as the person said it; which host is to be settled), and configure the new user (the first onboarding, Melissa's Mac) to send telemetry and bug reports there, so we see what happens on her machine.

## To discuss with the person

1. Where they run: RWS Rochester (rws/technical's infrastructure: a request to its coordinator) and the host "Roberto" names.
2. GlitchTip is an open-source, self-hosted server that speaks Sentry's API (the Sentry SDKs send to it; nothing goes to sentry.io). Do we send a Sentry-style event on every anfs tool failure, or only what `anfs report` files?
3. Self-healing agents (the person's lean): a coordinator that meets a bug, or hears of one (a GlitchTip issue, a telemetry alert), files the report itself; anfs-rlvxb (stagecoach) already has alerts and new GlitchTip issues as events an agent acts on.
4. What the new user's machine sends, and her consent: telemetry (metrics, logs), errors, bug reports; what stays local.

## Related

- The operations unit (ov6mkzcl1q): hosted or self-hosted errors and telemetry, GlitchTip and Grafana as pcm containers.
- anfs-rlvxb (stagecoach): alerts and GlitchTip issues become events an agent acts on.
- The first onboarding (Melissa, marketing) and the demo (confetti).
