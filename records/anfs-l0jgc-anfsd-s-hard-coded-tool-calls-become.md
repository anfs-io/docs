---
type: item
id: anfs-l0jgc
title: "anfsd's hard-coded tool calls become declared callbacks: lander, sink, post-merge, webhook sources"
kind: plan
state: ready
unit_id: 4oxn1ouk65
name: ledger
created_at: "2026-12-24T11:41:46+08:00"
generated: {by: claude-code, at: "2026-12-24T11:41:46+08:00"}
---

# anfsd's hard-coded tool calls become declared callbacks: lander, sink, post-merge, webhook sources

**Decided:** (the person, 2026-12-25) under the principle that a service knows no tool (the item filed with this one: services depend on infrastructure only), every place anfsd calls a named tool or names a service becomes a declaration it runs as work.

The hard-coded places found today (runtime go/internal):
- **land** (the lander): `ppm git diff --json` and `pcm git diff --json` after a merge (runtime 80414f7).
- **sink**: report events handed to `anfs bug __sink --commit` (`anfs bug` is being retired into `agm message`, anfs-iwpr3 and anfs-tu6kr).
- **postmerge**: the full suite a space's post_merge names after source.updated.
- **hooks** (the webhook receiver): its sources are in code, glitchtip and grafana, each with its own parser and event type (io.anfs.error.created, io.anfs.telemetry.alert).
- **dispatch**: `agm status --json` at start (moved to the bus by the other item).

The shape: a package declares callbacks (`anfs callback list` already lists them: event types, the command); a step after a merge is a callback on source.updated; a webhook source is declared by the package that runs the service (its path, how its payload maps to an event's fields: a jq program, say), so anfsd's receiver is generic. anfsd learns the declarations the way it learns agents (published on the bus at install).

Asked (answered below):

1. A webhook source's payload mapping as a jq program in the service's package (anfsd runs jq on the body), rather than Go parsers per source: yes?
2. The report sink becomes `agm message`'s callback once it lands, not a callback of `anfs bug` now: yes?
3. Callbacks' declarations reach anfsd on the bus (ppm publishes them at install and remove), not by anfsd calling `anfs callback list`: yes?

**Decided:** (the person, 2026-12-25) Q1–Q3 yes: a webhook source's payload mapping is a jq program in the service's package, anfsd runs jq on the body; the report sink question dropped (anfs bug and its sink deleted; a bug report is a kind of message); handlers' declarations (this item's callbacks are handlers, anfs-wro23 Q32) reach anfsd on the bus, ppm publishing them into the KV bucket (anfs-1e99h Q2) at install and remove. No telemetry command: the telemetry package provisions through its space.yml block (apply and remove, anfs-un9dt), no CLI of its own.

**Decided:** (the person, 2026-12-25) Q4 (added): the telemetry block's apply stamps every alert it creates with its space (`anfs_space`), and the mapping takes the event's space from it; an alert without it is refused, never guessed. All answered.

## Log

### 2026-12-24

- state: draft → ready (claude-code)
