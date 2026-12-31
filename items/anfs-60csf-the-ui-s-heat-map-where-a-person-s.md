---
type: item
id: anfs-60csf
title: "The ui's heat map: where a person's attention goes in a demo, kept local, with consent"
kind: idea
state: draft
unit_id: ui
name: stencil
created_at: "2026-12-31T07:48:21+08:00"
generated: {by: claude, at: "2026-12-31T07:48:22+08:00"}
---

# The ui's heat map: where a person's attention goes in a demo, kept local, with consent

## Why

The person (2026-12-31): in our first demos (confetti anfs-11wbv, the first internal person, Friday 2027-01-01, then others) we want feedback on where a person's attention goes in the ui: a heat map of the mouse (moves, clicks, scrolls), and where they hesitate.

## What

- **Record** a ui session in the browser: pointer moves, clicks, scrolls, the page and the viewport, with timestamps. rrweb (MIT, the recorder behind most session-replay tools) records the DOM's changes and events as JSON; a small part of our own would record only pointer events.
- **Keep it on the machine**: written by the ui to a local file per session (never sent out), the person's consent asked first (a banner, off by default, on for a demo), masked text inputs and anything sensitive, deleted on request.
- **Show it** in the ui: a heat map over each page (clicks and dwell, by viewport), and a replay of a session.
- Options weighed: rrweb with our own viewer (light, local); OpenReplay or PostHog self-hosted (heat maps and replay built in, but heavy containers); Grafana Faro into our telemetry (front-end traces, no heat maps). Rec: rrweb, local.

## Questions

1. For Friday, or after? Rec: after (the freeze is Friday 17:30; for Friday, a screen recording made with her consent gives the same feedback).
2. rrweb with our own viewer, or a self-hosted product (OpenReplay, PostHog)? Rec: rrweb.

## Log

### 2026-12-31

- The person (2026-12-31, later): for Friday, before the 17:30 freeze: part of the demo. Reverses the earlier reading of "go ahead" as after. Built now: rrweb, local, consent, off by default.
- Q1 (for Friday or after): after, the Rec, given by the person (2026-12-31: "go ahead"); for Friday a screen recording with her consent.
