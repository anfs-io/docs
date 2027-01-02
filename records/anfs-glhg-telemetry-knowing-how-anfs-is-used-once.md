---
type: item
id: anfs-glhg
title: "Telemetry: knowing how anfs is used once it's released, with an opt-out"
kind: idea
state: draft
unit_id: or86xqjq7t
tags: [opening-night]
name: whirlwind
created_at: "2026-12-16T02:49:56+08:00"
generated: {by: claude-code, at: "2026-12-16T02:49:56+08:00"}
---

# Telemetry: knowing how anfs is used once it's released, with an opt-out

## Spec

**The person's idea, 2026-12-16.** Not designed.

Once anfs is public, learn what is used and what fails: which tools and commands run, which
packages and stacks are installed, platforms and versions, error rates per command, how far
onboarding gets, so priorities follow real use.

To design with:
- **Consent and opt-out:** asked once in onboarding (a `confirm` step, default to be decided: many
  tools default on with a notice; an opt-in is cleaner for a toolkit people trust with their
  machines), `ANFS_TELEMETRY=off` in anfs.env, `DO_NOT_TRACK=1` honoured, `anfs telemetry status
  | show-next` printing exactly what would be sent. Never in CI unless asked.
- **What, never what not:** counts and enums only (tool, command, exit code class, duration
  bucket, package names from public sources, OS/arch, versions, a random install id rotated
  periodically); never paths, arguments, hostnames, user names, repo names, secrets, private
  sources' package names, or report text.
- **Where from:** the event log already records every tool run (`anfs events`); telemetry is a
  daily batch aggregated from it (not a call per command), so it costs nothing at run time and
  works offline (sent when there's a network).
- **The host:** an endpoint that receives batches (a small service on RWS or a hosted collector;
  OTLP fits stack's existing telemetry container, which is local tracing today: an OTel collector,
  Tempo, Grafana). Public aggregate stats could go on anfs.io (anfs-z8v5).
- **Prior art to read:** Homebrew's analytics (opt-out, InfluxDB, public stats), Next.js/Astro
  telemetry (notice + `telemetry disable`), and swamp-club's (anfs-8qa9).

**Decided:** (the person, 2026-12-22) telemetry lives in the core, not the ui: the core gathers and sends it (from the event log, as above), with the opt-out; the ui may only show its status and what would be sent.
