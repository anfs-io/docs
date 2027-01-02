---
type: document
kind: research
created_at: "2026-12-24T01:15:36+08:00"
description: "For operating an organisation's own machines (A) the dev-only line no longer holds: anfsd is already planned and built as that runtime, and 13 items make it production-ready (first: a hub at default limits takes one device); for the products' tenants (B) the decision holds."
generated: {by: claude-code, at: "2026-12-24T01:12:35+08:00"}
---

# Research: anfsd in production: what limits it (scale, security, operations) and the items to make it ready

For [anfs-ip65w](anfs-ip65w-anfsd-in-production-what-limits-it-scale.md).

Read-only, 2026-12-24, against main of the docs store, kernel (853a8fcc, anfs-c1d9b merged),
runtime (3ff39f6, v0.51.0 and three test commits), events (2522e71) and the installed anfsd
v0.51.0 and nats-server v2.15.1. No code changed. Measurements ran in the scratchpad: temp HOMEs,
a copy of runtime's go/ with scratch tests added, an embedded NATS or a scratch nats-server on
port 57299; never the live anfsd, NATS or bus. The scripts and tests:
`/private/tmp/claude-501/s/890545998482/scratchpad/` (`bench/go/internal/shipper/zz_*_test.go`,
`scripts/emit-bench.sh`, `scripts/js-reserve.sh`; a scratchpad, so gone after a reboot).

The two meanings, kept apart throughout:

- A: anfsd running an organisation's own hosts and agents for real (fleet nodes, a hub and the
  devices joined to it, dispatch, the inbox, the bus).
- B: anfsd inside a product's production serving the product's customers (cnfs apps, LGAT, RWS).
  The builders' glossary's "tenant" is something else (anything acting on the bus by its public
  conventions), so this attachment says "customers" for B.

## In brief

- The line was drawn on 2026-10-24 for one person's one host, and for the products. For B every
  reason still holds. For A none of the reasons is a limit of kind: since 2026-12-16 the person's
  own decisions plan and build anfsd as the runtime of an organisation's hosts (always-on agents,
  the operations lane's ops host, dvm's hub joins, machine care, fleet upgrades over the bus). The
  overview's sentence is stale for A and only the docs store says it: neither the kernel's
  AGENTS.md, the runtime's README and AGENTS.md, nor anfsd's, nats's, agm's, fleet's or dvm's
  READMEs mention production at all.
- What keeps A out of production is a list of concrete gaps, not a ceiling. The first is a bug
  measured here: at the default limits a hub takes one device; with two, anfsd cannot make its
  streams and the hub's shipper stops.
- Scale today: about 100 events a second per host by setting (27,000 unthrottled on this Mac),
  2 runs at once per host by setting, 16 RPC calls at once, and the bash log reader as the first
  wall (60 s for 100,000 lines of one month, about 10 minutes for a million).
- Security: the ui's writes reach every tailnet viewer (anfs-qu9s8 covers it), the hub trusts a
  device's own `host` attribute (new), actors are claims except a dispatched run's, everything
  runs as the person's Unix user, and there is no audit copy off the host.

## 1. Why the line was drawn, and whether each reason holds

| # | Where | What it says (quoted) | A | B |
| --- | --- | --- | --- | --- |
| R1 | AGENT-NATIVE-REVIEW.md §0 (framing, 2026-10-24) | "The bus is a development-environment tool, not production. Its purpose: 1. bring real agent monitoring into the anfs substrate; 2. let the layers above (cnfs, then lgat) design around a bus while they develop; 3. one day move to real production platforms that `anfsd` neither governs nor runs." | No longer holds: see "What changed for A" below | Holds |
| R2 | AGENT-NATIVE-OVERVIEW.md §1 | "It is a dev-environment tool. `anfsd` never goes to production. What higher layers (cnfs, lgat, RWS) inherit is the contract: the envelope and the actor/space model, published as a standalone spec. In production they implement it on their own infrastructure." | The first two sentences no longer hold; the contract sentence holds | Holds |
| R3 | AGENT-NATIVE-OVERVIEW.md §2.4 | "Same envelope on both sides; only the transport is configuration. No anfsd, runs, dispatch rules or harnesses in production: orchestration there is ActiveJob/Solid Queue plus an approvals engine, with a durable workflow engine only if long agent conversations need one." | Does not apply: runs and dispatch on an organisation's hosts are the point (records/ov6mkzcl1q-operations.md shape 2: "a dispatch rule wakes a headless agent") | Holds; the engines are Temporal or Hatchet (anfs-3cvx, decided 2026-12-16, 3) |
| R4 | AGENT-NATIVE-REVIEW.md §1 | "The main risk is not the bus. It is `anfsd` accreting workflow opinions until it becomes chorus again." | Holds as a design rule (mechanisms, workflows as tenants: anfs-hgiui keeps the workflow in chorus); it is no reason to keep anfsd off real hosts | Holds |
| R5 | AGENT-NATIVE-REVIEW.md §7 | "`anfsd` facilitates this only as a local proving ground. CNFS designs around the envelope and the actor and space model, and never depends on `anfsd`." §7.3: "`anfsd`'s runs, dispatch rules and harnesses must not leak into CNFS." | Does not apply (about the products) | Holds |
| R6 | AGENT-NATIVE.md, "Beyond the dev host" | "cnfs is a factory for business apps; in production those apps want to be agent native too, but they will not run the anfs tool suite." | Does not apply: an organisation's hosts do run the suite | Holds |
| R7 | AGENT-NATIVE-REVIEW.md §7.1-7.2 | Rails.event "is synchronous and in-process: no durability and no transaction awareness"; business facts become "an outbox row in the same transaction as the change" | Does not apply: the spool is the tools' outbox and is durable | Holds: an append to a host's spool cannot join a database transaction |
| R8 | AGENT-NATIVE-REVIEW.md §5.2 F6; events SPEC.md §4 | F6: "On a single-user dev host this is not a threat model: do not build signing." SPEC §4: self-asserted actors are "acceptable only on one person's development host, and only there"; "In production the publisher attests the actor." | Holds, and it is A's real gap: a fleet with another owner's device, or a second person, is not one person's host (section 3, Actors) | Holds: the products' publishers attest |
| R9 | records/umbxis6sgz-tsm.md decision 1 (2026-12-12) | "Scope: dev and backplane hosts and the person's phone. Production servers are out of scope (Ansible)." | Holds as tsm's scope (which hosts tsm configures), not anfsd's; an organisation's backplane hosts are in it | Holds |
| R10 | SPEC.md §5 | "In production a layer runs its own NATS (or none); the same scheme carries over unchanged." | Does not apply | Holds |

What changed for A since the line was drawn, each a decision or a build of the person's:

- anfs-xfuc (agreed in principle 2026-12-16): "anfsd as a systemd system service under a
  dedicated user (`anfs-agent`, ...) listening on the bus; a dispatch rule starts a headless run".
- records/ov6mkzcl1q-operations.md, the shape (the person, 2026-12-16, agreed in principle), 4: "No model on
  production hosts: the agent runs on an ops host ...; a production action is a typed bus message
  to that host's anfsd, which runs it from an allow-list." That already puts anfsd on a product
  company's production-adjacent hosts: an ops host is A, never B.
- anfs-u8krt (decided 2026-12-21, dvm 0.1 and 0.2 built): devices join a hub by nkey, each its own
  NATS account, the bus filtered by space. The runbook for Sapphire, node2 and bp1 is not run.
- anfs-c1d9b (decided 2026-12-23, merged at kernel 853a8fcc): core's machine care, the drain and
  restart of anfsd through agm's hooks.
- anfs-ewjz8 (decided 2026-12-23): fleet upgrades announced on the bus, breaking releases upgraded
  together.
- anfs-rgori (built 2026-12-23): anfsd serves the toolkit API, the ui's only way in.
- The overview's own Status table shows 01 to 06 merged: every piece the line called a dev tool is
  in daily use, and the person's question in the item says anfs relies on it completely.

So for A the line describes the October host, not the December design.

## 2. Scale

### What bounds anfsd today

| Bound | Where | Value (default) | Effect |
| --- | --- | --- | --- |
| One anfsd and one NATS per host and user | launchd agent or systemd `--user` units (anfsd README, nats README) | one each | every host is its own failure and trust domain; no shared state between hosts but the bus |
| The emit | `lib/anfs/events.sh` `_anfs_event_log`: one `write(2)` with O_APPEND, a line at most 4096 bytes | measured below | never blocks or fails; the cost is the bash call |
| The shipper | runtime `internal/shipper`: one loop, `bus.MaxPending` 256 publishes in flight, a token bucket per scope (`ANFSD_SHIP_RATE` 100/s, `ANFSD_SHIP_BURST` 1000), cursors written by temp file, fsync and rename after each batch, `AckTimeout` 5 s | 100 events/s per host while a backlog exists (measured) | the files hold the rest; nothing is lost |
| The stream `ANFS` | runtime `internal/bus`: file storage, R1, limits retention, discard old, `ANFSD_STREAM_MAX_AGE` 90d, `ANFSD_STREAM_MAX_BYTES` 1 GiB, duplicate window 24 h, max message 4 KiB | about 3 million events at 320 bytes a line | a window, not the record; at 100/s it is full in about 8 hours, not 90 days |
| JetStream's caps | anfs/nats `nats.env`: `ANFS_NATS_MAX_FILE` 2 GiB, `ANFS_NATS_MAX_MEM` 64 MiB; `max_payload` 64 KB | 2 GiB for every stream on the host | reserved per stream at creation: the hub bug below |
| NATS's shape | anfs/nats `bus.sh`: one server, no cluster, no system account; a hub is a star of leaf connections, each device its own account (dvm) | one server per host | a hub's failure is its devices' loss of the shared view; every approve, revoke or space change restarts the hub's NATS (anfs-u8krt proposal 23) |
| The hub's staging streams | runtime `bus.EnsureStream`: one `ANFS_SRC_<device>` per device, `MaxBytes` the same 1 GiB as `ANFS`, kept for the duplicate window | 1 device (measured) | see the bug |
| The log's growth | month files forever (AGENT-NATIVE.md, "Decided": the files are the permanent record); runs/, approvals/ and the supervisor's indexes unbounded (review F8, still open: no prune or retention in runtime's code) | this Mac: 18,621 lines, 8.3 MB since 2026-10; the machine scope 18,487 of them, December alone 9,757 in the spool and 8,442 recorded | the bash reader below |
| The readers | `anfs event ls` and `wsm event ls` (bash): every month file of the scope read with `mapfile`, each line parsed in bash, then sorted; `--since` skips whole months only; `-f --once` (how an agent and `report wait` wait) reads the backlog first | measured below | the first wall; `wsm listen` reads by byte cursor and is not affected |
| Consumers | dispatch `MaxAckPending` 64, report sink 1 (review F8: one failing event holds rendering about 12 minutes), recorder 256, notify 1000 | | |
| Dispatch | `ANFSD_MAX_RUNS` 2 per host, each role's concurrency, `ANFSD_DAILY_USD` 20, `ANFSD_BREAKER` 3 failures in a row | 2 runs at once per host | each run is a harness CLI (claude -p and the like) in its own agm job (a worktree), as the person, on the person's harness login (`ANFSD_CLAUDE_BARE` off: OAuth or the keychain); `verify:` runs on the host |
| Dispatch across hosts | `dispatch.Handle` skips `ev.Foreign(host)` | each host dispatches its own events only | nothing schedules a run onto another host; a hub's rules act on its own events and on any whose `host` is missing or its own (section 3) |
| Long-running agents | `agm up`, anfsd's tick `ANFSD_AGENTS_TICK` 10 s | one process per always agent | bounded by the host |
| The toolkit API | runtime `internal/rpc`: `ANFSD_RPC_MAX` 16 calls at once, one tool process per call, 60 s timeout | 16 per host | the ui's every read and write |

### Measured

All on this Mac (Apple silicon), in temp directories.

| What | How | Result |
| --- | --- | --- |
| Emit, Go | 100,000 `cloudevent.Append` (anfsd's own writer) into a temp spool | 20,000 events/s |
| Emit, bash | 2,000 `anfs_event_log --machine report.created` in one bash process, temp HOME (`scripts/emit-bench.sh`) | 201 events/s; a tool's own start (0.7 s for `anfs event ls` on a small log) dominates any real emit |
| Ship, unthrottled | the runtime's shipper and spool on an embedded nats-server (the module's v2.15.1, the pinned version), rate 10^6, 100,000 events, 1 and 10 scopes | 27,400/s and 26,600/s: the cursor fsync per 256-line batch and the acks bound it |
| Ship, at the defaults | rate 100, burst 1000: 3,000 events in 1 scope; 20,000 events across 10 scopes | 20.0 s (the burst, then 100/s); 100.0 s for 20,000 across 10 scopes: every scope's burst once, then 100/s for the whole host. `collect` fills each 256-line batch from the first file with a backlog, so the per-scope buckets never run side by side: review F8 ("a flooding scope stalls shipping for all scopes") holds, and a backlog drains at one scope's rate |
| Read, bash | `anfs event ls` (kernel 853a8fcc) in a temp HOME, one month file of N lines | 1,000: 1.96 s `--json`, 0.70 s `--type run.completed`; 10,000: 25.0 s and 5.93 s; 100,000: over 535 s `--json` (stopped), 60.4 s `--type`; `--since 1h` the same as without it (5.88 s at 10,000). A million: not run; about 10 minutes filtered (0.6 ms a line), the `--json` form hours |
| Read, other tools | the same million lines (319 MB) | `grep -c` 2.7 s, `jq` select 4.1 s, `anfsd validate` (Go, the whole spec) 21 s |
| The hub's JetStream | scratch nats-server, `max_file_store: 2GiB` (`scripts/js-reserve.sh`): `ANFS` 1 GiB, then staging streams of 1 GiB | `ANFS` ok, the first staging ok, the second: "insufficient storage resources available (10047)" |
| The hub, anfsd's own code | `bus.EnsureStream` with anfsd's defaults (90d, 1 GiB, 24 h) on an embedded server with anfs/nats's caps, 0 to 3 devices (`zz_hub_test.go`) | 0 and 1: ok. 2: `stream ANFS: ... insufficient storage resources available`; 3: the third staging stream refused. `NeedsEnsure` stays true, so `Drain` returns before it publishes: the hub's shipper ships nothing, its own events included, and retries on the backoff |

The hub bug is a bug of A today: once a second device's join is approved on a hub left at the
defaults, the hub stops putting events on its bus (the files keep them). Not yet seen live
because anfs-u8krt's runbook has not been run (Sapphire, node2 and bp1 are off the bus until they
rejoin). The fix is small: a staging stream holds only the duplicate window, so its `MaxBytes`
can be a fraction (or none, bounded by age), and `anfs bus status` can say how much of
`ANFS_NATS_MAX_FILE` the streams reserve.

On this Mac the machine scope's December is already about 18,000 lines across its two files, so a
filtered `anfs event ls` of that scope takes about 11 s today, and every `-f --once` wait on it
pays that before it starts following.

### The ceiling, penciled in

Estimates, from the code and the numbers above; none is a load test of a fleet.

| Dimension | Today, at the defaults | What lifts it | Then |
| --- | --- | --- | --- |
| Devices per hub | 1 (the bug) | staging streams sized to their window; `ANFS_NATS_MAX_FILE` sized from the devices | NATS takes thousands of leaf connections; the hub's own limits are its disk (`ANFS` holds every device's shared events in one 1 GiB, 90-day window), one recorder, sink and notifier for all, and a NATS restart for every join change. Pencil 20 to 50 devices on one hub. Beyond: JWT accounts with a resolver (accounts added without a restart; anfs-u8krt proposal 18 chose config-file accounts for now), then a 3-server cluster with R3 streams |
| Events a second, per host | 100 sustained (a setting) over a 1,000 burst; the bash emitter 200 per process | `ANFSD_SHIP_RATE`; fair batches across scopes | 27,000 a host is the shipper's own ceiling here; the stream window (about 3 million events) and the 24 h duplicate window bound how long a burst can lag |
| Events a second, a hub | the sum of its devices, through sourcing | the same | one R1 file store; tens of thousands a second before the hub's disk is the limit (estimate) |
| Log size per scope and month | about 10,000 lines keeps `event ls` under about 10 s | a Go reader (anfsd already parses the spec in 21 s per million lines; an index by type or time cuts that further); retention or archiving of old months | a million lines a month readable in seconds |
| Runs at once | 2 per host, $20 a day | `ANFSD_MAX_RUNS`, `ANFSD_DAILY_USD` | the host's memory and CPU, and the harness login's rate limits (one person's subscription per host user unless anfs-c3tc's proxy or an API key); a fleet's total is nodes times its setting, with nothing scheduling across hosts |
| Toolkit API calls | 16 at once per host | `ANFSD_RPC_MAX` | one process per call; the ui of one person is far below it |

## 3. Security

| Area | Today | Gap | Covered by | Missing |
| --- | --- | --- | --- | --- |
| The RPC socket and its grants | macOS: TCP 127.0.0.1:47100, the first line a token (`token.read`, `token.write`, 0600 in `$ANFS_STATE_HOME/rpc`, compared in constant time); Linux: `rpc.sock` and `rpc-write.sock`, 0600. Grants read, write and terminal (refused, 77). The ui holds the write token | The socket is sound; the ui in front of it is not: ui-kit's `may_act?` is true for every request when the ui is bound to loopback, and `tailscale serve` arrives from loopback, so every tailnet viewer writes (anfs-zzmqe's finding, still true at kernel 853a8fcc, `vendor/anfs-ui-kit/lib/anfs/ui_kit/roda.rb:331`). A write carries a grant, never a who; tokens are made once and never rotated | anfs-qu9s8 (ready: writes only for the logins tsm's policy lists), anfs-3u87v (ui auth), anfs-4ojg | Who wrote, carried through RPC into the events (`approval.given` by a login, resolved to a person by hrm); a token rotation command |
| The bus's auth | Clients on 127.0.0.1:47222 with passwords (plaintext in `server.conf`, 0600, and `users/`); `anfsd` and `admin` unrestricted; `reader` subscribes to all of `anfs.>` and its password is mounted into the ui's container; a layer user per `ANFS_BUS_LAYERS` publishes `anfs.*.<layer>.>`. A hub: a leaf listener on one address (the tailnet's), devices by nkey only, each its own account, filtered by space (dvm, built) | No TLS on the leaf listener (WireGuard covers a tailnet link; a LAN link is plaintext; nkey auth signs a nonce, so no secret crosses); a layer user may publish into any space, anfs-dev included; `reader` sees every space; no rotation of the local users | anfs-u8krt (built; runbook not run), anfs-ceeb (draft: owner accounts, TLS, rotation; its leaf half superseded by anfs-u8krt's device accounts), anfs-zzmqe | Layer users scoped by space; anfs-ceeb re-scoped after anfs-u8krt |
| Secrets | fnox with 1Password (vsm), OpenBao for cim's sites; on disk: NATS passwords, RPC and webhook tokens, the device's bus seed (`~/.local/state/dvm/bus.nk`, 0600). Dispatched runs: an env allow-list and the harness sandbox's `denyRead` block-list | A run is the harness on the host as the person, `verify:` unsandboxed, the person's credentials reachable (anfs-i7wc's findings) | anfs-i7wc, anfs-c3tc, anfs-0pj3, anfs-j9te, anfs-avta | Nothing beyond those; anfs-i7wc should land before another owner's events can trigger runs |
| Actors | A spool line's `actor`, `actorspace`, `actorrole` and `host` are what the writer says; a dispatched run's lines are stamped (`actorrun`, `actorclaimed`); approvals come only through the inbox (`/dev/tty`, or the ui's grant) | The hub trusts each event's own `host`: `cloudevent.Foreign` is `e.Host != "" && e.Host != host`, and dispatch, the report sink and notify skip only foreign events. An event a device writes into a shared space with no `host`, or the hub's name, is the hub's own to its rules: a device can start the hub's paid runs. The hub knows which staging stream it sourced each event from and does not use it. "The person" who approves is whoever is at that terminal, or any tailnet viewer through the ui | anfs-ceeb (an attested sender owner for cross-owner messages), SPEC §4 | The hub attests `host` from the stream it sourced (stamped, or refused when the line says another); the person behind an inbox answer (above) |
| The tailnet's exposure | The person's policy is allow-all; serves through `tailscale serve`; no tags (tsm decision 3); the hub's 7422 on its tailnet address | Every tailnet device reaches the ui's writes and the leaf port (nkeys guard the bus) | anfs-qu9s8 (`tsm check`: Funnel, binds, writes without an identity, allow-all, key expiry), anfs-ceeb's tailnet half (tags, grants, `tests`) | A `tsm check` row for the bus: the leaf port reachable only from joined devices' nodes |
| Multi-user hosts | Everything runs as the person's Unix user: anfsd, NATS, runs, the ui's container | A second local user reaches the loopback ports (the tokens and passwords stop them) and the ui on loopback (no auth: writes) | anfs-xfuc (a system service under `anfs-agent`), anfs-ca45b (ring 0 under its own identity; its open question 2: awkward on macOS), anfs-zm2r | A stated rule until anfs-ca45b: one person per host is the supported configuration (recommendation 1's wording) |
| Updates | anfs-c1d9b merged: a policy in `machine.yml`, a timer, the drain, the way back for sources; anfsd and NATS pinned by sha256 in the kernel's `pins.yml`; sources pulled by git | Trust is the GitHub accounts behind the sources and the tap: nothing verifies a signature; a fleet installs whatever its sources' main says; Homebrew has no way back | anfs-ewjz8 (breaking releases together), anfs-x3638 | Signed release tags verified at `anfs upgrade` |
| Audit | The event log (append-only by convention), anfsd's approval records, the recorder's `.bus.jsonl` copies of joined spaces | The person's user can rewrite any month file (the shipper reads a shorter file again from its start); no copy leaves the host except the hub's 90-day window of shared spaces | anfs-j9te (OpenBao's own audit) | An off-host, append-only copy of each host's log, and a check that a month file was not rewritten |

## 4. Operations

- HA, a hub's failure. A hub is one nats-server and one anfsd (mbp2, a laptop: anfs-ceeb Needs
  the person 2 recommends moving it to Sapphire). While it is down every device keeps its own
  stream, spool and dispatch of its own events; lost meanwhile: the shared view (sourcing resumes
  when it returns, within each device's own 90-day window), notifications for every host (only
  the hub notifies: anfs-wliw), the hub's word of devices' approvals waiting (anfs-9i7j). There is
  no standby, and moving the hub means a new join for every device (a join names its hub by host
  name, dvm). Lift, in order: the hub on an always-on host; a join that names the hub's role so
  the hub moves by one change; a 3-server cluster only when an organisation needs it.
- Backup and restore. The files are the record and `ANFS` can be refilled from them (reset the
  cursors: anfs-ceeb's migration fallback). What else is state: anfsd's cursors, `runs/`,
  `approvals/`, `policy/<space id>.json` (the approvals the person accepted at a terminal), the
  schedule's and hooks' records; NATS's `users/`; the device's bus seed (lost: a new join). No
  command backs them up, nothing restores them, no drill exists (searched: no item).
- Upgrades across a fleet (anfs-ewjz8). Decided, not built; machine care per host is built. The
  breaking case is real now: anfs-u8krt's runbook takes joined devices off the bus from the hub's
  first render with the new nats until each device upgrades (accounts, `js_ack_fc_v2`). Nothing
  tests a hub and a device one release apart, and a join does not say a version is incompatible.
- Observability. `anfs bus status` (rows, exit 1 on a failure), NATS's monitoring on
  127.0.0.1:47223, anfsd's log (a file on macOS, the journal on Linux), the events themselves
  (`run.*`, `upgrade.*`, `device.*`, `podman.*`), webhooks in (GlitchTip, Grafana: `ANFSD_HOOKS_PORT`);
  the lab telemetry stack is decided (anfs-3cvx 5) and heartbeats too (anfs-3cvx 10). anfsd
  exports no metrics, and nothing tells the person when anfsd, NATS, the shipper's lag or a hub's
  link fails; the overview's own rule ("Alerts about the bus or the agents themselves go out of
  band to a human, never over the bus") is not built.

## 5. Recommendations

**Needs the person:** take, change or drop each; for 3, say which items to file (none is filed).

1. Rewrite AGENT-NATIVE-OVERVIEW.md §1's paragraph "It is a dev-environment tool..." (A) as:
   "anfsd runs an organisation's own hosts; it is never in a product's customer path. On the
   hosts an organisation owns (its people's machines, its servers, a product company's ops
   hosts), anfsd is the runtime: the bus, a hub and its devices, dispatch, the inbox. Until the
   items of anfs-ip65w are done it is production for one person's hosts only. What the products
   (cnfs, LGAT, RWS) inherit for their customers is the contract: the envelope and the actor and
   space model (anfs-io/events); they implement it on their own infrastructure." Rename §2.4 to
   "An organisation's hosts vs a product's production" with the same diagram, and add one dated
   line under AGENT-NATIVE-REVIEW.md §0 pointing here (the review stays as written).
2. Keep the products' decision (B) as it is: AGENT-NATIVE-REVIEW.md §7, AGENT-NATIVE.md "Beyond
   the dev host", anfs-3cvx 3 (Temporal or Hatchet, Solid Queue when no durable wait). Every
   reason for it holds (R3, R5 to R8, R10). Add one clarification where §1 is rewritten: a product
   company's ops host (records/ov6mkzcl1q-operations.md shape 4) is A.
3. File these for A, in this order (the first three first):
   1. bug, remote-agents: "A hub at default limits takes one device: each staging stream reserves 1 GiB of JetStream's 2 GiB"
   2. task, remote-agents: "The hub attests host: an event sourced from a device's stream is that device's, whatever it says"
   3. plan, agents: "anfs event ls in Go: a million lines in seconds, and -f --once without reading the month first"
   4. task, toolkit-api: "A write through RPC says who: the ui's viewer in each call, and in approval.given's actor" (after anfs-qu9s8)
   5. plan, operations: "anfsd's health out of band: bus status on a timer, the person told when a node's bus fails"
   6. plan, agents: "Backup and restore of a host's anfs state: the log, anfsd's records, the bus's users; a drill"
   7. plan, remote-agents: "The hub moves without re-joins: a join names the hub's role, and the hub on an always-on host"
   8. task, remote-agents: "Fleet version skew: a hub and a device one release apart, tested; an incompatible join refused"
   9. bug, agents: "The shipper drains a backlog at one scope's rate: batches taken fairly across scopes"
   10. plan, agents: "Event log retention: month files archived past a window, runs/ and anfsd's records pruned (F8)"
   11. task, remote-agents: "Layer publisher users scoped by space: cnfs publishes into cnfs's spaces only, never anfs-dev"
   12. plan, agents: "Audit: an off-host, append-only copy of each host's event log; a rewritten month file detected"
   13. plan, setup: "Signed releases: anfs upgrade verifies the tags of core and of the sources a fleet pulls"
4. Re-scope anfs-ceeb after anfs-u8krt: its leaf half (accounts per leaf, bcrypt passwords) is
   superseded by device accounts on nkeys; what stays is owner accounts, the shared `agents`
   account, TLS on the leaf listener and the tailnet's owner tags.
5. Land anfs-qu9s8 and anfs-i7wc before any device not the person's joins a hub: they close the
   two widest existing gaps (the ui's writes from the tailnet, runs as the person on the host).
