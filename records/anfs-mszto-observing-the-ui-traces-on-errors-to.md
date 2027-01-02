---
type: item
id: anfs-mszto
title: "Observing the ui: traces on, errors to GlitchTip, alerts to an agent that fixes (the loop)"
kind: plan
state: draft
unit_id: ov6mkzcl1q
name: grebe
created_at: "2026-12-22T19:21:51+08:00"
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

## Configuration, step by step

Every step is declared in a file or a hook and idempotent: rerunning it changes nothing. On a new
machine (or another organisation), steps 1 to 5 are the whole setup; each says how to rerun it.

1. The services: `pcm up telemetry && pcm up glitchtip` (pcm runs them from the anfs sources;
   postgres and valkey come with glitchtip). GlitchTip's secret key and admin password are
   generated once by its `secret` script into `$PCM_STATE_HOME/containers/glitchtip/state.env`
   (0600), through `.env.schema`'s `exec()`; sign-up is off, it listens on loopback, its MCP server
   is on. Rerun: the same command.
2. The ui's GlitchTip project and DSN: `pcm bind glitchtip --as anfs/ui project=anfs-ui org=anfs
   platform=ruby-rack` get-or-creates the admin, the organisation `anfs`, its team, the project and
   its key, and prints the DSN (`CONTAINER_DSN` for the ui's container) and the issues page.
   With `webhook=anfsd` it also makes the project's new-issue alert, posting to anfsd's receiver
   (the address from `anfsd hooks url glitchtip`, never on a command line). Rerun: the same command.
3. The ui's settings, from that output (cutover, below): `ANFS_UI_OTLP_ENDPOINT`,
   `ANFS_UI_SENTRY_DSN`, `ANFS_UI_GLITCHTIP_URL`, `ANFS_UI_GRAFANA_URL` in its local.env, then
   `pcm down ui && pcm up ui`.
4. The receiver: `ANFSD_HOOKS_PORT=<port>` in `~/.config/anfsd/anfsd.local.env`, `anfs bus
   restart`; its token is made on first use (`~/.local/state/anfsd/hooks/token`, 0600).
5. The alert rules: the collector's spanmetrics connector (request metrics from every server span)
   and Grafana's alert rules (a slow route: p95 over 5 minutes above 1 s; any 5xx), contact point
   and policy are files in the telemetry resource, provisioned on every start; they turn on by
   themselves (`TELEMETRY_ALERTS`) once `anfsd hooks url grafana` answers. Rerun: `pcm up
   telemetry` (Grafana's database is not kept: the files are the configuration).
6. The agents' read-only tokens: `pcm bind telemetry --as anfs-agents token=read` (a Viewer
   service account and its token, kept while Grafana takes it) and `pcm bind glitchtip --as
   anfs/agents project=anfs-ui org=anfs token=read` (a read-scoped API token). Nobody runs these by
   hand: the MCP helpers do (step 7).
7. The MCP servers: the anfs space's `space.yml` declares `mcp:` (grafana: the telemetry
   resource's `mcp-grafana`, mcp-grafana `--disable-write` on stdio; glitchtip: GlitchTip's own
   `/mcp`, its header from the resource's `mcp-headers`); `wsm install anfs` hands them to the
   claude package's adapter, which writes `~/spaces/anfs/.mcp.json` (merged; no token in it).
   Claude Code asks once in the space before starting each. Rerun: `wsm install anfs`.

## Cutover (the live ui; the person's)

After merging the `mszto` branches (kernel, extensions, runtime, events, anfs) and updating the
sources:

1. `ANFSD_HOOKS_PORT=4319` in `~/.config/anfsd/anfsd.local.env`; `anfs bus restart` (the new
   anfsd: `ppm install` of anfs/anfsd from the merged runtime).
2. `pcm up telemetry` (the rules turn on); `pcm bind glitchtip --as anfs/ui project=anfs-ui
   org=anfs platform=ruby-rack webhook=anfsd`.
3. In `~/.config/pcm/containers/ui/local.env`: `ANFS_UI_OTLP_ENDPOINT=http://host.containers.internal:4318`;
   `ANFS_UI_GRAFANA_URL=https://roberts-macbook-pro.beardie-kardashev.ts.net/grafana`; and from
   step 2's output `pcm bind glitchtip --as anfs/ui project=anfs-ui org=anfs platform=ruby-rack |
   sed -n 's/^CONTAINER_DSN=/ANFS_UI_SENTRY_DSN=/p; s/^URL=/ANFS_UI_GLITCHTIP_URL=/p' >> ~/.config/pcm/containers/ui/local.env`.
4. `pcm build ui` (the Gemfile changed), then `pcm down ui && pcm up ui`.
5. `wsm install anfs` (the MCP servers), then approve grafana and glitchtip in a Claude Code
   session there.

## Log

- 2026-12-22 (Claude): stage 1 built and proven with a trial ui (the worktree, port 9393, beside
  the live one). The ui: sentry-ruby with its Rack middleware, the error handler reports (release
  `anfs-ui@<version>`, environment `local`, the trace id as a tag), on only with
  `ANFS_UI_SENTRY_DSN`; the request log (common_logger) through OpenTelemetry's logs bridge to
  VictoriaLogs with trace and span ids; Admin's Telemetry page (`/admin/telemetry`: endpoint, DSN
  host and project, never its key, links) and its test error (POST, guarded as a row's action,
  CSRF). Tempo: trace 0b058ff3b04f70f79087e01c1e1c349f, POST /admin/telemetry/test-error 500 with
  its exception event. VictoriaLogs `trace_id:0b058ff3b04f70f79087e01c1e1c349f`: the request's
  line with trace and span ids. GlitchTip (API, read token): issue 1 `Anfs::TelemetryTestError`,
  release anfs-ui@0.51.0-dev.4, environment local, that trace id, 35 frames, top `app.rb`
  `test_error!`. Screenshots in ~/work/mszto-shots/. ui suite 408 runs, 0 failures; RuboCop clean.
- 2026-12-22 (Claude): the configuration declared (above), stage 2's push path and the MCP servers
  (anfs-rlvxb has the detail). Proven on the bus (`anfs event list`, shipped to JetStream): an
  `error.created` for issue 1 with its trace id, a `telemetry.alert` "Server error" for
  /admin/telemetry/test-error (500) and its resolved, a `telemetry.alert` "Slow route" for the
  ui's new admin-only slow test request (/admin/telemetry/test-slow, 3 s; p95 4850 ms). No
  dispatch rule matches them. Both MCP servers answered raw MCP calls, writes refused.

## Open (stage 1 and the configuration)

1. GlitchTip's organisation slug is `anfs`, the project `anfs-ui`: right names?
2. `GLITCHTIP_ALLOW_PRIVATE_IPS` and `GLITCHTIP_ENABLE_MCP` default on (GlitchTip on loopback):
   keep, or on only where a receiver is?
3. The request metrics are by `url.path` (Rack's spans carry no route): a path with an id is a
   series of its own (expired after 5 minutes). Enough, or a route attribute in the ui first?
4. The slow-route threshold is one number in the rule's file (1 s), not a setting (Grafana does
   not interpolate the environment in a rule). Per route, as open question 3 above asks?
5. On Debian, does a container reach anfsd's loopback receiver at `host.containers.internal`
   (pasta)? Checked on macOS only.

**Decided:** (the person, 2026-12-22) Open 5 (can a container reach anfsd's loopback receiver at `host.containers.internal` on Debian) is tested in a pmm Debian 13 VM, not on node2: the same VM test bed as anfs-g3v89's remote implode.

Log, 2026-12-22, the cutover (Claude, the person present): the five mszto branches merged (local,
unpushed); anfsd built from runtime and restarted with ANFSD_HOOKS_PORT=4319 (the trial receiver
and trial ui stopped); `pcm bind glitchtip --as anfs/ui ... webhook=anfsd`; the ui's four
settings in its local.env; the ui built and restarted. Proven on the live stack: the live ui's
test error reached GlitchTip (issue 1, count 2 to 3; a repeat raises no new error.created, by
design); three test errors raised Grafana's "Server error", which reached the bus through the
live anfsd as telemetry.alert (14:16Z). MCP from a session in ~/spaces/anfs: GlitchTip's
get_issue and Grafana's get_tempo_trace both answered. Found: anfs-s9ddq (Grafana's database not
on a volume: a recreate drops the MCP token), anfs-rq978 (bind and alert-webhook use PATH's anfsd,
the release, not the bus's dev build: worked around with the dev build first on PATH).

Open 5, tested (Claude, 2026-12-22, on anfs-g3v89's pmm Debian 13 VM, `~/scratch/implode-bed/bed mszto5`): yes. Rootless podman 5.4.2 on its default network, with anfs/podman's `50-anfs.conf`: host.containers.internal is 169.254.1.3 and a container reaches a listener on the VM's 127.0.0.1:4319. Without the file: 169.254.1.2, connection refused.
