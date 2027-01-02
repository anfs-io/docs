---
type: item
id: anfs-3cvx
title: "Survey: off-the-shelf agent message-bus frameworks; adopt, or lift best practices"
kind: plan
state: done
unit_id: 4oxn1ouk65
created_at: "2026-12-16T23:04:19+08:00"
closed_at: "2026-12-16T23:23:12+08:00"
generated: {by: claude-code, at: "2026-12-16T23:04:18+08:00"}
---

# Survey: off-the-shelf agent message-bus frameworks; adopt, or lift best practices

## Spec

The person, 2026-12-16: before the next phases (always-on agents anfs-xfuc, operations records/ov6mkzcl1q-operations.md, owners on the bus anfs-ceeb, messages anfs-basy), survey projects that provide a message-bus framework for agents. Off the shelf? Prefer to use it, and/or lift best practices. Including the options for apps, telemetry and the daemon.

## Plan

Research, with sources, a comparison table and what is unsure:
[the research](anfs-3cvx-survey-off-the-shelf-agent-message-bus.research.md).

**Verdict: no off-the-shelf bus to adopt.** anfs already has the transport, the envelope, the
durability and the record (NATS + JetStream, CloudEvents, the spool and recorder); every agent mesh
surveyed either needs Kubernetes, a cloud service or a second broker (Solace Agent Mesh, Dapr
Agents, AGNTCY SLIM), is an in-process SDK (Microsoft Agent Framework, ADK, LangGraph), or is a
protocol whose data model anfs already follows (A2A). The closest match, Synadia's NATS-native Agent
Protocol (v0.3), lacks exactly what anfs built (durability, record, attested actors). The useful
moves are small: align names, keep a subject prefix free for interop, adopt OpenTelemetry for
telemetry, and lift a handful of proven practices into the items already planned.

### Per layer

| Layer | Verdict | Why |
| --- | --- | --- |
| Transport, routing, durability | **keep ours** (NATS + JetStream, the star) | nothing lighter or more local; SLIM and Solace would be a second broker |
| Envelope | **keep ours** (CloudEvents 1.0.2 profile, anfs-orrt) | CloudEvents has no 1.1 in progress; add OTel's `cloudevents.*` span attributes when tracing lands |
| Agent messages (anfs-basy) | **keep ours, interoperate with Synadia's Agent Protocol** | keep `agents.>` free (anfs-ceeb's draft collides); an adapter later lets stock Claude Code / OpenCode plugins join |
| Task model | **lift A2A 1.0.1** (state and object names exactly; `input-required` for a run that asks) | already the reference (anfs-6gjf); an A2A §12 "over NATS" binding only when an outside agent needs one |
| Tools | **adopt MCP as the tool layer only**: GlitchTip's built-in MCP, mcp-grafana `--disable-write` | a rule's level decides which MCP servers a run gets |
| Durable execution | **keep anfsd** on hosts; for cnfs production **Temporal (MIT, Ruby SDK GA) or Hatchet (MIT)**, not Restate (BSL) or Inngest (SSPL) | engines run agent loops as SDK code; anfs runs CLI processes |
| Supervision | **keep anfsd + launchd/systemd; lift `systemd-run` transient units** on Linux | cgroup kill, idempotent names, adoption by unit; Nomad (BSL) duplicates anfsd |
| Identity/auth | **keep ours** (NATS accounts per owner, anfs-ceeb; attested `actor`) | watch Synadia's sender identity (§13), A2A signed cards, AGNTCY badges |
| Discovery | **lift NATS micro (`$SRV`)** registration and heartbeat for always-on host agents | free in nats.go; no registry product needed |
| Observability | **adopt OpenTelemetry**: one slim Collector per host, GenAI semconv names, Victoria{Metrics,Logs,Traces} + Grafana in the lab, GlitchTip for errors, Alertmanager for alert routing | light on a Pi; SigNoz, Langfuse, Sentry self-hosted need 4-16 GB |
| Operations triage | **lift** from HolmesGPT, Keep, Alertmanager, StackStorm, Rundeck; adopt none | all k8s-centric or heavy; their safety models are the value |

### Practices to lift, and where each lands

1. **Webhook as doorbell, API as truth** (GlitchTip's webhook has no issue id, event id or
   fingerprint): the receiver emits a thin event with the issue's link and key; the agent reads
   counts, first seen and release through GlitchTip's MCP. Lands in anfs-ytez step 2-3.
2. **A dedup key declared per source, plus group/repeat timers** (Keep's fingerprint fields;
   Alertmanager's `fingerprint`, `groupKey`, `group_wait`, `repeat_interval`, inhibition): the
   event's `subject` is the key (`glitchtip:<project>/issue/<id>`), status changes update one
   item. Lands in records/ov6mkzcl1q-operations.md (signals in) and anfs-orrt's `io.anfs.ops.*` catalog; the
   Alertmanager v4 payload is the model for `ops.alert.*` data.
3. **The action level is the set of tools a run is given, never the prompt** (HolmesGPT toolsets,
   Sentry MCP `--skills`, mcp-grafana `--disable-write`, k8sgpt's "rules detect, the model
   explains"): level 0-1 runs get read-only MCP plus item writes. Lands in records/ov6mkzcl1q-operations.md
   (action levels) and dispatch's `access:`/harness settings (anfs-6gjf).
4. **Level 3 is a closed catalogue of typed actions with parameter schemas**, authorized by a file
   keyed by action and target (StackStorm packs, Rundeck `aclpolicy`), executed by the host's
   anfsd; the agent can only request one. Lands in records/ov6mkzcl1q-operations.md open question 3 and
   anfs-xfuc.
5. **Approvals as schema-validated messages with a TTL and a timeout branch** that falls back to a
   safer level, never to acting (StackStorm Inquiries; durable awaits in Hatchet/Inngest): the run
   ends "awaiting", holds no process, and resumes with `--resume <session id>`. Lands in anfsd's
   landing/approvals (anfs-6gjf 04) and anfs-xfuc's approvals policy.
6. **Layered budgets and a kill switch**: per-run `--max-budget-usd` set below the real cap (it
   overshoots by a response and subagents) and `--max-turns`; spend summed per event across
   retries and resumes (resumed totals are not counted by Claude Code); a rolling daily ceiling
   per host; a pause flag checked before each dispatch; a breaker after N failures or a spend
   spike. Lands in anfs-xfuc (budgets and kill switches) and anfs-6gjf.
7. **One transient systemd unit per run on Linux** (`anfs-run-<run id>`, `RuntimeMaxSec`,
   `MemoryMax`, `CPUQuota`, `TasksMax`, `KillMode=control-group`; `--session-id` chosen by anfsd):
   macOS keeps today's process group. Lands in anfs-xfuc (the `anfs-agent` system service) and
   anfs-6gjf's supervision.
8. **One trace from event to run**: anfsd passes the triggering event's `traceparent` as
   `TRACEPARENT` (`claude -p` reads it); runs export OTel with `CLAUDE_CODE_ENABLE_TELEMETRY=1` to
   the host's Collector; run events keep `model`/`*_tokens` mapped to `gen_ai.*`, `cost_usd` ours.
   Lands in anfs-orrt 2.10 and a new telemetry item under records/ov6mkzcl1q-operations.md.
9. **Content off by default**: counts and ids always, prompt and tool text only by opt-in per run
   (Claude Code's `OTEL_LOG_*`, GenAI's opt-in messages, k8sgpt's anonymize); a message is a
   pointer, never a paste. Lands in anfs-basy (the 512-byte cap, M9 of anfs-m2a6's critique) and
   the telemetry item.
10. **Liveness by heartbeat, receipts by a first ack** (Synadia: heartbeat every 30 s, three misses
    is offline; the reply starts with `ack`): an always-on host agent registers as a NATS micro
    service; `message.delivered` is that ack. Lands in anfs-xfuc and anfs-basy's receipts.

### Risks

- **Immature neighbours**: Synadia's protocol is v0.3 with ~15 stars on its spec; GenAI semconv is
  still Development and moved repos; VictoriaTraces is young. Align names, do not depend.
- **Licences**: Restate (BSL), Inngest (SSPL), Nomad (BSL), Sentry self-hosted (FSL), Phoenix
  (ELv2), Keep's `ee/`, OpenObserve's AI parts (Enterprise). AGPL (Grafana, Loki, Tempo,
  OpenObserve) is fine self-hosted, not for redistribution.
- **Lifting into over-building** (anfs-m2a6's lesson): each practice above lands only in an item
  that carries real traffic first (anfs-ytez, anfs-basy); none is a new subsystem.
- **Privacy**: OTel exporters and MCP servers are new places for prompts, stack traces and tokens
  to leak; the defaults must be off, and the Collector stays on the host or tailnet.
- **Budget estimates drift**: client-side caps overshoot; only a proxy (LiteLLM) caps server-side,
  at the cost of another process.
- **Unverified**: Pi memory figures for the Collector and the Victoria stack, systemd sandboxing
  under `--user`, whether GlitchTip's MCP tools cover what triage needs: each is checked when its
  item starts.

**Decided:** (the person, 2026-12-16: yes to all eight recommendations)
1. **Interop with Synadia's Agent Protocol**: a) keep `agents.>` and the `agents` service name free
   now (anfs-ceeb's cross-owner subjects take another prefix, e.g. `xo.from.<o>.<to|all>.…`), an
   adapter later if wanted; b) ignore it. **Rec: a**: one word changed in a draft, the option kept.
2. **A2A**: a) align run and message vocabulary with A2A 1.0.1 exactly (add `input-required` for a
   run that asks the person), no binding until an outside agent needs one; b) build an A2A-over-NATS
   binding now. **Rec: a.**
3. **Production orchestration for cnfs** (AGENT-NATIVE names Temporal, Restate or Inngest):
   a) amend to Temporal or Hatchet (MIT, Ruby SDKs), Solid Queue when no durable wait is needed;
   b) keep the three. **Rec: a**: Restate and Inngest are BSL and SSPL.
4. **Runs on Linux as transient systemd units** under anfs-xfuc's system service (cgroup kill,
   memory and CPU caps, adoption by unit name); macOS keeps process groups. a) yes; b) process
   groups everywhere. **Rec: a.**
5. **The lab telemetry stack** (records/ov6mkzcl1q-operations.md open question 1): a) OTel Collector per host +
   VictoriaMetrics/Logs/Traces + Grafana + Alertmanager, GlitchTip for errors, as pcm containers;
   b) `grafana/otel-lgtm` in one container; c) hosted free tiers. **Rec: a**, with b for a first
   afternoon.
6. **Agent telemetry on dispatched runs**: a) OTel on (`CLAUDE_CODE_ENABLE_TELEMETRY=1`, the
   event's `traceparent` passed, content capture off) once a Collector runs on the host; b) run
   events only. **Rec: a.**
7. **Budgets and kill switch**: a) per-event cumulative spend, a per-host daily ceiling and a pause
   flag in anfsd (anfs-xfuc), no proxy; b) also LiteLLM for a server-side cap. **Rec: a**; b when
   more than one person's keys run on a host.
8. **Follow-up items**: a) create them now (telemetry stack, action catalogue and approvals TTL
   under operations; transient units, budgets and pause under anfs-xfuc; the prefix change in
   anfs-ceeb); b) fold the practices into those items' specs when each starts. **Rec: b**: no
   new items before the traffic (anfs-ytez) exists.

## Log

### 2026-12-16

- state: draft → done (claude-code)
- Surveyed agent protocols and meshes, durable execution engines, operations agents, telemetry
  and specs, and supervision patterns (primary sources, 2026-12-16); wrote the research
  attachment and the recommendation above. Read first: core AGENTS.md (Events, Leases, The bus,
  Dispatch), anfs-xfuc, anfs-ytez, records/ov6mkzcl1q-operations.md, anfs-ceeb, anfs-basy, anfs-m2a6 and its
  critique, anfs-6gjf, anfs-orrt.
- 2026-12-16, **Decided:** (the person) yes to all eight: keep `agents.>` free and rename
  anfs-ceeb's cross-owner prefix; align with A2A's task and state names, no binding yet;
  AGENT-NATIVE.md's production engines are Temporal or Hatchet (Solid Queue when no durable wait);
  runs on Linux as transient systemd units; the lab telemetry stack (Collector + Victoria* +
  Grafana + Alertmanager + GlitchTip; `grafana/otel-lgtm` for a first try); OTel on for dispatched
  runs once a host runs a Collector, content off; budgets in anfsd only (LiteLLM only when more
  than one person's keys run on a host); the practices fold into their items as each starts.
