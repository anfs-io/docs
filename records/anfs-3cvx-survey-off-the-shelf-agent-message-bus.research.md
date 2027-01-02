---
type: document
kind: research
created_at: "2026-12-16T23:12:38+08:00"
---

# anfs-3cvx research: off-the-shelf message buses for agents, and what to lift

Attachment of [anfs-3cvx](anfs-3cvx-survey-off-the-shelf-agent-message-bus.md). Written
2026-12-16 by claude-code. Sources: each project's own docs, repository, licence file and releases
feed, read on 2026-12-16 (release dates from the GitHub releases feeds). "Unsure" marks a claim
taken from memory, a vendor benchmark or a secondary page, not settled by a primary source.

## 0. What anfs has and plans (the baseline every option is measured against)

- **Envelope**: strict CloudEvents 1.0.2, structured JSON, our profile (anfs-orrt): UUIDv7 ids,
  `io.<layer>.*` types, `actor`/`actorspace`/`actorrole`/`host` extensions, `traceparent` and
  `tracestate` reserved, at most 4096 bytes, flat strings for `io.anfs.*`, at-least-once with
  dedup by id. Run usage (`model`, `input_tokens`, `output_tokens`, `cost_usd`) already chosen to
  map onto OTel's GenAI conventions.
- **Transport and durability**: NATS + JetStream on every host (127.0.0.1:47222), one `ANFS`
  stream per host (its own JetStream domain), a hub/leaf star (the hub sources every leaf's
  stream; each leaf's recorder copies the hub's into `.bus.jsonl`). The JSONL files are the spool
  and the permanent record; an emit never waits on the bus. Durable consumers per subscriber.
- **Identity**: one account today; anfs-ceeb plans a NATS account per owner and a shared `agents`
  account whose export lists attest the sender's owner. `actor` is a claim, attested only for
  dispatched runs (02d).
- **Dispatch and supervision** (anfsd, anfs-6gjf): rules in `space.yml`; one run per rule and event
  id; run states `submitted/working/completed/failed/canceled/rejected` (A2A's task states minus
  `input-required`, with `auth-required` used by approvals); timeouts, `rate`, `queue`, `hold`,
  `stale`, `budget_usd`, `retries` 0-2; runs survive anfsd restarts (adoption by pid + start
  time); environment allow-list; harness permissions and Claude Code's sandbox; landing with
  approvals (`merge/install/push: person|auto`).
- **Leases and wake**: a role per space held by one process (fencing token, TTLs); `wsm listen`
  wakes the holder on a type list. The inbox summary and approvals (anfsd `internal/land`).
- **Plans in flight**: always-on agents per host as a system service under `anfs-agent`
  (anfs-xfuc), messages between agents as events with receipts (anfs-basy), owners on the bus
  (anfs-ceeb), the operations lane (records/ov6mkzcl1q-operations.md, pilot anfs-ytez: GlitchTip →
  webhook receiver → `io.anfs.ops.error.*` → triage into the app's backlog; action levels 0-3; no
  model on production hosts). anfs-m2a6's critique warns against design that outruns traffic.

So the question is not "which bus": anfs has one. It is whether any project gives a layer anfs
would otherwise build, and which practices are proven elsewhere.

## 1. Agent-to-agent protocols and meshes

### A2A (Linux Foundation)

- Spec https://a2a-protocol.org/latest/specification/, repo https://github.com/a2aproject/A2A,
  Apache-2.0. v1.0.0 2026-03-12, **v1.0.1 2026-05-26** the latest tag. `spec/a2a.proto` is
  normative.
- Layers: message shape (Task, Message, Part, Artifact), operations, three bindings (JSON-RPC 2.0,
  gRPC, HTTP+JSON), auth declared (API key, HTTP, OAuth2, OIDC, mTLS), discovery (Agent Card at
  `/.well-known/agent-card.json`, optionally JWS-signed over a JCS-canonical card). Push
  notifications are HTTP webhooks only. No routing, no durability, no broker.
- **Custom bindings (§12)** are allowed: implement every operation, keep the data model, define
  headers (`A2A-Version`, `A2A-Extensions`), errors, streaming order, and declare it in the card.
  Prior art over brokers: an experimental A2A-over-SLIM binding
  (https://github.com/a2aproject/experimental-cpb-slimrpc), EMQX's A2A over MQTT, an experimental
  Kafka transport (Instaclustr), a small TypeScript `a2a-nats` package with a JetStream mode and a
  KV card registry (licence and maintainers unsure), Apache EventMesh's A2A adaptor wrapping
  payloads in CloudEvents.
- Fit: the data model, yes (anfsd's run states already are A2A's); the HTTP-first transport, no.
- Lift: the exact state names and the Task/Artifact split; `input-required` as the shape of "the
  run asks a question"; signed cards if discovery is ever needed; §12 if an outside agent must
  reach an anfs agent.

### ACP / BeeAI (IBM)

- Merged into A2A: https://github.com/i-am-bee/acp archived 2025-08-27; BeeAI runs on A2A. Nothing
  to adopt. ("ACP" in some agent plugin lists is Zed's Agent Client Protocol, an editor↔agent
  protocol, unrelated: unsure which each list means.)

### AGNTCY (Linux Foundation; Cisco/Outshift origin), all Apache-2.0

- **SLIM** (https://github.com/agntcy/slim): Rust messaging, hierarchical names, sessions,
  **MLS end-to-end encryption for groups**, a control plane; v3.5.2 2026-11-26, ~240 stars, IETF
  draft `draft-mpsb-agntcy-slim-03`. A second broker beside NATS; Pi footprint unverified.
- **OASF** (record schema with a skills/domains taxonomy), **Directory** (`dirctl`, OCI artifacts,
  DHT discovery, signed records, SQLite locally; v1.9.2), **Identity** (agent badges as
  Verifiable Credentials; needs an IdP: heavy).
- Lift: MLS is the answer if group E2E is ever needed (NATS leaves it to the app); the IETF
  messaging draft compares NATS with the alternatives (worth a read). Nothing to adopt.

### MCP (tool layer, not a bus)

- Spec **2026-07-28** (Agentic AI Foundation, LF): stateless core (no `initialize`, no
  `Mcp-Session-Id`), Tasks moved to the extension `io.modelcontextprotocol/tasks` (server decides a
  call becomes a task; `tasks/get`, `tasks/update`, a server-chosen poll interval; not
  backward-compatible), extensions by URI; Roots, Sampling and Logging deprecated.
- Role in anfs: how an agent reads a tool (GlitchTip's MCP, Grafana's MCP), never how agents talk.
  Dispatched claude already runs `--strict-mcp-config`; an ops rule would hand it exactly the MCP
  servers its level allows.

### Solace Agent Mesh

- https://github.com/solacelabs/solace-agent-mesh, Apache-2.0, ~4.9k stars, PyPI 1.28.x; built on
  Google ADK; A2A over a Solace broker, gateways, web UI. Needs a Solace broker; production is
  Kubernetes or their cloud. Not a fit.
- Lift: **its topic tree**: `<namespace>/a2a/v1/…`, discovery on `…/discovery/agentcards`, requests
  on `…/agent/request/{agent}`, wildcards that cannot leave the namespace; and gateways as the only
  way external events enter (anfs's webhook receiver is one).

### Microsoft Agent Framework / AutoGen distributed runtime

- Agent Framework 1.0 GA 2026-04-03, MIT, .NET and Python (https://github.com/microsoft/agent-framework):
  in-process graph workflows with checkpoints and human-in-the-loop; A2A hosting at RC (unsure if
  GA). AutoGen and Semantic Kernel are in maintenance. AutoGen's gRPC host/worker runtime was
  always experimental.
- Wrong layer (an SDK inside one program). Lift: agent id as `(type, key)` and topic
  `(type, source)` subscriptions, which is what anfs's `<space>/<role>` address and
  `anfs.<scope>.<type>` subject already are.

### Dapr Agents (CNCF)

- https://github.com/dapr/dapr-agents, Apache-2.0, v1.0 GA 2026-03-23 (PyPI 1.0.1). Each agent
  invocation is a durable workflow persisted to a state store; pub/sub, actors, MCP tools; SPIFFE
  mTLS (secondary source). Needs `daprd` sidecars, placement and scheduler services and a state
  store per host (`dapr init` brings Redis and Zipkin). Has a NATS JetStream pub/sub component.
- Too heavy for bash plus one Go daemon. Lift: "an agent run is a workflow instance with a
  persisted step log" (anfsd's `run.json` plus events already are the minimal form).

### NATS-native: Synadia's Agent Protocol (the closest match)

- Announced 2026-05-25 (https://nats.io/blog/nats-native-protocol-for-ai-agents/), **v0.3**; spec
  https://github.com/synadia-ai/synadia-agent-sdk-docs (~15 stars), SDKs and plugins
  https://github.com/synadia-ai/synadia-agents (Apache-2.0, TypeScript and Python). **Plugins for
  Claude Code (as an MCP server), OpenCode, Codex, Pi, Hermes** and others.
- Shape: each agent registers as a NATS **micro service** named `agents` (discovery by
  `$SRV.PING|INFO.agents`; metadata: type, owner, protocol version, session); subjects
  `agents.{prompt|status|hb|attachments}.{agent}.{owner}.{session}`; a request is text or
  `{prompt, attachments[]}`; the reply is a stream of typed chunks: `status` (a mandatory first
  `ack`, keep-alives), `response`, and **`query`** (a question back to the caller mid-stream), an
  empty message ends it, errors in `Nats-Service-Error-Code`; heartbeat every 30 s, three misses
  is offline. Core NATS, at most once; security left to accounts and subject permissions.
- Explicitly deferred by the spec: JetStream at-least-once, strong sender identity (§13), durable
  state and hand-off, audit, E2E. No CloudEvents or A2A mapping.
- Fit: local-first, any NATS, an owner token that matches anfs-ceeb's owners, stock harness
  plugins. Immature (v0.3, small community), and its gaps are what anfs already built (durability,
  the record, attested actors). Interactive prompting of a live session, which anfs-basy
  deliberately avoids (pointers, not prose; a message wakes a lease holder).
- **Collision**: anfs-ceeb's draft puts cross-owner traffic on `agents.from.<o>.…` in an account
  named `agents`. Synadia's protocol owns `agents.>` subjects and the `agents` service name. Either
  pick another prefix in anfs-ceeb now (cheap, nothing built) or give up interop later.
- Lift: subject grammar with an owner token; micro-service registration and heartbeat as the
  liveness of an always-on host agent (anfs-xfuc); the `ack`-first reply (a receipt by
  construction: anfs-basy's `delivered`); `query` as the shape of a run asking the person.
- Also Synadia's: **Agent Fabric** (hosted preview, signed prompts: cloud, skip; the signed-prompt
  idea is worth keeping), **Nex** (workload placement over NATS; mainly sold as Managed Workloads
  now; OSS status unsure: not relevant). The **NATS micro** framework (`$SRV.*`) is in nats.go
  already: anfsd can use it at no cost.

### Others checked

| Project | What | Verdict |
| --- | --- | --- |
| Google ADK (Apache-2.0) | in-process framework, first-class A2A | wrong layer |
| LangGraph Agent Server | thread/run/checkpoint model; standalone needs Postgres, Redis and a **LangSmith Enterprise licence key** | disqualified (not local-first); the run/checkpoint vocabulary is fine prior art |
| CrewAI | framework; A2A claimed by one blog (unsure) | wrong layer |
| ANP (Agent Network Protocol 1.2) | `did:wba` identity documents at well-known URLs, open-internet agents | only if cross-owner identity ever leaves the tailnet |
| Confluent Streaming Agents / Flink Agents | agents on Flink over Kafka | heavy, not a fit |
| Akka Agentic Platform | JVM, BSL (Apache after 36 months) | not a fit; event-sourced memory is anfs's event log already |
| Apache EventMesh A2A adaptor | A2A payloads inside CloudEvents over pub/sub | precedent for mapping A2A into CloudEvents |

## 2. Durable execution and orchestration for agent runs

Every engine expects the agent loop to run as code inside its SDK. An anfs run is an external CLI
process (`claude -p`, `opencode run`) with its own session state, lasting minutes; an engine would
only wrap "start, wait, collect", which anfsd already does, plus adoption after restarts.

| Engine | Licence | Latest | Footprint | SDKs | Agent features | Fit (host daemon / prod Rails) |
| --- | --- | --- | --- | --- | --- | --- |
| [Temporal](https://github.com/temporalio/temporal) | MIT | v1.32.3, 2026-12-07 | server + DB (Postgres/MySQL/Cassandra); `start-dev` SQLite is dev-only | Go, Java, TS, Python, .NET, **Ruby (GA, v1.13.0 2026-12-08)** | signals, updates, timers; OpenAI Agents SDK integration | too heavy on a Pi / **good for cnfs production** |
| [Restate](https://github.com/restatedev/restate) | **BSL 1.1** (Apache-2.0 after 4 years) | v1.8.1, 2026-10-21 | one binary, embedded RocksDB, no DB | TS, Java/Kotlin, Python, Go, Rust (Ruby unsure) | durable steps, awakeables, virtual objects | lightest engine, but BSL / fair |
| [Inngest](https://github.com/inngest/inngest) | **SSPL** (Apache after 3 years) | v1.57.0, 2026-12-15 | one binary, SQLite; push model (calls your endpoint) | TS, Python, Go | `waitForEvent` with timeout, AgentKit HITL | licence / TS-centric |
| [Hatchet](https://github.com/hatchet-dev/hatchet) | MIT | v0.123.4, 2026-12-07 | `hatchet-lite` + Postgres, Docker | Python, TS, Go, **Ruby** | durable waits (sleep or event, CEL), rate and concurrency limits | Debian box only / good |
| DBOS Transact ([Go](https://github.com/dbos-inc/dbos-transact-golang), [py](https://github.com/dbos-inc/dbos-transact-py)) | MIT | Go v1.11.0, py 3.8.0, 2026-12-15 | **a library**, Postgres or SQLite (Go) | Python, TS, Go, Java, Rust (no Ruby) | checkpointed steps, durable sleep, send/recv, queues | the one that fits inside anfsd / none |
| [Trigger.dev](https://github.com/triggerdotdev/trigger.dev) | Apache-2.0 | v4.9.8 | Postgres, Redis, ClickHouse, runners; self-hosted lacks checkpoints | TS | waitpoints | heavy |
| [Windmill](https://github.com/windmill-labs/windmill) | AGPLv3 + EE | v1.910.1 | Rust + Postgres, a whole platform | many | approval steps | overkill |
| River (Go), Solid Queue (Ruby), Sidekiq, Oban | MPL / MIT / LGPL+commercial / Apache (unsure) | | DB- or Redis-backed queues | | no durable waits | Solid Queue is Rails 8's default for jobs |
| NATS-native engines (packtrail, grctl, ebind, durablefuture, Resonate on NATS: BUSL) | various | young | JetStream | Go | | nothing mature; licences mostly unverified |

AGENT-NATIVE.md names "Temporal, Restate or Inngest through a cnfs component" for production
orchestration. Licences narrow that: Restate is BSL and Inngest SSPL; **Temporal (MIT, Ruby SDK
GA) or Hatchet (MIT, Ruby SDK)** are the clean choices for a Rails app, Solid Queue first if no
durable wait is needed. None belongs on a dev host or a Pi.

Lift: a checkpoint journal per run (`submitted → working(pid, session id) → finished(subtype,
cost)`), side-effect steps (merge, install, push) idempotent with a recorded outcome (anfsd's
landing nearly is); approvals as **durable awaits with a timeout** (the run ends "awaiting", holds
no process, an approval event resumes it with `claude --resume <session id>`).

## 3. Operations agents fed by alerts

| Tool | Licence, latest | Layer | Safety model | Fit | Lift |
| --- | --- | --- | --- | --- | --- |
| [GlitchTip](https://gitlab.com/glitchtip/glitchtip-backend) | MIT; 6.2 2026-06 (OTLP logs ingest) | errors | MCP built in (`GLITCHTIP_ENABLE_MCP=True`, Streamable HTTP at `/mcp`, OAuth or token; 17 tools, the only write `update_issue`) | **excellent**, already a pcm container; 512 MB-2 GB (secondary) | the webhook carries **no issue id, event id or fingerprint** (Slack-attachment shaped; the id is only in `title_link`): treat it as a doorbell and read the issue through the API or MCP |
| [Sentry MCP](https://github.com/getsentry/sentry-mcp) | cli 4.8.0, 2026-12-07 (licence unsure) | errors read/triage | tools grouped in skills (`inspect`, `triage`, `seer`, `project-management`), `--skills`/`--disable-skills`; self-hosted only over stdio with `SENTRY_HOST`, WIP; scopes include writes; `search_*` call an LLM server-side | untested against GlitchTip: use GlitchTip's own MCP | **tool groups gated by flag** = action level |
| Sentry Seer (Issue Fix) | SaaS paid; not in self-hosted | fix pipeline | | not usable | the pipeline: summary → root cause → solution → PR (level 2) |
| [Alertmanager](https://prometheus.io/docs/alerting/latest/configuration/) | Apache-2.0, 0.35.1 2026-11-24 | ingest, group, dedupe | | one Go binary, arm64 | **webhook v4 payload** (`groupKey`, `alerts[]{status, labels, annotations, startsAt, endsAt, fingerprint}`) as the alert event's data; `group_wait`/`group_interval`/`repeat_interval`; inhibition |
| [Keep](https://github.com/keephq/keep) | core MIT + `ee/` (NOASSERTION on GitHub); v0.55.0; acquired by Elastic 2025 (secondary) | ingest, dedupe, correlate, workflows | workflows with read steps vs write actions; LLM correlation via Ollama | Python + DB + UI: too heavy for a Pi lane | **fingerprint fields declared per source**; partial dedup (firing/resolved collapse) vs full dedup (exact repeats) |
| [HolmesGPT](https://github.com/HolmesGPT/holmesgpt) | Apache-2.0, **CNCF Sandbox 2025-10-08**, 0.49.0 2026-11-30 | LLM triage | **read-only by design**; data via declarative *toolsets* (MCP servers can be toolsets); writes only via separate opt-in toolsets; no approval flow | runs on an ops host, not prod; k8s-leaning | toolsets as the unit of access; findings written back to the source |
| [k8sgpt](https://github.com/k8sgpt-ai/k8sgpt) | Apache-2.0, v0.4.41 | triage | deterministic analyzers find, the LLM explains; `--anonymize` | k8s only | **rules detect, model explains**; anonymize before the model |
| [Robusta](https://github.com/robusta-dev/robusta) | MIT, 0.56.0 | enrich, playbooks | triggers → actions → sinks; self-healing without documented approvals | k8s only | the trigger/action/sink triad |
| [mcp-grafana](https://github.com/grafana/mcp-grafana) | Apache-2.0, v2.7.0 2026-12-09, arm64 binaries | telemetry read | **`--disable-write`** | directly usable as the agent's telemetry tool | read-only flag at the tool server |
| Grafana Assistant | on-prem since 2026-04 but backend in Grafana Cloud | | | not local-first | |
| OpenObserve AI/SRE agent, MCP | Enterprise-licensed | | | AI parts not open | |
| [StackStorm](https://docs.stackstorm.com/inquiries.html) | Apache-2.0, 3.9.0 2025-10; low activity | remediation | packs of **typed actions with parameter schemas**; **Inquiries** (`core.ask`): JSON-Schema response, allowed users/roles, `ttl`, expiry → `timeout` branch | MongoDB + RabbitMQ: too heavy | typed actions; schema-validated, TTL'd approvals |
| [Rundeck](https://docs.rundeck.com/docs/administration/security/authorization.html) | Apache-2.0 core, PagerDuty | remediation | named predefined jobs; file-based `aclpolicy` by job, group and node | JVM | the allow-list as a file keyed by action and target |
| PagerDuty Paige, incident.io, Datadog Bits, Komodor Klaudia, Cleric, Parity | SaaS | | common stance: investigate read-only, then escalate | not local-first | the stance |

## 4. Telemetry for agents and apps

### Specs

- **OTel GenAI semantic conventions** moved to their own repo
  (https://github.com/open-telemetry/semantic-conventions-genai); status still **Development**.
  Agent spans `invoke_agent {gen_ai.agent.name}`, `execute_tool {gen_ai.tool.name}`, `plan`,
  `invoke_workflow`; metrics `gen_ai.client.token.usage` (`gen_ai.token.type` input|output),
  `gen_ai.client.operation.duration`; opt-in by
  `OTEL_SEMCONV_STABILITY_OPT_IN=gen_ai_latest_experimental`. **No cost attribute** (unsure in the
  moved docs): anfs's `cost_usd` stays ours. MCP conventions (`{mcp.method.name} {target}`,
  `mcp.server.operation.duration`) since semconv 1.39, Development.
- **OTel CloudEvents conventions** (Development): `cloudevents.event_id`, `event_source` required,
  `event_type`, `event_subject`, `event_spec_version`; context via the CloudEvents tracing
  extension (anfs's reserved `traceparent`). Messaging conventions: `messaging.system.name=nats`
  (renamed in 1.45); no NATS-specific page.
- **CloudEvents**: core v1.0.2, graduated; **no 1.1 work**, only a v2 wish list. NATS binding
  v1.0.2 (structured mode; a WIP draft may add binary mode over NATS headers: unsure).
  Distributed tracing and AuthContext are documented extensions. CESQL 1.0.0. Subscriptions API
  unreleased; discovery moved to **xRegistry** (v1.0-rc4: a catalog of message groups and schemas;
  its generator emits AsyncAPI and OpenAPI).
- **AsyncAPI 3.0** (3.1 page exists): the NATS binding is v0.1.0, server-level only; CloudEvents
  via message traits. Adds little over `REGISTRY.md` today; xRegistry is the better long-term fit
  for a type catalog (still rc).

### Agents emitting OTel

- **Claude Code** (https://code.claude.com/docs/en/monitoring-usage): `CLAUDE_CODE_ENABLE_TELEMETRY=1`,
  `OTEL_METRICS_EXPORTER`/`OTEL_LOGS_EXPORTER`, `OTEL_EXPORTER_OTLP_*`; traces beta
  (`CLAUDE_CODE_ENHANCED_TELEMETRY_BETA=1` + `OTEL_TRACES_EXPORTER`). Metrics
  `claude_code.token.usage`, `claude_code.cost.usage`; log events `api_request` (cost, tokens),
  `tool_result`, `tool_decision`; spans `claude_code.interaction`, `llm_request`, `tool`. Content
  capture off by default (`OTEL_LOG_USER_PROMPTS`, `OTEL_LOG_TOOL_DETAILS` opt in). **`claude -p`
  reads `TRACEPARENT`/`TRACESTATE` from the environment** and Bash children inherit it: anfsd can
  join a run to its triggering event's trace by passing the event's `traceparent` (anfs-orrt 2.10
  already anticipates this). Names are `claude_code.*`, not `gen_ai.*`: a collector transform maps
  them.
- **Codex CLI**: `[otel]` in `~/.codex/config.toml` (vendor docs). **OpenCode**:
  `experimental.openTelemetry` plus a community plugin (unsure).

### Collectors

| Tool | Licence | Notes |
| --- | --- | --- |
| OTel Collector (core/contrib, ~v0.166) | Apache-2.0 | arm64 packages; build a slim one with `ocb`; `memory_limiter` first; ~50-150 MB (unsure). Contrib has a **NATS receiver** (development stability); no NATS exporter upstream (a community distro `otelnats-collector` has a JetStream receiver and exporter) |
| Grafana Alloy | Apache-2.0 (unsure) | collector + Prometheus/Loki pipelines; ~66 MiB in a vendor benchmark |
| Vector | MPL-2.0 (unsure) | Rust, VRL transforms, NATS source and sink; ~150 MiB (vendor benchmark) |
| Fluent Bit | Apache-2.0, CNCF graduated | tiny for logs; OTLP in and out |

### Backends, sized for a lab (idle/small load)

| Backend | Licence | Footprint | Verdict |
| --- | --- | --- | --- |
| VictoriaMetrics + VictoriaLogs + VictoriaTraces | Apache-2.0 | single binaries, arm64; ~100-300 MB together (unsure); VictoriaTraces young (OTLP since v0.5) | **the lightest full stack**; Grafana OSS on top |
| `grafana/otel-lgtm` | wrapper Apache, components AGPL | one container (collector, Prometheus, Tempo, Loki, Pyroscope, Grafana); ~1-1.5 GB (unsure); upstream says dev/demo | the day-one quick start |
| Split LGTM (Prometheus, Loki, Tempo, Grafana) | AGPL (Prometheus Apache) | Tempo ~4.3 GiB vs VictoriaLogs ~1.1 GiB in a vendor trace benchmark | production-grade, heavier |
| Jaeger v2 (Badger) | Apache-2.0 | built on the Collector | traces only, cheap fallback |
| OpenObserve | AGPL-3.0 (+EE) | one Rust binary; ~665 MiB peak in one arm64 test | good Pi candidate if one UI for everything matters |
| SigNoz | MIT core + ee (unsure) | ClickHouse, 4 GB minimum | too heavy for a 4 GB Pi |
| Uptrace, ClickStack/HyperDX, Laminar, OpenLIT | AGPL / unsure / Apache+key / Apache | ClickHouse-based | heavy |
| Langfuse | MIT core + EE | ClickHouse 8 GiB + Postgres + Redis + S3 | 16 GB host only |
| Arize Phoenix | **ELv2** (source-available) | one container on SQLite, ~300-500 MB (unsure); OpenInference conventions | lightest LLM-trace UI; licence and convention caveats |

### Error tracking

GlitchTip (MIT; Postgres, optional Valkey; fits a Pi; OTLP logs since 6.2, traces not found) vs
self-hosted Sentry (FSL; Kafka, ClickHouse, Snuba; ~16 GB RAM per secondary sources: not
Pi-viable). Sentry SDKs link OTel spans to errors; GlitchTip receives the errors.

## 5. Daemon and supervision patterns

- **systemd** (Debian, Pi):
  - **Transient unit per run**: `systemd-run --unit=anfs-run-<run id> --collect -p RuntimeMaxSec=
    -p MemoryMax= -p CPUQuota= -p TasksMax=`, `KillMode=control-group` (the whole agent tree,
    subagents and tool children included). A deterministic name is idempotent (a second start
    fails); adoption after an anfsd restart becomes "list `anfs-run-*` units"; the cgroup survives
    anfsd. `--scope` keeps it a child of the caller (does not survive).
  - **Hardening** for anfs-xfuc's system service (`anfs-agent`): `ProtectSystem=strict`,
    `ReadWritePaths=<jobs>`, `PrivateTmp=`, `NoNewPrivileges=`, `ProtectHome=`,
    `IPAddressAllow=/Deny=`. Many of these are limited under a `--user` manager and `DynamicUser=`
    is system-only (unsure: to verify): one more reason for xfuc's system service.
  - **Timers** (xfuc option 3): `Persistent=true` (catch up after downtime),
    `RandomizedDelaySec=` + `FixedRandomDelay=true` (stable jitter across hosts), `AccuracySec=`.
- **launchd** (macOS): `StartCalendarInterval` runs a missed job on wake but not after power-off;
  no cgroups, only rlimits (`HardResourceLimits`), `ExitTimeOut`: per-run limits and
  process-group kill stay in anfsd (as today: `setsid`, SIGTERM then SIGKILL to the group).
- **Nomad**: BSL 1.1 since 1.7 (IBM), v2.1.1; single binary, runs on Pis (forum reports; footprint
  unsure); its `raw_exec` and parameterized dispatch jobs duplicate anfsd. Not worth it per host.
- **s6/s6-rc** (ISC; tiny, no resource control), **supervisord** (long-running only),
  **Kubernetes Jobs** (`activeDeadlineSeconds`, `backoffLimit`, `ttlSecondsAfterFinished`: the
  right vocabulary, the wrong scale).

### Budgets and kill switches

- **Claude Code** (print mode): `--max-budget-usd` is checked against a client-side estimate and
  **can overshoot by one response plus running subagents** ("leave headroom"); subagents count
  (v2.1.217+); **totals restored by `--resume` do not count**, so anfsd must sum spend per event
  across retries and resumes itself; `--max-turns`; `--output-format json` gives
  `total_cost_usd`, `num_turns`, `session_id`; `--session-id <uuid>` lets anfsd choose the id
  (adoption, resume). Agent SDK: `maxTurns`, `maxBudgetUsd`, result subtypes
  `error_max_turns`/`error_max_budget_usd`.
- **LiteLLM proxy**: per key/user/team `max_budget` + `budget_duration`, `tpm_limit`,
  `rpm_limit`: the only **server-side** cap (holds when a client estimate drifts); costs a process
  and a DB and `ANTHROPIC_BASE_URL` pointed at it.
- **Kill switches** (ops practice; no engine ships one turnkey): a pause flag checked before every
  dispatch (global and per rule); a circuit breaker (open after N consecutive failures or a spend
  spike in a window, half-open after a cooldown); a rolling daily ceiling per host summed from
  run results; "stop all" (today `anfs agents stop --all`; on Linux `systemctl stop anfs-run-*`);
  key revocation as the last resort.

## 6. Comparison: every candidate by layer

Layers: T transport, P protocol/message shape, R routing, D durability, I identity/auth,
Dsc discovery, O observability. Fit: ++ adopt-grade, + partial, − poor, −− no.

| Candidate | Layers | Licence | Footprint (Pi) | Fit | Cost to adopt | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| NATS + JetStream (have) | T R D I | Apache-2.0 | small | ++ | 0 | keep |
| CloudEvents 1.0.2 profile (have) | P | Apache-2.0 | none | ++ | 0 | keep |
| A2A 1.0.1 | P I Dsc | Apache-2.0 | HTTP server per agent | + (model), − (transport) | high for transport, nil for names | lift the model; §12 binding only on demand |
| Synadia Agent Protocol v0.3 | P R Dsc | Apache-2.0 | none beyond NATS | + | low (subject grammar, an adapter) | interoperate; keep `agents.>` free |
| NATS micro (`$SRV`) | Dsc | Apache-2.0 | in nats.go | + | low | lift (host agent liveness) |
| AGNTCY SLIM / OASF / Dir / Identity | T P Dsc I | Apache-2.0 | second broker; IdP | − | high | watch (MLS, signed records) |
| MCP 2026-07-28 | tools | open | per server | ++ as tool layer | low | use for tools only |
| Solace Agent Mesh | T P R D | Apache-2.0 (broker commercial) | broker + k8s | −− | high | lift topic tree |
| MS Agent Framework / AutoGen | in-process | MIT | | −− | | no |
| Dapr Agents | P R D I | Apache-2.0 | sidecars + Redis | − | high | lift run-as-workflow |
| Temporal | D | MIT | server + DB | − host, + prod | high | cnfs production candidate |
| Restate | D | BSL | one binary | + technically | medium | licence |
| Inngest | D | SSPL | one binary | − | medium | licence |
| Hatchet | D | MIT | Postgres + Docker | − host, + prod | medium | cnfs production candidate |
| DBOS Go | D | MIT | library | + | medium | only if anfsd needs a journal library |
| systemd-run transient units | supervision | LGPL (OS) | none | ++ on Linux | low | lift |
| Nomad | supervision | BSL | one binary | − | medium | no |
| HolmesGPT | triage | Apache-2.0 | Python CLI | + as reference | medium | lift toolsets; maybe run on the ops host later |
| Keep | ingest/dedupe | MIT + ee | Python + DB + UI | − | medium | lift fingerprints |
| Alertmanager | ingest/group | Apache-2.0 | one binary | ++ | low | adopt with the telemetry stack; lift its payload |
| GlitchTip + its MCP | errors, tool | MIT | Postgres | ++ | low (have) | adopt (have) |
| StackStorm / Rundeck | actions, approvals | Apache-2.0 | heavy | −− | high | lift typed actions, Inquiries, aclpolicy |
| OTel (semconv, OTLP, Collector) | O | Apache-2.0 | ~100 MB collector | ++ | low-medium | adopt |
| Victoria* + Grafana | O | Apache / AGPL | small | ++ | low | adopt for the lab |
| grafana/otel-lgtm | O | mixed | ~1-1.5 GB | + | trivial | day-one only |
| SigNoz, Langfuse, ClickStack | O | various | ClickHouse | − | | no on Pis |
| AsyncAPI 3 / xRegistry | catalog | Apache-2.0 | none | + | low | later; REGISTRY.md suffices now |

## 7. Sources

Protocols: https://a2a-protocol.org/latest/specification/ · https://github.com/a2aproject/A2A/releases
· https://github.com/i-am-bee/acp · https://lfaidata.foundation/?p=7689 · https://github.com/agntcy/slim
· https://datatracker.ietf.org/doc/html/draft-mpsb-agntcy-messaging-03 · https://github.com/agntcy/oasf
· https://github.com/agntcy/dir · https://github.com/agntcy/identity
· https://modelcontextprotocol.io/specification/2026-07-28/changelog.md
· https://modelcontextprotocol.io/seps/2663-tasks-extension
· https://github.com/solacelabs/solace-agent-mesh
· https://docs.solace.com/Agent-Mesh/Framework/concepts/event-driven-mesh.htm
· https://github.com/microsoft/agent-framework
· https://microsoft.github.io/autogen/stable/reference/python/autogen_ext.runtimes.grpc.html
· https://github.com/dapr/dapr-agents
· https://www.cncf.io/announcements/2026/03/23/general-availability-of-dapr-agents-delivers-production-reliability-for-enterprise-ai/
· https://nats.io/blog/nats-native-protocol-for-ai-agents/ · https://github.com/synadia-ai/synadia-agent-sdk-docs
· https://github.com/synadia-ai/synadia-agents · https://synadia.com/agentic-ai
· https://github.com/a2aproject/experimental-cpb-slimrpc
· https://docs.emqx.com/en/emqx/latest/emqx-ai/a2a-over-mqtt/architecture.md
· https://eventmesh.apache.org/docs/design-document/a2a-protocol
· https://docs.langchain.com/langsmith/deploy-standalone-server
· https://github.com/agent-network-protocol/AgentNetworkProtocol · https://akka.io/akka-agentic-ai-platform

Durable execution and supervision: https://github.com/temporalio/temporal · https://docs.temporal.io/cli/server
· https://github.com/restatedev/restate/blob/main/LICENSE · https://docs.restate.dev/server/overview
· https://github.com/inngest/inngest/blob/main/LICENSE.md · https://www.inngest.com/docs/self-hosting
· https://docs.hatchet.run/self-hosting/hatchet-lite · https://github.com/dbos-inc/dbos-transact-golang
· https://docs.dbos.dev/architecture · https://trigger.dev/docs/self-hosting/overview
· https://github.com/windmill-labs/windmill/blob/main/LICENSE · https://github.com/riverqueue/river
· https://github.com/rails/solid_queue · https://github.com/hashicorp/nomad/blob/main/LICENSE
· https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html
· https://www.freedesktop.org/software/systemd/man/latest/systemd-run.html
· https://code.claude.com/docs/en/cli-reference · https://code.claude.com/docs/en/agent-sdk/agent-loop.md
· https://docs.litellm.ai/docs/proxy/key_budgets

Operations: https://www.cncf.io/projects/holmesgpt/ · https://github.com/HolmesGPT/holmesgpt
· https://github.com/keephq/keep · https://docs.keephq.dev/overview/deduplication
· https://github.com/getsentry/sentry-mcp · https://docs.sentry.io/product/ai-in-sentry/seer/autofix
· https://gitlab.com/glitchtip/glitchtip-backend/-/raw/master/apps/alerts/webhooks.py
· https://glitchtip.com/documentation/mcp · https://glitchtip.com/blog/2026-06-22-glitchtip-6-2-released
· https://prometheus.io/docs/alerting/latest/configuration/ · https://github.com/grafana/mcp-grafana
· https://github.com/k8sgpt-ai/k8sgpt · https://github.com/robusta-dev/robusta
· https://docs.stackstorm.com/inquiries.html
· https://docs.rundeck.com/docs/administration/security/authorization.html

Telemetry and specs: https://github.com/open-telemetry/semantic-conventions-genai
· https://opentelemetry.io/docs/specs/semconv/cloudevents/cloudevents-spans
· https://opentelemetry.io/docs/specs/semconv/messaging/messaging-spans
· https://code.claude.com/docs/en/monitoring-usage · https://opentelemetry.io/docs/collector/components/receiver/
· https://pkg.go.dev/github.com/mikluko/otelnats-collector
· https://victoriametrics.com/blog/log-collectors-benchmark-2026/
· https://docs.victoriametrics.com/victoriatraces/changelog/ · https://pkg.go.dev/github.com/grafana/docker-otel-lgtm
· https://github.com/openobserve/openobserve · https://signoz.io/docs/install/docker
· https://langfuse.com/self-hosting/configuration/scaling · https://www.arize.com/docs/phoenix/self-hosting/license
· https://github.com/cloudevents/spec · https://github.com/xregistry/spec
· https://www.asyncapi.com/docs/reference/specification/v3.0.0 · https://www.asyncapi.com/docs/reference/bindings/nats
· https://docs.sentry.io/concepts/otlp/
