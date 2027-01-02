---
type: document
kind: research
created_at: "2026-12-26T09:47:44+08:00"
description: "Paperclip is a heavy, fast-moving peer that wants to be the system of record: adopt none of it, lift about a dozen mechanisms from its changelog, keep our ground (git records, whole machines, fenced runs) and say so in our positioning"
generated: {by: claude-code, at: "2026-12-26T09:43:56+08:00"}
---

# Research: Evaluate: Paperclip vs anfs (changelog, approach, audience, extensions): a peer, lift its mechanisms

For [anfs-y4jla](anfs-y4jla-evaluate-paperclip-vs-anfs-changelog.md).

Written 2026-12-26 by claude-code with the project-eval skill. Read only, nothing installed or
run: a scratch clone of `paperclipai/paperclip` (commits since 2025-01-01, head `6c29d0bb`,
2026-12-25), its README, ROADMAP.md, doc/GOAL.md, doc/DEPLOYMENT-MODES.md,
doc/plugins/PLUGIN_SPEC.md, LICENSE and **all 39 release notes in `releases/`** (v0.2.7 to
v2026.1221.0, 630 KB; read in full by five readers, one per span of releases, and merged here);
the site paperclip.ing (home, /about/, /vs/, /solutions/, /waitlist/, /product/open-source/);
`gsxdsm/awesome-paperclip` (README, CONTRIBUTING). `gh` had no login, so GitHub's releases API
was not read; the repo's `releases/` folder is the release notes (`server/` and `cli/`
CHANGELOG.md hold dependency bumps only). Our side: kernel `docs/concepts/` (glossary, spaces),
`docs/architecture/overview.md`, the kernel README, runtime's README (anfsd), `agm help
coordinator`, the anfs space's AGENTS.md, DELIVERABLE.md, AGENT-NATIVE.md, the website repo, the
marketing space (`ans`), and the items each row names (`dsm search`, `rg -L`). Baseline:
[records/op6dkcqdek-orchestrators-eval.md](op6dkcqdek-orchestrators-eval.md) (2026-10-04) and
[anfs-todoh](anfs-todoh-evaluate-firstmate-vs-anfs-incorporate.md) (FirstMate, 2026-12-24).

## 1. What Paperclip is today, and what changed since the baseline

- **What**: "the app people use to manage AI agents for work"; "Open-source orchestration for
  teams of AI agents"; "If OpenClaw is an *employee*, Paperclip is the *company*". A Node.js
  server and React UI over Postgres that runs *companies*: goals, an org chart of agents (a CEO
  agent delegates), tasks with atomic checkout, heartbeats, budgets, approvals, routines,
  connections, skills. "The control plane doesn't run agents. It orchestrates them" (GOAL.md).
- **Stack**: TypeScript (14,828 files), Express, React, Drizzle on Postgres (582 migrations,
  282 at the baseline; embedded Postgres for local use), a Rust runner, Node 24.11 or newer,
  `npx paperclipai onboard --yes`, a 4.8 GB image (baseline).
- **Licence**: MIT (LICENSE: "Copyright (c) 2025 Paperclip AI"): code may be copied with the
  notice. Behind it: Paperclip Labs, Inc. (/about/), "a small team", hiring engineers in the US;
  no founders, funding or investors named.
- **Business model**: none shown. Paperclip Cloud is "an invitation-only hosted beta, free
  during the beta" behind a one-field waitlist; the README leads with the waitlist. Cloud code
  paths (tenant JWTs, managed plugin images, Cloud sign-in) are in the open repo.
- **Telemetry**: "Anonymous usage telemetry is enabled by default" (opt-out with
  `DO_NOT_TRACK=1` or `PAPERCLIP_TELEMETRY_DISABLED=1`).
- **Maturity** (from the clone; GitHub's API not read, so stars are *unsure*): 36 CalVer
  releases from v2026.318.0 (2026-03-18) to v2026.1221.0 (2026-12-21), about weekly, each a few
  hundred commits ("292 commits on top of v2026.1214.0"); 6,393 commits in the last 90 days
  from 173 author addresses; 385 addresses since 2025; the top author about 64% of commits
  (bus factor still one person, as at the baseline). Agent-written churn is visible: model
  audits every few weeks, long qualification files, a 2,000-line plugin spec.
- **Since the baseline** (2026-10-04): the baseline's gaps were skills not projected into runs,
  the primary checkout used by default, the orphaned embedded postgres and telemetry on. Since:
  isolated per-task worktrees became the default (v2026.916.0), skill sources from project
  repos (v2026.1106.0), a managed install with rollback, Tailscale previews and SSH
  environments, chat and email connectors, record databases, plan approvals, an emergency stop,
  subscription-only billing. Telemetry is still on by default. It has grown from a task board
  into a full "Agentic OS" (its fourth pillar): connectors, SSO and RBAC, sandboxes, secrets.

## 2. The changelog

**Method.** Every line of the 39 release notes was read; a feature counts when it is a
mechanism we could use, declared as new or hidden in a "fix", "harden" or "under the hood" line.
308 rows came out: **adopt 41, adapt 158, already have 87, not for us 22**. A mechanism that
recurs (blocker wakes, usage limits, stall detection) appears once per span it was found in, so
its rows show it maturing; the top 10 merges them. Each "anfs today" was checked with `dsm
search` and `rg -L`; three readers' claims were corrected on checking (the daily ceiling
`ANFSD_DAILY_USD` exists; dsm already lints `after:` cycles; the LLM service is anfs-lj62).

**One caution for every run-level row**: anfsd is becoming the bus only (anfs-3x19l's
decision, 2026-12-24; anfs-0y7yr, draft): event runs, the run supervisor, the breaker and
`ANFSD_MAX_RUNS` leave anfsd, and the coordinator's own sessions do the work. A row that names
the breaker, `retries:` or `run.*` lands where runs go after anfs-0y7yr (agm and the
coordinator's harness adapter), not in anfsd.

### 2.1 The top 10

| # | Feature | Where (first, then later) | anfs today | Verdict | Why |
|---|---|---|---|---|---|
| 1 | **Usage limits are a wait, not a failure**: provider limit, capacity and auth errors classified; the work waits for the reset; one notice per account and window; headroom shown ("5h 78% · resets 15:40") | v2026.916.0; v2026.1012.0: "retries automatically after one and then two minutes"; v2026.1117.0: "Waiting for usage limit reset"; v2026.1202.0, 1207.0 | the breaker counts every failure alike (leaving with anfs-0y7yr); anfs-t1eky's contract plans `usage`; anfs-mwz3 notes plan windows | adapt | A subscription's limit is the real constraint on a coordinator; today a quota wall reads as `exit` |
| 2 | **Unblock wakes**: when an item's last blocker is done, its owner is woken, by a level-triggered reconcile that a reset cannot lose | v2026.414.0: "wakes the assignee when all blockers reach `done`"; v2026.707.0; v2026.831.0: "level-triggered and cycle-aware" | dsm `after:`, `list --unblocked`, `[lint: cycle]`; no event when an item becomes unblocked | adopt | `after:` already holds the graph; one event makes it drive work |
| 3 | **Spend caps by window, and an emergency stop with proof**: a rolling 24h/72h/7d cap on attempted runs and spend that opens an incident; STOP cancels all, verifies zero remain, persists | v2026.1221.0: "cap *attempted runs* over a rolling 24-hour"; "an **Emergency STOP** that verifies everything actually stopped" | `budget_usd` per run, `ANFSD_DAILY_USD` per machine, `rate:` per rule, `agm dispatch pause`, `agm session remove` one at a time; no per-space window, no single stop, no proof | adapt | "Spend guards" is our own pitch (anfs-aq89); a stop that prints what it stopped is what you want when a run misbehaves |
| 4 | **A plan gate**: a planning mode writes the plan, the person approves or asks for changes with a reason, the work resumes | v2026.512.0: "a `standard` / `planning` work mode"; v2026.1117.0: "proposed plan becomes the task's Plan document behind the confirmation gate" | dsm plans, `needs: person`, `dsm ask`; `anfsd.approvals` cover landing only (merge, install, push) | adapt | We do this by hand every day (an item's Plan, then the person's go); a typed gate catches wrong work before code |
| 5 | **Silence levels, never acting**: a session with no output for 5 or 15 minutes is flagged suspicious or critical; the detector that turned counts into review tasks was retired because "infrastructure failures could satisfy its rules and manufacture work" | v2026.427.0 watchdog; v2026.626.0 output inactivity; v2026.916.0 (retired); v2026.1012.0 (5/15 min); v2026.1117.0 (90 s) | a wall-clock `timeout:` (1 h) only | adapt | Early warning at no cost; their lesson (no heuristic creates work) is worth writing down |
| 6 | **Secrets around agents**: credentials an agent finds become inert *proposals* the person approves; a question asking the person for a password or token is refused; run output and events masked; agents never hold token values | v2026.817.0: "hand them into Paperclip as inert proposals"; v2026.1202.0: "forms asking for passwords, keys, tokens ... are refused"; v2026.1214.0: keys "go through a local proxy" | vsm, fnox, `anfs_mask` (anfs-atrus); run output unmasked (anfs-8qa9); anfs-c3tc (credentials by proxy, draft) | adopt (proposals, the ask lint); adapt (masking) | Agents meet tokens in logs and setup; give them a safe place to put one and never ask for one |
| 7 | **Answers delivered exactly once**: an answer or approval given during a run reaches the live session or the next wake, from a delivery ledger; a later comment expires a pending question; the answer continues the work it blocked | v2026.707.0: "expired once a later comment"; v2026.831.0: "a dedicated delivery ledger"; v2026.1202.0: "Your answer ... continues the task it blocked" | `dsm ask`, `dsm wait`, `question.answered` wakes the asker; anfs-hzhgq, anfs-1yo3j (drafts) | adapt | The person answers from the phone; the answer must never sit unread |
| 8 | **Harness preflight and a probed capability set**: effective = declared ∩ verified ∩ configured, fail closed; a harness tested in its environment (sign-in, model, version) on the cheapest model before work | v2026.512.0: "test-in-environment flow"; v2026.626.0: "configuration checks now test with a cheap model"; v2026.824.0: "intersection of declared, verified, and configured" | `agm help harnesses`, `agm doctor`; anfs-t1eky; anfs-6g8un Q4 (capabilities' shape, open) | adapt | Settles anfs-6g8un Q4's open shape; a run that fails 20 s in is a wasted wake |
| 9 | **An MCP face on the toolkit**: the API as MCP tools for outside assistants (Claude Desktop, Codex), as the signed-in person, with big results paged; a connection carries instructions for the agents that use it | v2026.414.0: "exposing the Paperclip API as an MCP tool server"; v2026.1012.0: "Connections carry instructions for agents"; awesome list: paperclip-mcp | `anfs rpc` with grants (anfs-smnb, anfs-rgori); `agm mcp`; Claude Desktop a named layer; no MCP server of ours | adapt | Our grants already say what a caller may do; an MCP face reaches every client without bash |
| 10 | **Extension sinks: chat and trackers**: notifications and approvals to Slack, Telegram, Discord; one conversation per task, outbound only on an explicit send; bidirectional GitHub Issues and Linear sync | v2026.916.0: "bind a Slack, Discord, Telegram... bot identity to one agent"; awesome list: seven of sixteen plugins | `anfs notify` and web push; anfs-qhu8q (chat, draft); anfs-941c (dsm export/import, draft) | adapt | What their community builds first; our `notify: person` has one sink |

**Runners-up** (each in the theme tables): shadow mode before a policy enforces (v2026.1023.0,
adopt); a done gate that waits for the verified merge (v2026.1202.0, adapt); the harness's own
cron and ScheduleWakeup denied so scheduling stays the platform's (v2026.1202.0, adopt); a
third-party skill approved by its content digest, and a diff before a skill update (v2026.1117.0,
v2026.1202.0, adopt); a per-item hold that wakes respect (v2026.427.0, v2026.1106.0, adopt);
skill tests in a sandbox (Skill Studio, v2026.720.0, adopt); a run page and a work timeline in
the ui (v0.3.0, v2026.707.0, adapt); cost events marked reported, estimated or unpriced
(v2026.1023.0, adapt); a fresh run told what the cut-off run did (v2026.1202.0, adopt).

**Not for us, and why** (the pattern): roles, hiring and agents hiring agents (roles retired,
anfs-5biq8); record databases, labels with compare-and-swap, company bundles and workspace
snapshots (git is the record, the transport and the compare-and-swap); memory providers as
connectors (memory stays in git); telemetry by default (anfs reports nothing home); account
pools that rotate subscriptions (provider terms); claimable queues across a pool of agents (one
standing position per space).

### 2.2 Every feature, by theme

Chronological within a theme (v0.2.7 first). Verdicts: adopt (take as is), adapt (take the
idea, reshaped), already have, not for us.

### agents (38)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Unattended agents skip permission prompts by default | v0.3.1: "Default `dangerouslySkipPermissions` for unattended agents" | Dispatch runs claude with `--permission-mode dontAsk` and a per-run `claude.json` allow-list; skip flags are refused in a rule's `args:` (kernel AGENTS.md "Dispatch") | already have | Ours is stricter: never prompts, never skips. |
| External harness adapters as plugins (npm or local dir, config schema, transcript parser, override a built-in) | v2026.414.0: "Third-party adapters can now be installed as npm packages" | Harness packages (extensions claude, opencode, pi, bosun, hermes); anfsd's harness table is compiled into anfs-io/runtime; anfs-t1eky (runs on any harness, declared) | already have | Planned in anfs-t1eky; watch that a new harness needs no anfsd rebuild. |
| Session continuity and stale-session detection across wakes; resume a failed run's session | v2026.403.0: "Timer and heartbeat wakes now preserve session continuity" | A run is a fresh task, never restarted; anfs-s148 T002 (session ids per item and purpose) and T004 (stop reasons decide resumption) → anfs-f03d | adapt | Captured in anfs-s148. Resume only for the same purpose, never the reviewer resuming the developer's session. |
| Planning mode per piece of work (`standard` / `planning`), carried into the agent's payload | v2026.512.0: "Issues now carry a `standard` / `planning` work mode" | none (an item's kind is plan/task, but a run is not told "plan only") | adapt | A rule or item mode telling the run to write the plan and `dsm ask`, no commits. Fits "discuss, then build". |
| Execution environments: local, SSH remote or sandbox providers per run, with leases | v2026.427.0: "Local, SSH-backed remote, and sandboxed execution targets" | anfs-i7wc (the sandbox is the boundary, draft); anfs-g5i69 (OpenShell vs pmm/pcm boxes); runs are local only | adapt | A rule's execution target (pcm box, pmm VM, a tsm host), leased. Belongs in anfs-i7wc. |
| Test a harness in its environment before giving it work (live auth/model probe) | v2026.512.0: "test-in-environment flow so operators can validate adapters" | `agm dispatch -n <event>` (a dry route match); route status `unavailable` when the harness is not on PATH | adapt | Add a probe that runs the fenced harness once (auth, model, sandbox), not just a PATH check. |
| A per-run managed harness home, e.g. Codex `auth.json` written per run | v2026.512.0: "writes an apikey-mode `auth.json` into the managed Codex home" | A per-run `claude.json` for claude; for opencode, "its global `~/.config/opencode` … has no switch: documented" | adapt | A per-run HOME/XDG_CONFIG for harnesses that have no isolation switch closes the opencode gap. |
| Follow-up comments interrupt or queue into a working agent | v2026.403.0: "New interrupt support for issue comments with queued comment" | Headless runs get stdin `/dev/null`; agm `__listen` window gathers wakes for interactive sessions only; anfs-s148 T003 (wake coalescing) | adapt | Events arriving for a working run fold into one follow-up run in the same job, instead of a parallel one. |
| Process-group tracking and reaping of orphaned child processes | v2026.427.0: "adapter child process groups so orphaned processes are reaped" | setsid groups, systemd units with `KillMode=control-group`, adoption at start, `orphaned` state | already have | Done in anfsd. |
| Child agents don't inherit the parent harness's internal environment | v0.3.1: "no longer inherit Claude Code's internal environment variables" | anfsd's environment allow-list; `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1` | already have | The allow-list covers it. |
| Agent role taxonomy, hiring templates, a "security" role, new-hire approval | v2026.427.0: "dedicated `security` agent role to the taxonomy" | Roles retired: one coordinator per space (anfs-5biq8) | not for us | Decided against roles. |
| Output-inactivity monitor: a run with no output for N minutes is classified, not just timed out | v2026.626.0: "codex_local adapter now monitors output inactivity"; 720: 30 min, raw output counts | Only the rule's timeout ends a run (`run.failed (timeout)`, kernel/AGENTS.md); no stall detection | adapt | Long silent runs waste budget until the hard timeout; a stall signal belongs in the run supervisor (or wherever runs go after anfs-0y7yr) |
| A refusal is its own outcome (`claude_refusal`), not a generic failure | v2026.626.0: "emits an errorCode of claude_refusal" | anfs-dxxz verdicts (fixed/already-fixed/not-a-bug/needs-decision); no refusal class | adopt | A refusal must go to the person, not to a redispatch or the breaker |
| Failures routed by cause: quota waits for the provider's reset, harness crash retriable, serial repeats throttled | v2026.720.0: "routed by failure cause, waits for provider quota resets"; 817: crashes "retriable infrastructure errors" | anfsd breaker counts exit/timeout/spawn/job alike (ANFSD_BREAKER); one redispatch on verify failure (anfs-dxxz); no quota handling | adapt | Quota or rate-limit failures should pause and resume, not trip the breaker or burn the one redispatch |
| Session hygiene: no session reuse across a model or harness change; UUID check before resume; self-heal a poisoned session | v2026.618.0: "no longer reuse a stale runtime sessionId across an adapter swap" | anfs-s148 T002 (session per item and purpose), T004 (stop reasons decide resumption), draft | adapt | Already planned; add the model-change and poisoned-session cases to T002/T004 |
| Ask work mode: a question answered by an agent without the full execution workflow (no job, no landing) | v2026.626.0: "Ask work mode ... question-and-answer tasks" | A route's run is read-only unless it has `tools:` (agm dispatch route ls); no ask kind that skips the job and landing | adapt | A cheap read-only route kind for "answer this" messages to a coordinator |
| Agents paused, terminated or invalid get no runs; a durable pause; assigning to a paused agent is refused | v2026.609.0: "invalid agents ... centrally prevented from receiving new assignments"; 626, 817 | `agm dispatch pause`, fails closed, `dispatch.pause` in the KV bucket (kernel/AGENTS.md) | already have | Same guarantee, at space level |
| Harness capability contract: effective = declared ∩ verified ∩ configured, fail-closed | v2026.824.0: "intersection of declared, verified, and configured" | Harness contract `agm help harnesses` (anfs-t1eky); `agm doctor` fails on missing/partial; no probed set | adapt | agm apply and anfsd would use only what a harness proved it supports, so a declared but broken hook would not silently drop out. |
| Harness sign-in from the product: setup-token through a pty, owner-bound session, one-time token delivery; Codex device login promoted only after readiness | v2026.824.0: "Sign in to Claude and Codex from inside Paperclip" | anfs-umsto (draft: harness.login.* events, ui sign-in); anfs-c3tc setup-token by proxy | adapt | Take the owner-bound session, one-time delivery and promote-after-probe pieces into anfs-umsto. |
| A missing or failed credential pauses the task and offers sign-in inline; the run continues after repair | v2026.916.0: "a missing account pauses the task"; v2026.1005.0 inline connection card | `run.auth-required` wake event (kernel AGENTS.md); anfs-umsto | adapt | Turn run.auth-required into an ask to the person with a ui sign-in, then re-queue the same run. |
| Quota/usage-limit and "model at capacity" classified, with automatic backoff (1 min, then 2) and reset times kept | v2026.1012.0: "retries automatically after one and then two minutes"; v2026.916.0, 1001.0 | anfsd breaker (`ANFSD_BREAKER`, 3 failures in a row, kernel AGENTS.md); no quota class | adopt | A quota wall should mean "wait until the reset", not count toward the breaker or exhaust retries. |
| Resume a headless run killed by a restart, in the same conversation, once the old process is proven gone (PID-reuse-proof) | v2026.1012.0: "resumes in the same conversation once the old process is proven gone" | anfsd run supervisor (anfs-0y7yr draft); herdr sessions; no resume | adapt | anfsd restarts would stop losing in-flight work; check pid + start time before adopting the old run. |
| Short default instructions: CEO manual cut from ~1,900 words to 20; planning skills to ~400 words; harness's stock prompt kept, context added | v2026.1012.0: "drop from roughly 1,900 words to 20" | `agm apply` instructions; anfs-1msga (what each harness gets, draft) | adapt | Measure what agm apply sends each harness and trim it; Paperclip found the long procedural manuals unnecessary. |
| Agent's own directory (AGENTS.md and supporting files) persists across tasks; concurrent runs merge only the files they changed | v2026.1005.0: "An agent's directory... persists across tasks and sessions" | Space AGENTS.md and docs in git; jobs merge ff-only; anfs-rcld0 context manager | already have | git plus agm job is this already. |
| Agents hire agents, inheriting runtime config from a closed allowlist; trust levels | v2026.1005.0: "governed `hire_agent` action"; v2026.916.0 | One coordinator per space (anfs-5biq8, roles retired) | not for us | We deliberately keep one standing position; subagents are the harness's business. |
| Harnesses run full-auto by default; the product's own approvals enforce authority | v2026.1001.0: "Execution harnesses now default to full auto" | Fenced headless runs (anfs-rbutu), grants from rpc grants, anfsd.approvals | already have | The same split: the fence and approvals govern, not the harness's prompts. |
| An agent's lifecycle has explicit states. Its harness configuration is checked before it is given work. | v2026.1023.0: "approved hires ... have their harness configuration verified before work"; v2026.1106.0 failed step named | agm.coordinator in space.yml, `agm apply`; no check before a wake | adapt | A pre-wake check that the harness is installed and signed in and the model exists. Better than a run that fails 20 s in. |
| Harness CLI version vs model: swap to a compatible model with a warning, or fail naming both versions | v2026.1023.0: "swapped for a compatible one with a visible warning" ; v2026.1202.0 | none (ppm pins harness packages; agm doesn't compare with the model) | adopt | Cheap check in agm before a headless run. A clear error instead of a failure on every turn. |
| The platform owns scheduling: the harness's built-in cron and ScheduleWakeup tools are denied | v2026.1202.0: "CronCreate ... ScheduleWakeup are denied" | agm.coordinator `disallowed_tools`; anfsd scheduled commands (anfs-qn379) | adopt | Hidden in-harness timers bypass the bus, the budget and the event log. Put them in the coordinator's default disallowed_tools. |
| A run waits for the harness's own background shell commands before it finalises | v2026.1202.0: "Claude runs wait for their own background commands" | none | adapt | A headless coordinator run that ends its turn with a background job loses that job's result. Needs a bounded wait in the run's end. |
| Fast acknowledgement: something visible within 3 s of a person's message while the run starts | v2026.1023.0: "short acknowledgement comment within three seconds" | none (`message.sent` wakes the coordinator silently) | adapt | No model needed: a "seen, starting" event that the ui and phone (remote-agents) show. |
| Guidance for agents: stop after a repeated rejected call; name the person and the page for steps only a person can do | v2026.1202.0: "a stop after a repeated rejected call" | AGENTS.md asking rules and tiers; no stop after repeats | adapt | Helps weaker harnesses (pi, opencode). Belongs in the coordinator's instructions from `agm apply`. |
| Agents report complaints and suggestions about their tooling outside the work thread | v2026.1023.0: "new complain and suggestion-box skills"; v2026.1106.0 Commentary tab | `agm message send --kind report`, the bug-fix skill, `agm interaction` | already have | Reports and interactions cover it, with the coordinator acting on them. |
| An agent reports its end state through explicit finish/block tools; it cannot PATCH its own status | v2026.1117.0: "Native agents report task status through `paperclip_finish`/`paperclip_block`" | A run's outcome is its exit plus its final answer (`run.completed`/`run.failed`, anfs-ahq1); progress comes from Dsm-Item trailers; no "blocked on X" outcome | adapt | Tells "waiting on the person" apart from "failed"; could map onto `agm message --to person` |
| A queued message is steered into the live turn after a 5 s cancel window; Steer and Interrupt stay available | v2026.1117.0: "steered into the live turn after a 5-second" | Interactive herdr sessions can be steered by hand; a headless anfsd run cannot be messaged mid-run; anfs-d7ph7's research notes `chat.queue(msg, steer)` | adapt | Lets the person correct a coordinator run without cancelling it and re-dispatching |
| Warm runners: the harness process stays resident for a 5 min idle window so follow-ups are quick | v2026.1117.0: "Local Codex and OpenCode Runner agents stay warm by default" | A run is one headless process per event (anfsd README); nothing is reused | not for us | Paperclip keeps Claude per-turn too; residency adds state anfsd would have to adopt and fence |
| The whole agent config as one versioned YAML document, with a change preview and stale-write rejection | v2026.1117.0: "edits the whole configuration ... as a versioned `paperclip/v1` Agent" | `agm.coordinator` in space.yml, kept in git; `agm apply -n` previews | already have | git gives versions and conflicts; `-n` gives the preview |
| A task waits with a notice, rather than failing, when the bundled harness version is incompatible | v2026.1214.0: "tasks wait with a clear notice, instead of failing" | Runs fail with `run.failed` reason `spawn`; harness adapters live in runtime `internal/harness` | adapt | A preflight version check that becomes `run.rejected` with a reason is cheaper than a failed run |

### orchestration (46)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Blockers with wake-on-resolved; blocker-aware scheduling | v2026.414.0: "wakes the assignee when all blockers reach `done`" | dsm `after:`, `list --unblocked`, graph (anfs-rbv2c); dsm emits no event when an item becomes unblocked | adapt | dsm emits `item.unblocked` (or `item.closed`) so `anfsd.routes` can wake the coordinator. |
| Cancel stale queued work when the graph changes (checked when a run is claimed) | v2026.427.0: "Queued heartbeats are gated at claim time and cancelled" | `stale:` (age) is checked again at start; no check that the trigger still holds | adapt | A `still:` guard at start: the item still open and not held → else `run.canceled reason=moot`. |
| Routines: scheduled or triggered recurring agent tasks with variables, coalescing, run-now | v2026.325.0: "Full routines engine with triggers, routine runs, coalescing" | anfsd runs scheduled commands (anfs-qn379, `meta.schedule`); agents wake on events only (the context-keeper pattern) | adapt | A schedule event (`schedule.due` per space) that a route wakes the coordinator on; revisions come free from git. |
| Pause, cancel and restore a whole subtree of work (durable holds) | v2026.427.0: "hold, cancel, or restore a whole issue subtree" | `agm dispatch pause` (the whole bus), a rule's `enabled: false`; nothing per item | adapt | A dsm hold on an item and its `after:` dependents that routes respect. |
| Monitor schedules and typed waits: wake the owner on a cadence or when an outside wait ends | v2026.512.0: "monitor schedule/state metadata so the control plane can wake" | `dsm wait` (answers only); anfs-s148 T007 (typed waits: a PR merged, CI passed, an item done) | adapt | Already in anfs-s148 T007; a `check_at` that anfsd turns into an event. |
| Stranded-work sweep: assigned but never run → dispatched; recovery doesn't nest | v2026.428.0: "dispatches assigned `todo` issues that have no prior heartbeat run" | Unhandled work (`agm message ls --kind=unhandled`, `agm redispatch`); one automatic redispatch, never a second | adapt | A scheduled nudge listing ready, unblocked items with no job and no run for the coordinator or person. Never an automatic start. |
| Successful-run handoff and explicit dispositions when a run ends without closure | v2026.512.0: "opens an explicit handoff with first-class system notices" | Run outcomes: `VERDICT:` line, `run.resolved`, inbox `decide` messages (anfs-dxxz) | already have | The outcomes table covers it. |
| Self-wake suppression; wake when work leaves the backlog | v0.3.0: "skip self-wake on own comments" | Dispatch's `loop` guard (the event's `actorrun` is a run of this rule) | already have | Done. |
| Retry now; scheduled retries cancelled when ownership changes | v2026.512.0: "a scheduled retry `retry-now` path is wired" | `retries: 0-2` after a failed exit; `agm redispatch` | already have | Done. |
| Recovery actions on the stalled task: owner, evidence, resolution (restored, blocked, cancelled, false positive) | v2026.513.0: "first-class recovery actions on the source issue" | anfs-dxxz outcomes and notices; unhandled work as messages | already have | Verdicts plus notices; add `false_positive` as a dismissal reason |
| Task watchdogs and monitors: checks attached to a task, shown with what it waits on | v2026.626.0: "attach automated checks to a task"; 720 monitors | anfs-s148 T007 typed waits (a PR merged, CI passed, item done), draft | adapt | Typed waits make this concrete |
| Resolved blockers wake dependants, with a reconciliation backstop | v2026.707.0: "Dependency wake reconciliation backstop"; 720 | dsm `after:`; no wake when an item goes done | adopt | An item.done event routed to the dependants' coordinator, plus a periodic sweep |
| Dependants wait until the job's work has landed (finalize gate) | v2026.529.0: "dependent issue wakes no longer fire before finalize lands" | agm job merge, approvals; not tied to after: | adapt | A dependant should wake on landed, not on done |
| Idempotent fan-out: an accepted plan decomposes once; repeated creates deduplicated | v2026.529.0: "Accepted plans decompose exactly once"; 720 | none for dsm create from runs; events exactly once by id | adapt | An idempotency key on `dsm create` from a run (run id + source) |
| Routines gated on recent activity; catch-ups coalesced; suppressed while paused | v2026.720.0: "Scheduled runs can be gated on external activity"; 609, 817 | anfsd scheduled commands (anfs-qn379: cxm gather --due, rsm); pause holds runs | adopt | Skip a scheduled run when nothing changed since the last one |
| Shared-workspace runs serialized with a configurable limit; queued runs interruptible | v2026.817.0: "serialized with bounded busy deferrals"; 720 interrupt | `agm.coordinator` concurrency and queue; `agm session remove` | already have | Same |
| Stale locks and orphan runs swept; startup reap before the timer | v2026.618.0: "orphan execution locks are cleared"; "startup reap" | anfsd adopts or fails records at start (land 04a log) | already have | Same |
| Approvals and answers given mid-run are queued as immutable responses; a click steers one into the live turn | v2026.1001.0: "Approvals and answers queue during active runs" | `agm session send` (herdr); anfs-1yo3j (waiting as a session state, draft) | adapt | An answer to a `dsm ask` during a run would reach the running session or the next wake, never get lost. |
| Durable delivery ledger for answers; messages sent while a run stops are delivered once after recovery | v2026.831.0: "Question answers are delivered durably through a dedicated delivery ledger"; v2026.916.0 | dsm qa.yml in git; anfs-hzhgq (discuss wakes the asker, draft) | adapt | `answer.given` would wake the asker exactly once, with a delivery record. |
| Blocker-resolved wakes are level-triggered and cycle-aware, so a reset can't strand a dependent | v2026.831.0: "blockers-resolved wakes are level-triggered and cycle-aware" | dsm items' `after:`; no wake when they clear | adopt | A reconcile that emits an event when all of an item's `after:` items are done, for anfsd.routes to wake on. |
| A mention no longer starts a run; only explicit assignment or a review request does | v2026.1005.0: "@-mentioning an agent no longer starts a run" | anfsd.routes wake only on typed events; `agm message --to` | already have | Confirms the typed-events design. |
| Retry budget per task from persisted state; exhaustion becomes a visible blocked state; a permanently rejected claim is cancelled, not crash-looped | v2026.1005.0: "escalated to a visible blocked state rather than skipped forever" | Breaker (whole machine); queue per coordinator; no per-subject budget | adapt | A per-subject retry budget, a poison run canceled with a reason, and the item marked needs: person. |
| Isolated per-task git worktrees as the fleet default | v2026.916.0: "use isolated per-task git worktrees" | `agm job` (worktrees, one branch) | already have | — |
| Workspace reaper with a cooldown (default 7 days) before a terminal worktree is collected; archived ones reopen in place | v2026.831.0: "a configurable cooldown before it collects"; v2026.824.0 reopen | `agm job remove [-f]`, by hand | adapt | Something like `agm job prune --older-than 7d` for merged jobs. |
| Routines with schedule and webhook triggers: one-time credentials, HMAC replay rejection, test deliveries, reachability warning (Serve vs Funnel) | v2026.1001.0: "Routines get safe webhooks"; v2026.824.0 HMAC replays | anfs-l0jgc (webhook sources, ready); anfs-rthj0 (schedules) | adapt | When anfsd gets webhook sources: HMAC with a timestamp window, a test delivery, and a tailscale serve-vs-funnel check. |
| One bounded scheduler coalesces and caps expensive git scans (once ~270 concurrent `git status`) | v2026.824.0: "~270 concurrent `git status` processes and starved health checks" | ui poller (anfs-7pdh3, review its robustness) | adopt | The ui and status commands should coalesce git scans and cap how many run at once. |
| A task delegated from a chat delivers its completion back to that chat | v2026.1005.0: "durably deliver their completion back to it" | `agm message` threads (anfs-1yo3j, draft); run.completed | adapt | A job started from a message would reply on that thread when it lands. |
| An agent schedules its own one-shot monitor and yields until it fires | v2026.1023.0: "schedule their own one-shot task monitor and yield" | anfsd scheduled commands (anfs-qn379) | adapt | `agm wake --at <time> <item>`, recorded as an event. Pairs with denying the harness's own cron. |
| A sweep makes sure no open task is left with nothing running, nothing pending and nobody's move | v2026.1202.0: "no open agent task is left with nothing running" | store upkeep chore (anfs-0kplf); ready queue (anfs-rbv2c) | adopt | Daily: an item with a job and a branch ahead of main, but no session and no open question, gets a notice. |
| Recovery is paced: person-started work first, at most 6 attempts per hour per task, a company-wide pause on repeated pre-start failures, outage backoff of 1/2/5 min | v2026.1202.0: "caps each task at six automatic attempts per hour" | breaker and pause (anfs-f03d; reshaped by anfs-0y7yr) | adapt | A per-item retry cap and backoff in the wake rules. The global breaker alone is too blunt. |
| Stop is sticky: no automatic continuation until resumed | v2026.1106.0: "Stop prevents automatic continuation until you resume" | `agm dispatch pause` (global only) | adopt | A hold per item or job that wake routes respect. |
| Concurrency enforced at claim time, even across two servers during a deploy | v2026.1202.0: "per-agent limit is now enforced in the claim itself" | agm.coordinator `concurrency`/`queue` (anfs-ahq1) | already have | Only the "X of Y" display is missing (see observability). |
| A workspace with unsaved work is kept behind an explicit repair decision, never deleted by cleanup | v2026.1023.0: "kept, with its files, behind an explicit repair decision"; v2026.1106.0 | `agm job remove` removes merged branches only (`-f` to force); guard against syncing away unpushed work (anfs-ox8c) | already have | Same principle. |
| Workspace compaction and expiry: ignored build output removed when done; unpushed work saved to a restore point and restored exactly on reopen | v2026.1106.0: "removes regenerable directories ... the repository's own `.gitignore` ignores" | `agm job remove`; nothing for compaction | adapt | `agm job prune` for done items: `git clean -X`, then park the branch under refs (e.g. `refs/anfs/parked/*`) before removing worktrees. |
| A run hands its task to a person without cancelling itself | v2026.1202.0: "hand its task to a person without cancelling itself" | `needs: person` on the item; `agm message --to person` | already have | Covered. |
| Done blockers release their dependents; cancelling a parent can cancel its subtasks | v2026.1202.0: "done blockers release their dependents" | `after:` and the derived ready queue (anfs-rbv2c) | already have | `after:` already does the release. Dropping children with a parent is a small extra. |
| Every subtask gets its own execution workspace; work moves between tasks through git | v2026.1117.0: "Every subtask gets its own execution workspace" | Each run in its own `agm job` (worktrees on one branch); "a foreign job fails" | already have | The same isolation |
| Versioned result schemas (`git-commit@1`, `test-report@1`, `finding@1`); done without a matching block is refused (422) | v2026.1207.0: "versioned JSON result schemas (built-ins `git-commit@1`, `pull-request@1`" | `run.completed` answer is free text cut to 1500 bytes; `land:` verify; RPC result schemas (anfs-73dj6) | adapt | A rule's `result:` schema turns a run's output into data the next step can check |
| An interrupted turn continues once in the same conversation after a crash or redeploy; restarts don't use up the recovery budget | v2026.1117.0: "a turn interrupted mid-flight continues once in the same" | A run survives an anfsd restart (`KillMode=process`, adoption); a dead one becomes `orphaned` and is never restarted unless `retries:` | adapt | Resume an orphaned run once with its session id (`--resume`) without counting it against `retries:` |
| A run whose connection is silent for 90 s is ended and recovered rather than shown "Working" forever | v2026.1117.0: "goes silent for 90 seconds is ended and recovered" | A wall-clock `timeout:` (default 1h, at most 12h); pid liveness checked every 10 s | adapt | A no-output timeout on stream-json catches a hung harness hours before the wall-clock timeout |
| A message sent during a pause is saved and delivered once when the pause lifts; messages sent during startup go into the first turn | v2026.1117.0: "sent while the agent or company is paused is saved and delivered" | JetStream keeps events; the `stale:` guard (24h) drops older events | adapt | A pause longer than `stale:` silently drops the wake-ups; the paused time should not count toward staleness |
| A task parks on a saved monitor ("Monitoring" status, Check now) and is woken when it fires | v2026.1117.0: "waiting only on a saved monitor shows a **Monitoring** status" | anfsd.routes wake on events; anfs-3cvx (survey, done) sketches a run that ends "awaiting" and resumes with `--resume`; not among anfsd's run states | adapt | An awaiting state that holds no process and waits for a condition is cheaper than polling runs |
| Blockers added mid-flight with cycles rejected; a parent is always woken when its children finish; a blocked task continues when its dependency is done | v2026.1207.0: "add or remove blockers mid-flight, rejecting cycles" (+v2026.1117.0) | dsm `after:` (FORMAT.md: [lint: cycle] exists); no wake when an item's `after` is satisfied | adapt | An event when an item's `after:` is satisfied, that wakes its dependants |
| Claimable task queues with timed leases (300 s, 3 attempts, then blocked; `409 claim_lost`); a managed pool auto-assigns | v2026.1207.0: "get a timed lease (300 seconds by default, 3 attempts" | One coordinator per space (anfs-5biq8); anfsd queue and concurrency; wsm leases retired (anfs-wro23) | not for us | One standing position per space; revisit only for multi-host workers |
| `key=value` labels with compare-and-swap (`409 label_conflict`) | v2026.1207.0: "`key=value` labels with compare-and-swap" | dsm frontmatter in git | not for us | git commits are the compare-and-swap |
| Stop every process a run started when it ends, `nohup`/`setsid` jobs included | v2026.1117.0: "stops every process ... including `nohup`/`setsid` jobs" | SIGTERM to the process group, SIGKILL 30 s later (anfs-ahq1); `setsid` escapes the group (cf. anfs-zx2g6, hc's group-only kill) | adapt | Also sweep processes carrying the run's `ANFS_RUN`, or use a cgroup, so nothing outlives a run |

### ui (11)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Run transcripts in the work thread: live output streamed, rendered, commands folded | v0.3.0: "Run detail pages stream output over WebSocket in real time" | `out.log` (stream-json) per run, `agm session ls --headless`; no ui run page found; anfs-d7ph7 (chat, deferred) | adapt | A ui run page tailing `out.log` as readable turns, linked from the item's page beside its Q&A. CLI first: `agm session show <run> --follow`. |
| Inbox: unread state, Mine view, mail-client keys (j/k, archive), grouping, mark all read | v2026.403.0: "New "Mine" inbox tab with mail-client keyboard shortcuts" | `agm message ls --to person`, `anfs inbox`, the ui's answer panel and inbox (anfs-nvjor); anfs-s148 T005 (read cursor) | adapt | A read cursor per reader and keyboard triage on the ui's messages page. |
| Structured interactions in the thread: suggested tasks, multi-question forms, confirm cards, idempotent | v2026.427.0: "suggested tasks, multi-question forms, and request-for-confirmation cards" | `dsm ask` (bool, select, multi, text), the answer panel, `dsm wait`, `question.answered` wakes the asker; anfs-hzhgq | adapt | Forms are done; lift "suggested tasks": the agent proposes follow-up items the person accepts in one click. |
| Watchable browser for agents: people follow along, take over, keep it after the run | v2026.1005.0: "people can follow along, take over the page" | anfs-3u87v and anfs-pi1lb (chrome-devtools-axi, headless Chrome) | adapt | A headless Chrome per job, viewable and controllable from the ui over the tailnet. |
| Agent Chat backed by real tasks and normal governance, not a separate chat store | v2026.916.0: "backed by real tasks and normal governance, not a parallel chat store" | herdr sessions, `agm message`, dsm items | already have | Same principle: conversations land in items and messages. |
| Per-message model and effort picker, limited to what each harness actually executes | v2026.1005.0: "a per-message model and effort picker" | `agm.coordinator.model`, per space | adapt | Add `--model`/`--effort` per dispatch or message, validated against the harness contract. |
| HTML and CSV attachments render in an opaque-origin sandbox (CSV as a table) | v2026.1023.0: "render in an opaque-origin sandbox with view-source and download" | ui Views::Markdown, mermaid, strict CSP; dsm research attachments | adapt | The ui would show an item's attachments: CSV as a table, HTML in a sandboxed iframe. |
| Agent- and system-created work hidden by default; "Mine" leaves out automation | v2026.1106.0: "hide agent- and system-created tasks by default" | `generated: {by:}` on items; the ui's Items list | adapt | Add a "made by" facet (person or agent) on the Items list. |
| MCP Apps host: tool results render as interactive widgets in chat | v2026.1202.0: "Paperclip is now an MCP Apps host" | none | not for us | anfs's ui calls the CLI. Widgets from outside servers don't fit. |
| Task chat shows what the agent did: its plan, inline `+N −M` diffs, tool rows with exit code and duration, subagent cards, "Changed in this turn" | v2026.1117.0: "Task chat shows what the agent actually did" | `agm session logs <run>` (raw); no ui rendering of a run's stream-json found | adapt | A ui run page rendered from stream-json makes headless runs reviewable |
| An Inbox gathering what needs you, with search, filters, history, decision cards and who owns each decision | v2026.1117.0: "an Inbox queue gathers what needs you" (+v2026.1221.0) | `agm message ls --to person`; dsm's "Waiting on you" view; `open?` | already have | Same idea |

### integrations (20)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Standalone MCP server over the control plane's API, including approval creation | v2026.414.0: "exposing the Paperclip API as an MCP tool server" | `anfs rpc` (the toolkit API with grants); `agm.mcp` configures harnesses' servers; no MCP server of the toolkit | adapt | An `anfs mcp` stdio server mapping rpc methods and grants to MCP tools, for clients without bash (Claude Desktop). |
| Webhook signing modes (HMAC, timing-safe compare) | v2026.414.0: "`github_hmac` and `none` webhook signing modes with timing-safe HMAC" | anfs-l0jgc (webhook sources as declared callbacks, ready) | adopt | Require HMAC verification on every webhook source from the start. |
| Plugin framework: lifecycle, namespaced DBs, managed agents/routines, UI slots, event bridge | v2026.318.0: "Full plugin system with runtime lifecycle management … domain event bridge" | Packages (ppm), each tool's ui plugin over RPC, the bus, `anfs_callback` | already have | Packages are our plugins. |
| Company import/export as a package (GitHub shorthand refs, preview) | v2026.325.0: "Full company portability with a file-browser UX" | Organisations as git sources (`.anfs`), spaces from `space.yml` | already have | Everything is already a git repo. |
| MCP tool gateway: one broker for every tool call, a per-agent access policy, smoke-tested installs | v2026.720.0: "named MCP gateway brokers every tool call" | `agm mcp ls`, `wsm mcp apply` hand servers out per space; no broker or policy | adapt | A space-level MCP allow-list per route fits grants; a broker is heavy |
| Env-driven model gateways and custom providers for every harness | v2026.618.0: "route through custom providers and gateways via environment" | anfs-lj62 (LLM service, draft) | adapt | Feeds anfs-lj62: each harness's base-URL key in agm's adapter |
| A newer external adapter overrides a built-in, which stays as the fallback | v2026.609.0: "hot-install over a built-in adapter type" | psm and ppm shadowing by source priority (`psm list --all`) | already have | Same layering |
| Chat connectors: one bot identity per agent, one external conversation per task, durable queues and receipts; board comments go out only when sent, reasoning never | v2026.916.0: "bind a Slack, Discord, Telegram... bot identity to one agent" | anfs-qhu8q (evaluate chat clients, draft) | adapt | Feed the mechanism into qhu8q: a conversation maps to an item, and outbound only on an explicit send. |
| Agent email inbox: inbound mail becomes assigned work; sends are explicit; internal comments can't leak out as mail | v2026.916.0: "incoming email becomes assigned work in a task" | anfs-3cypa (person layer: email, draft); `agm message` | adapt | Email as one more channel into agm message, with the same explicit-send rule. |
| A connection carries usage instructions delivered to every authorized agent turn | v2026.1012.0: "Connections carry instructions for agents" | `agm apply` MCP servers; no per-server instructions | adopt | An MCP entry in space.yml would carry `instructions:` that agm apply writes into each harness's instructions; a cheap win. |
| Outside assistants (Claude Code, Codex, any MCP client) connect over OAuth or device code as the signed-in person: tasks, comments, signed event webhooks | v2026.1012.0: "connect to Paperclip... and act as the signed-in user" | `anfs rpc` socket with grants (anfs-smnb, anfs-rgori); no MCP face | adapt | An MCP server over anfs RPC, holding the person's grants, would let Claude Desktop and other harnesses read items and file work. |
| Over-large tool catalogs reached through `search_api`/`call_api` meta-tools; big responses spooled to disk and read in pages | v2026.1005.0: "agents still reach those tools through search and call" | none | adapt | If RPC methods are exposed as MCP tools, two meta-tools would keep the contract small. |
| MCP aggregators (Zapier, Arcade, Composio) and upstream accounts in one catalog | v2026.1012.0: "discovers accounts already connected upstream in Composio, Arcade" | none | not for us | A SaaS catalog is not our layer. |
| Bring your own model gateway: a connection holds URL, protocol and credentials; the harness picks a compatible one | v2026.1023.0: "Bring your own model gateway"; v2026.1106.0 `ANTHROPIC_BASE_URL` honored | LLM service idea (anfs-lj62); agm harness env | adapt | An `endpoint:` key in agm.coordinator becomes the harness's base-URL env, with the key from vsm. It routes to a litellm per anfs-lj62. |
| Outside assistants work on records over MCP (edit, upload, configure), with a separately consented config scope | v2026.1023.0: "Assistants that can do more over MCP"; v2026.1202.0 always on | `anfs rpc` with grants (anfs-tz42, anfs-smnb); no MCP surface | adapt | An MCP adapter over the rpc methods and their grants. Claude Desktop is already a named layer. |
| Plugins register connector types, served by the plugin's worker with per-tool timeouts | v2026.1202.0: "Plugins can register connector types in the catalog" | a package ships commands, their rpc grants and a ui plugin | already have | A package is the plugin. |
| A review bot publishes a required status check with a passing score | v2026.1023.0: "publish a Paperclip Review check ... branch protection can require" | `merge: person`; forge tool (anfs-4tfzx); code-review skill | adapt | Later: a review verdict posted as a commit status through the forge tool, so merge can require it. |
| Durable long tool calls (MCP Tasks) that survive restarts and never start twice | v2026.1202.0: "a long provider tool call becomes a durable task" | agm job plus JetStream for work; nothing for single tool calls | not for us | Not needed now. kiv for when tools run long through MCP. |
| Adding a custom MCP server probes it read-only; a never-authorized server reports `oauth_challenge`; the callback URL can be pasted when the redirect can't reach the server | v2026.1214.0: "probes it read-only in the background to fill" (+v2026.1221.0) | `agm mcp ls`, `wsm mcp apply`; no probe | adapt | An `agm mcp check` that lists tools and reports auth state catches broken servers before a run does |
| Headless `pc` CLI, slash-path channels created on first write, a board event stream (SSE) | v2026.1207.0: "Headless channels, task queues, and the `pc` CLI" | CLI-first tools; NATS subjects; `agm message`; the ui's event stream | already have | anfs was built this way from the start |

### memory-context (10)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| An LLM wiki as a plugin | v2026.512.0: "`@paperclip/plugin-llm-wiki` package now ships" | cxm (CONTEXT.md gathered from records, no AI); dsm documents | already have | cxm and dsm cover it; Paperclip gives no detail worth lifting. |
| Every run carries a deterministic manifest of the skill library; a skill that fails to materialize is shown with its cause | v2026.831.0: "every agent run carries a deterministic manifest" | psm syncs skills to every harness; `psm skill list` status; `agm doctor` fails on missing | already have | — |
| Turn a completed task's learnings into a skill, validated and governed by skill policy | v2026.1001.0: "turns a completed task's learnings into a company skill" | none found | adapt | At the end of a job the coordinator could propose a skill change as its own job branch, merged under approvals. |
| Agents update skills with a version check and an idempotency key, recorded in history and audit | v2026.1012.0: "`update_skill` tool... with version checking and safe retries" | Skills in git, edited on a job branch | already have | git gives the versioning and the audit trail. |
| Skills synced from GitHub repos as installed snapshots; a failed refresh keeps the last good version | v2026.1005.0: "a failed refresh leaves the last good version in place" | psm install by address (`owner/repo:name`), sources | already have | Worth confirming that a failed `psm update` leaves the last good link in place. |
| Memory providers (Mem0, Zep, Honcho, ...) as connectors | v2026.1005.0: "five experimental memory providers" | dsm and docs in git; cxm | not for us | Memory stays in git. |
| A large tool result comes back as a bounded reference plus a read tool | v2026.1106.0: "return a bounded reference and a `read_tool_result` tool" | agm message's 64 KiB cap; nothing for rpc output | adopt | For rpc and tool output to agents: past N KB, write a file and return its path and size. |
| A fresh run after an interruption is told what the cut-off run already did | v2026.1202.0: "that run is told what the cut-off run already did" | the job's worktrees persist; the wake prompt has no briefing | adopt | Add the previous run's outcome, its transcript tail and the job's git log to the wake. |
| The context window in use ("10% of 258k"), tokens, cached input and compactions per task, with a Compact now action between runs | v2026.1117.0: "the assignee's context window (\"10% of 258k\")" | run.* events carry tokens and `cost_usd`; agm hooks reprint the brief on compact (anfs-604g); context share not shown | adapt | Context fill tells you when a long-lived coordinator session needs compacting |
| Oversized tool results are paged; long continuation histories are bounded and readable in pages | v2026.1221.0: "long continuation histories are bounded, with the full context" | `run.completed` cuts the answer to 1500 bytes; the full `out.log` is in the run dir (`agm session logs`) | already have | The full log is kept; the event stays small |

### cost (22)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Per-issue cost rollups; token/runtime totals in the inbox; cost per user | v2026.512.0: "per-issue cost summaries surface rolled-up token/runtime spend" | `cost_usd` per run, summed per trigger event; `ANFSD_DAILY_USD` per machine; no rollup by item or space | adapt | Sum run spend by item (Dsm-Item / job) and by space; show it on the item page and in `agm session ls --headless`. |
| Budget hard stops; budget-paused agents need a deliberate resume | v2026.428.0: "Budget-paused agents are surfaced clearly and intentionally require" | Budget per event (`budget_usd`), machine daily ceiling, breaker → `dispatch.pause` (anfs-f03d) | adapt | Add a per-space monthly budget beside per-event and machine-daily. Its pause should be resumed explicitly, never cleared by a completed run. |
| Cheaper model profiles for low-stakes runs (recovery follow-ups) | v2026.512.0: "select cheaper model profiles for low-stakes work" | A rule's `model:` over `agm.coordinator`'s | already have | Per-rule model covers it; an automatic redispatch could take a cheaper `model:`, but that is minor. |
| No redundant tokens on heartbeats; bounded run payloads | v2026.318.0: "Heartbeat cycles now skip redundant token usage" | Runs start on events only (no polling heartbeats); `summary` capped at 1500 bytes | already have | Event-driven by design. |
| Per-wake preflight budget cap | v2026.626.0: "Heartbeats now respect preflight budget caps" | Budget per event, daily ceiling ANFSD_DAILY_USD, `--max-budget-usd` = what is left (anfs-f03d, kernel/AGENTS.md) | already have | Ours is stricter (per event plus the daily window) |
| Config checks run on a cheap model; the cheap profile needs an explicit opt-in | v2026.626.0: "Agent configuration checks now test with a cheap model"; 817: cheap opt-in | `anfs bus test` checks notification only; no harness or model smoke check | adopt | An `agm harness check` that proves a harness and coordinator config with the cheapest model before real runs |
| Cheap status-only runs fenced from deliverable mutations | v2026.525.0: "Cheap recovery model is fenced off from real work" | none (tools/disallowed_tools per route) | adapt | If cheap triage runs arrive, give them a read-only grant set by kind, not by convention |
| Cache-adjusted provider cost; unpriced CLI usage still recorded | v2026.817.0: "Cache-adjusted run cost"; 720: "unpriced CLI usage is recorded" | claude `total_cost_usd` (already cache-adjusted); no figure: charged the whole allowance, `cost_estimated` | already have | Covered for claude; check other harnesses' figures when anfs-t1eky lands |
| Execution contract injected once per fresh session; redundant re-wakes throttled | v2026.720.0: "execution contract is injected once per fresh heartbeat" | `agm.coordinator` `wake: [TYPE]`, `window: 5s` coalescing; `agm apply` instructions | already have | Wake window plus instructions through the harness |
| Check current provider usage limits for each AI account (Claude, Codex, Grok, OpenRouter) | v2026.1012.0: "\"Check usage\" action that reads current provider limits" | Harness contract gains `usage` (anfs-t1eky); `budget_usd`; bosun `/usage` | adopt | Something like `agm harness usage` would tell dispatch and the person how much subscription headroom is left before a run. |
| Pools that rotate new tasks across saved AI accounts, each task pinned to one | v2026.1012.0: "connection pools rotate new tasks across saved AI accounts" | none | not for us | One person's subscriptions; rotating accounts invites provider ToS trouble. |
| One model-selection path; cheaper "recovery" model profiles removed | v2026.916.0: "Cheap model profiles are removed" | `agm.coordinator.model`, one per space | already have | This confirms our single model setting; don't add a second mode. |
| Every cost event marked reported, estimated or unpriced, never a silent zero; reports count unpriced events | v2026.1023.0: "marked reported, estimated, or unpriced instead of silently zero"; v2026.1202.0 `unpricedEventCount` | run.* events carry `cost_usd` (anfs-f03d); CloudEvents profile (anfs-orrt) | adapt | Add a `cost_source` to the run event's data. Non-claude harnesses report nothing today. |
| A budget treats unpriced usage as at its limit (block by default, allow by choice) | v2026.1023.0: "unpriced-usage setting that defaults to block" | `budget_usd` per run and the daily ceiling (anfs-f03d) | adapt | Otherwise an unpriced harness gets around the ceiling. |
| Subscription fees shown once beside API spend; the real price can be entered | v2026.1023.0: "monthly fee once beside API spend" | none (a claude subscription run's `cost_usd` is notional) | adapt | Low priority. Makes "what did the agents cost" honest in rsm and the ui. |
| Usage limits: wait until the reset time and retry; quota exhaustion waits for a person | v2026.1202.0: "a limit with a calendar reset time waits until then" | breaker and pause flag (anfs-f03d) | adopt | Treat a rate limit as a scheduled re-wake, not as a failure that trips the breaker. |
| A small "decision model" for typed yes/no or classify calls, with its own budget and history | v2026.1023.0: "small typed model decisions, with ... budget reservations" | anfs-lj62 (LLM service idea) | adapt | Fold into anfs-lj62. Triage and classification without a full harness run. |
| A cap on attempted runs over a rolling 24h/72h/7d window that survives restarts; a hit cap opens a budget incident | v2026.1221.0: "cap *attempted runs* over a rolling 24-hour" | anfsd `rate:` (20/h per rule), `budget_usd` per run, the machine's daily ceiling `ANFSD_DAILY_USD` (20; counts residents only after anfs-0y7yr); no per-space window | adapt | A space-level rolling cap on runs and `cost_usd` from run.* events, with a message to the person when hit |
| Show the usage-limit window ("5h 78% · resets 15:40"); a limited agent waits for the reset instead of burning retries | v2026.1117.0: "waits as \"Waiting for usage limit reset\"" | anfs-mwz3 (Orca eval, draft) notes plan-usage windows from Claude Code's status line; anfsd has no hold that knows about limits | adapt | Subscription limits are the real constraint on a coordinator; a run that fails on them is wasted |
| Repeated provider-limit failures collapse into one card per account and reset window; a limit pauses only that account | v2026.1207.0: "Repeated provider-limit failures collapse into one card per account" | Notifications are capped at one a minute per space (anfsd README); no grouping by account | adapt | Folds into the usage-limit hold: one notice, not one per failed run |
| Billing policy "subscription-only": metered API-key connections are refused at bind and at admission | v2026.1221.0: "AI billing policy ... subscription-only" | The run env passes `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` (kernel AGENTS.md 02d); no policy | adapt | A one-line `agm.coordinator` setting that drops the API key from the allow-list; prevents surprise metered spend |
| A missing usage receipt never freezes work: usage is settled from the rate card or recorded as unpriced; unknown model versions are priced at the family's highest rate | v2026.1117.0: "One missing usage receipt no longer freezes a company" (+v2026.1214.0, v2026.1221.0 pricing) | `cost_usd` only from claude's stream-json result (anfs-t1eky); other harnesses carry no cost | adapt | Mark runs "unpriced" explicitly and price conservatively, so a spend cap stays sound across harnesses |

### security (37)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Redaction in run transcripts: secrets by provenance, Bearer tokens, home paths, identities | v0.3.1: "redact home paths and user identities" | `anfs_mask` / `anfs_run_masked` (anfs-atrus); runs get no secrets except claude's credential; `out.log` and `summary` are unmasked | adapt | Mask the credential, `$HOME` and tokens in `out.log`, `summary` and notifications before they reach the bus. |
| Secret vaults with remote import, usage tracking of bindings, access events, rotation guards | v2026.512.0: "binding usage tracking, access events, and rotation guards" | vsm (1Password, Bitwarden plugins), fnox, varlock; no access events, no "who uses this key" | adapt | `secret.accessed` events and a `vsm secret where <key>` (spaces/containers bound) before a rotate. |
| Scoped callback bridge from sandboxes to the host, env sanitised at the boundary | v2026.512.0: "scoped callback bridge … env sanitization at the boundary" | The run's own spool (`ANFS_EVENT_SPOOL`); `anfs rpc` socket with grants for containers (anfs-smnb); rpc denied to runs | already have | Spool plus grants is our bridge. |
| Run-bound secret access: an agent fetches granted secrets on demand, each read audited, no-store | v2026.722.0: "fetch the secrets they've been granted on demand" | Env allow-list fence; anfs-c3tc (credentials by proxy, draft) | adapt | An audited `vsm get` grant per route, beside the proxy |
| Secret proposals: credentials found by an agent stay inert until a human approves | v2026.817.0: "hand them into Paperclip as inert proposals" | none | adopt | Agents meet tokens in logs and setup; give them a safe place to put them |
| Per-person secrets, checked before dispatch against the responsible person | v2026.707.0: "User-specific runtime secrets"; "responsible-user run attribution" | vsm and fnox per machine; hrm seats anfs-ox8dn (draft) | adapt | Needed once a space has several people (hrm) |
| Task-scoped egress grants as narrow network policies | v2026.817.0: "issue-scoped egress grants ... network policies" | Claude runs without network; anfs-i7wc (sandbox, draft); anfs-g5i69 (OpenShell, draft) | adapt | Per-route egress (github.com, registries) in anfs-i7wc's box |
| Sandboxed harness home synced from an allow-list; never the host's login | v2026.722.0: "stages an explicit allowlist when syncing CODEX_HOME"; 626 | anfs-c3tc (placeholders, host injects), draft | adapt | Same threat; allow-list the harness home into pmm/pcm boxes |
| Log redaction of passwords, tokens, cookies | v2026.618.0: "HTTP error log lines now redact passwords and tokens"; 722 cookies | varlock redacts service stdout (`--no-redact-stdout`, anfs-x603); anfs-8qa9: run output not redacted | adapt | Redact run output and reports with varlock's secret list |
| Secret precedence agent < project < routine, with revisions | v2026.525.0: "agent < project < routine precedence" | layers.sh layered settings with provenance (anfs-5pzvj) | already have | Same layering |
| Cross-tenant 404 instead of 403 (no existence oracle) | v2026.720.0: "returns 404 instead of 403" | ctm (tenants, draft) | not for us | Only in multi-tenant surfaces; note it for ctm's console |
| Credentials belong to the responsible person; with several people steering one agent, git/gh use the requester's identity and never fall back to a teammate's | v2026.916.0: "resolve to the responsible person's credentials... no fallback" | anfs-bjxsp (automation never acts as the person); hrm seats (anfs-ox8dn); anfs-zzmqe (second human) | adapt | Once a second human joins, a run records who asked and uses their identity or the org app's, never another person's. |
| One redacting presenter on every response that serializes an agent: no plaintext env values, even to the agent itself | v2026.916.0: "Agent APIs no longer return plaintext credentials" | `anfs_mask` (anfs-atrus); anfs-8qa9 notes output is not redacted | adapt | Route RPC read methods through anfs_mask, with a test that no rpc returns a secret value. |
| Read-only secrets catalog: names to ids, no values, for agents wiring env bindings | v2026.824.0: "maps secret names to ids... no values" | vsm secret (anfs-wlms), fnox names; no names-only grant found | adapt | A names-only rpc read grant would let a run wire secrets without being able to read them. |
| Agent thought text kept out of automatic comments: final output only, and no setting can bypass it | v2026.831.0: "Agent thought text stays out of automatic issue comments" | Reports and run events; anfs-8qa9 (run output not redacted) | adopt | Whatever a run posts (report, message, item note) should be its final output only, masked. |
| Bad credentials return 401 instead of falling back to anonymous; grants with unknown selectors deny | v2026.831.0: "rejected instead of downgraded"; v2026.1012.0 grants enforced as written | anfsd fails closed (agm README); grants derived from rpc grants | already have | Worth a regression test that an unknown grant selector denies. |
| Per-run tokens with a TTL; a gateway rejects run tokens from any agent but their owner | v2026.1012.0: "reject run tokens from any agent other than their owner" | rpc token (anfs-rgori), grants per command | adapt | A run's rpc token would be bound to its run id and expire with it. |
| `X-Forwarded-Host` honored only from a trusted proxy | v2026.916.0: "only honored from a trusted proxy" | ui behind tsm serve with Tailscale identity (anfs-3u87v, draft) | adopt | The ui should trust Tailscale identity headers only from loopback (tsm serve), never from a direct client. |
| Plugin catalogs: identities, confined paths, versions and bundle hashes validated before any code is imported; rollback | v2026.1001.0: "bundle hashes are validated before importing code" | ppm/psm install from git sources; anfs-bj4pp (signing, provenance, draft) | adapt | psm/ppm would pin to a commit and verify it before linking, with rollback to the previous pin. |
| A local agent process does not inherit the operator's authority on the local API (process-tree check) | v2026.1202.0: "from an agent run's process tree it is treated as unauthenticated" | `anfs rpc` socket with grants (anfs-smnb); a ui write says who (anfs-dwzba) | adopt | rpc and ui writes from inside a fenced run should carry the run's grants, never the person's. |
| Agents never receive token values; the responsible person reveals a token once | v2026.1202.0: "the token's responsible person reveals it once" | credentials by proxy, placeholders (anfs-c3tc); vsm | adapt | Fits anfs-c3tc: agents hold placeholders and the host injects. |
| Refuse to start agents when a host-wide credential variable would authenticate all of them | v2026.1202.0: "refuses to start ACPX agents when an `ACPX_AUTH_*` variable is set" | the run's env allow-list (anfsd's fence) | already have | The allow-list keeps host credentials out. |
| Secret values masked in live logs, transcripts and events; no bearer tokens in argv | v2026.1202.0: "masked in live logs, excerpts, adapter events"; "no longer passed in process arguments" | anfs_mask (anfs-atrus); a secret in anfs.log's start line (anfs-djhbn) | adapt | Apply anfs_mask to run transcripts and run.* events. Add a tool check rule: no secret in argv. |
| A question that asks the person for a password, key, token or one-time code is refused; open questions expire | v2026.1202.0: "forms asking for passwords, keys, tokens ... are refused" | dsm ask / qa.yml; vsm for secrets | adopt | `dsm ask` and `agm message` lint the question and point to `vsm` instead. |
| Prompt-injection screening of tool results by a small classifier; outside context marked untrusted | v2026.1106.0: "classify tool results before they reach an agent"; v2026.1202.0 | none; security architecture (anfs-ca45b) | adapt | Mark outside events (GlitchTip, webhooks, other organisations) as untrusted in the wake prompt now; add the classifier later through anfs-lj62. |
| Agents cannot create unauthenticated webhooks (bearer or HMAC only) | v2026.1202.0: "sets `signingMode: \"none\"` returns `403`" | declared webhook sources (anfs-l0jgc) | adopt | A webhook source in a rule must declare its auth. An agent may not declare none. |
| A persistent per-agent keypair, encrypted at rest, handed to managed processes | v2026.1023.0: "Every agent gets a persistent Ed25519 keypair" | hrm identities (anfs-ox8dn); dvm keys (anfs-m5qb3); no key per coordinator | adapt | A coordinator signing key per space in vsm would sign its commits and events. |
| Per-organisation workload identity (an OIDC issuer) mints short-lived cloud credentials | v2026.1202.0: "per-company workload identity issuer" | an app per organisation and trusted publishing (anfs-bjxsp); OpenBao (anfs-avta) | adapt | Use OpenBao's JWT/identity tokens for cim/tofu runs instead of long-lived keys. |
| Delete the data read through a connection, including copies in run logs | v2026.1202.0: "Also delete data read through this connection" | none (implode removes everything) | not for us | kiv until client data arrives (anfs-rrwzu). |
| Provider keys stay out of the agent's processes: a local proxy, temporary local credentials, server-side tools that hold the key and bill the agent's budget | v2026.1214.0: "the keys go through a local proxy and stay" (+v2026.1117.0) | anfs-c3tc (plan, draft): a credential proxy for VMs; host runs still get `ANTHROPIC_API_KEY` in their env (kernel AGENTS.md 02d) | adopt | Confirms anfs-c3tc; extend it to host-side anfsd runs, not only VMs |
| Redaction: credential headers, URL query strings and setup fields in logs and telemetry; redaction in linear time; token-shaped env names rejected; task titles checked for secrets on write | v2026.1221.0: "Credential headers and URL query strings are redacted from logs" (+v2026.1117.0, v2026.1207.0, v2026.1214.0) | Only the ui's bus client redacts NATS credentials (ui lib/anfs/bus.rb); no redaction of run logs or events found | adapt | Events and run logs are shipped to the bus; a redaction pass at the shipper, plus a secret lint in `dsm validate` |
| Agent-written comments and documents are tagged with the writer's source trust; low-trust content is quarantined | v2026.1214.0: "tagged with the writer's source trust on every write" | anfs-y3c91 (draft) notes the coordinator reads webhooks, reports and messages, a prompt-injection path; no trust tagging | adapt | A trust/source field on events; a run woken by external content gets narrower grants |
| Agent identity: `strict_agent_keys` rejects `--as <name>` impersonation; agent keys expire; board API keys are scoped | v2026.1207.0: "rejects `--as <name>` profiles with `403 agent_key_required`" | `ANFS_ACTOR` comes from the environment (kernel AGENTS.md "Who"); anfsd sets it, but a run can change it | adapt | anfsd should stamp the actor on a run's spooled events rather than trust the env |
| Least-privilege reads: agents see only their own commentary unless granted; `agents:read` is redacted; an agent acting in a person's chat never carries the person's authority | v2026.1117.0: "agents read only their own commentary unless granted" (+v2026.1207.0) | Grants derived from commands' RPC grants; the three tiers | already have | The RPC-grant model already scopes reads and writes |
| Links from agent content open only for http(s) or same-origin URLs | v2026.1207.0: "open only for http(s) or same-origin URLs" | The ui renders item Markdown; no scheme filter found | adopt | A cheap guard against `javascript:` and other odd links in agent-written items |
| Local AI endpoints may use plain HTTP only on loopback and private networks; public hosts, `0.0.0.0` and link-local metadata are refused | v2026.1221.0: "link-local metadata ranges are still refused" | anfs-lj62 (idea, draft): an LLM service for apps and agents | adopt | Put this SSRF rule into anfs-lj62's design from the start |
| Child processes no longer inherit the server's environment; only named variables pass | v2026.1117.0: "`pi_local` processes no longer inherit the server's `PAPERCLIP_*`" | The run environment is an allow-list (kernel AGENTS.md 02d) | already have | Same rule |

### deployment (27)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Compressed backups with tiered daily/weekly/monthly retention; on-demand backup | v2026.414.0: "Gzip-compressed backups with tiered daily/weekly/monthly retention" | anfs-mxs1l (backup and restore of a host's anfs state, draft); anfs-k85i (postgres backups) | adopt | Put the retention tiers and an on-demand `backup now` into anfs-mxs1l's design. |
| Release flow with provenance; verify the registry state before promoting a build | v2026.512.0: "verifies registry state and dist-tag placement before promoting builds" | vrm; `pins.yml` sha256 sums for anfsd's release; anfs-lje1i (edge and stable) | adapt | Add build attestations to runtime's assets, and a post-publish check that the pinned sums match what was published. |
| Environment variables per project, inherited by its runs | v2026.414.0: "Projects can now define environment variables that are inherited" | The run environment is an allow-list; `anfsd.access` for paths; a per-space `network:` list is "later work" | adapt | A space's declared non-secret run env (secrets by vsm name only), passed through the allow-list. |
| Release channels canary → nightly → beta → stable; nightly only after smoke on the exact published artifact; 3-day beta soak | v2026.817.0: "canary → nightly → beta → stable" | anfs-lje1i (edge and stable, draft), anfs-eg9ko (channels and pins, draft), anfs-ov2uo (release gate, draft) | adapt | Lift "smoke the exact artifact" and "soak before stable" into vrm's cycle |
| Managed install: side-by-side updates, pre-update backup, retained rollback, `doctor`, `service` | v2026.817.0: "side-by-side updates with pre-update backups and retained rollback" | anfs upgrade (anfs-x3638, draft), machine lock anfs-unabz (ready), backup anfs-mxs1l (draft), anfs implode | adapt | Rollback state per upgrade fits anfs-unabz's lock; a `doctor` is missing |
| One version everywhere, with the build commit (`--version`, ui, `/health` agree; source installs from git) | v2026.817.0: "--version, the UI, and /health finally agree"; 707, 720 | `--version` reads package.yml (kernel/AGENTS.md); no commit SHA for an unreleased clone | adopt | Sources run from clones, so `version+sha` (dirty flag) is what a report needs |
| Fail loudly on an invalid config file | v2026.722.0: "invalid config file now surfaces a clear error" | wsm validate; anfsd says invalid rules and does not load them | already have | Same |
| Whole-company export/import bundle with content-addressed, verified blobs | v2026.817.0: "content-addressed sha256 blobs verified before a single row" | Everything is git sources; implode and reinstall | not for us | Git already is the portable, verified bundle |
| Release lanes canary → nightly → beta → stable; a `channels` command shows each lane's version and which one you follow | v2026.824.0: "the new command shows every release lane" | anfs-eg9ko (channels, pins, draft); anfs-lje1i (edge and stable) | adapt | Lift the read-only "lane → version → followed" view into anfs-eg9ko. |
| Job services previewed over Tailscale HTTPS through a least-privilege broker: peer credentials, fixed port range, protected-port denies, append-only audit | v2026.824.0: "HTTPS previews for managed runtimes, over Tailscale" | `tsm serve apply` from serve.yml (anfs-1gpkt, anfs-aac8u); none per job | adapt | A job's ui/app could be reachable from the phone via tsm serve, mapped and audited, with a port range per job. |
| Shared port registry with lease heartbeats; a cloned worktree quarantines copied services | v2026.831.0: "A shared port registry with lease heartbeats" | `PORT_BASE` 2222 + 100 × n per job (anfs-rshe) | already have | Deterministic per-job ports already avoid collisions. |
| `test-drive`: a foreground, isolated instance with its own data directory | v2026.916.0: "boots an isolated instance with its own data directory" | Temp-HOME test convention (anfs-lp0r); pmm VMs; anfs implode | adapt | An `anfs try` in a temp HOME (or a pmm VM) would let a newcomer try anfs without touching the machine. |
| Crash-safe OS file locks, released by the kernel on crash, replace lock directories | v2026.1012.0: "OS-backed SQLite file locks... released by the kernel" | none found (`rg flock` empty) | adapt | Shell tools that lock should use kernel locks (flock on Linux; macOS needs a substitute, e.g. perl or a SQLite lock). |
| tini as PID 1 in the image, with a CI probe that zombies are reaped | v2026.831.0: "`tini` is PID 1 in the server image" | pcm containers; nothing checks init | adapt | A `pcm validate` rule or a default `init: true` for long-running services. |
| Chunked, resumable company export/import (32 MB parts, run ledger) | v2026.824.0: "Chunked, resumable company imports" | Organisations are git sources | not for us | git is our transport. |
| Wake on committed writes and known deadlines; no database polling | v2026.1023.0: "wake from committed writes and known deadlines"; v2026.1106.0 | anfsd on NATS JetStream; anfs-qn379 schedules; the ui poller polls every 300 s (anfs-7pdh3) | already have | The bus is this. Only the ui poller still polls. |
| Rolling replace: the new server takes new runs while the old one drains. A deploy does not count as a run failure. | v2026.1202.0: "replacement server takes new run starts while the old one drains" | fleet upgrades (anfs-ewjz8); the breaker counts every failure | adapt | When anfsd or agm is upgraded, its runs should end as "interrupted" and not trip the breaker. |
| A liveness check that touches nothing; a slow start names its slow step | v2026.1106.0: "anonymous GET /api/liveness ... without touching the database" | anfsd health out of band (anfs-fa11x) | adopt | Small. Keeps "is it up" apart from "is NATS healthy". |
| A warm sandbox kept between turns for an idle window | v2026.1202.0: "Remote sandbox runs default to a warm sandbox" | boxed runs planned (anfs-i7wc) | adapt | When boxes land: keep the pmm/pcm box for an idle window. Their numbers were 30 s down to 7 s. |
| SSH environments over Tailscale, paired with a one-line command that carries only the public key | v2026.1202.0: "Network → Tailscale ... Prepare machine pairing" | tsm (anfs-4y7p), fleet/dvm, pmm | already have | The tailnet is anfs's base network already. |
| Each server boot holds a fenced lease; stranded work is recovered; a server that loses its lease exits | v2026.1117.0: "Each server boot now holds a fenced database lease" | anfsd adopts `working` runs whose pid and start time match, and marks the rest `orphaned` (kernel AGENTS.md) | already have | anfsd's single-host form of the same thing |
| Extra repositories become worktrees of one shared clone per repo, not full per-task clones | v2026.1117.0: "worktrees of one shared clone per project and repository" | `agm job` makes worktrees of the clones under sources/ | already have | Same design |
| Record the sandbox's owner before asking the provider to create it; a startup sweep reclaims orphans | v2026.1117.0: "records a sandbox's owner before asking the provider to create" | Runs do not run in pmm/pcm boxes yet (anfs-i7wc, draft); none | adapt | Write the record first when runs move into boxes, so no untracked VM or container is left running |
| Retention sweeps for run evidence, workspaces and scratch directories (7 days), dry-run first | v2026.1117.0: "`_DRY_RUN` ... and `_DAYS` (`7`) expires settled runs'" | Run dirs under `~/.local/state/anfsd/runs/`; `agm session remove <run>` by hand; retention is settled only for the bus (anfs-6gjf) | adapt | Old runs and jobs pile up; a dry-run-first prune fits "changes shown and reversible" |
| A readiness endpoint answers 503 with Retry-After while starting, recovering or draining | v2026.1117.0: "`GET`/`HEAD /api/ready` reports deployment readiness" | `anfs bus status` (NATS healthz); `AGM_DRAIN_TIMEOUT` drain on upgrade; no readiness for anfsd itself | adapt | Gives the ui and supervisors one cheap "is anfsd accepting runs" check |
| Workspace snapshots in object storage, so a replacement server restores the sandbox | v2026.1117.0: "each run's files are saved as encrypted, verified snapshots" | Jobs are git branches; local-first | not for us | git and the pushed branch are the durable copy |
| Update channels (`--beta`, `--nightly`), with the chosen channel recorded | v2026.1214.0: "`--beta` and `--nightly` and keep your recorded channel" | `anfs upgrade` state (anfs-x3638); no channels found | not for us | Nothing is in production; sources track main |

### governance (30)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Execution policies: multi-stage review and approval, routed automatically | v2026.414.0: "multi-stage signoff workflows. Reviewers and approvers are selected per-stage" | `anfsd.approvals` per land step (merge/install/push: person or auto); `verify:`; anfs-s148 T006 (review verdict) | adapt | A `review:` stage before merge: a fresh-session reviewer run with `VERDICT: PASS / PASS WITH NOTES / FAIL`. |
| Agents can't move work to review or done without a real review; peers can't mutate what they don't own | v2026.512.0: "agent-authored `in_review` updates require a real review path" | agm guard on default branches; dsm writes need a rule's `tools:` grant; merge is the person's | already have | Grants and the guard already cover it. |
| Multi-user access: invites with TTL, join approval, roles, disable sign-up | v2026.414.0: "invite links, approve join requests, and manage member roles" | hrm seats, invite and revoke (anfs-ox8dn, draft); dvm join and approve (anfs-u8krt) | already have | Planned in hrm and dvm. |
| Imported companies start with their timers off | v2026.325.0: "heartbeat timers are disabled for imported agents by default" | `anfsd.approvals` are in force only once the person accepts them; a rule can be `enabled: false` | adapt | A space installed from another organisation should load its routes disabled until the person accepts them, like approvals. |
| Decisions: an agent proposes typed options instead of acting; stale-target detection; audited effect execution | v2026.817.0: "Agents can now propose multi-option actions instead of performing them" | anfsd approvals (fixed argv, `agm message answer`); anfs-8qa9 idea 2 "approvals that carry an answer" (draft) | adapt | Extend approvals to typed options and a check that the target has not moved since the proposal |
| One attention queue of all that needs the person | v2026.720.0: "attention queue and Decisions surface"; 513 Blocked Inbox | `agm message ls --to person`; anfs bus status inbox row; `open?` | already have | Same |
| Structured checkbox or select confirmations, carried into the continuation | v2026.609.0: "confirm one or more options via a structured checkbox"; 707 | dsm qa types bool/select/multi (FORMAT 2.10) | already have | Same |
| A pending question expires when a later comment supersedes it | v2026.707.0: "Pending ask-user questions are expired once a later comment" | none in dsm qa | adopt | Stops stale questions lingering in `open?`; fits anfs-hzhgq |
| Review rounds capped and escalated; delegation cycles refused; addressed agent-to-agent asks expire | v2026.817.0: "review rounds are capped"; "delegation cycles ... are refused" | `agm message --to`; anfs-dxxz one automatic redispatch; no cycle check | adapt | Cheap loop guards for coordinator-to-coordinator messages (anfs-tu6kr) |
| Low-trust review preset: a narrow, injection-resistant grant set for agents reading untrusted content | v2026.609.0: "low-trust review containment ... authority preset" | route `tools:`/`disallowed_tools`; policy anfs-m1y4f dropped; anfs-ca45b (draft) | adapt | Reports from outside the person's spaces need a named read-only preset |
| Staged execution policy whose final approval ends the policy | v2026.722.0: "final stage of an execution policy now terminates" | `anfsd.approvals` merge/install/push steps, land: in order | already have | Same |
| Who may resolve an interaction (anyone, not_creator, human_only), checked by one evaluator, with provenance recorded | v2026.824.0: "one resolver-policy evaluator with recorded provenance" | `agm interaction`, `dsm ask` (needs: person), anfsd.approvals; no per-ask resolver | adapt | An ask or interaction could declare who may answer it, and the answer would record who did and under which rule. |
| Review verdicts serialized and transactional; a verdict can't bypass a policy by downgrading; the ui shows which policy constrains | v2026.824.0: "a verdict can no longer bypass a policy by downgrading" | anfsd.approvals inherit tightening only (anfs-30w1u); layers.sh provenance (anfs-5pzvj) | already have | — |
| Exhausted or unsafe recovery goes to a person-owned action instead of reassigning work | v2026.831.0: "exhausted and unsafe recovery now routes to a board-owned action" | Breaker pauses anfsd; no per-item route to the person | adapt | When a subject's retries are exhausted, mark the item `needs: person` with the cause (see the orchestration row). |
| Retired: a detector that turned run and comment counts into review tasks, because infrastructure failures manufactured work | v2026.916.0: "infrastructure failures could satisfy its rules and manufacture work" | none | not for us | A lesson to keep: no heuristic detector should create work on its own. |
| Agents request a new service connection from the task; the request is reviewed there | v2026.916.0: "Agents can also request new service connections" | anfs-iwpr3 (requests by the tools, answered by the CLI, draft) | already have | Planned as the agm inbox. |
| Private items with named grantees; an admin's break-glass read is audited | v2026.1023.0: "Mark a task private ... breakGlass=true, which writes an audit row" | private sources (anfs-e1qgw); break-glass account (anfs-bjxsp) | not for us | In anfs the repository is the boundary: a private item belongs in a private source or space. |
| Shadow mode: a new enforcement logs would-deny decisions before it enforces | v2026.1023.0: "`shadow` logs would-deny decisions without enforcing" | the guard's levels (`block`, `except`); anfsd v0.8.0's read-only default broke rules (anfs-f03d) | adopt | Every new policy (guard, run grants, run profiles anfs-qddyy) gets a warn level that emits events first. |
| Per-agent interaction permissions: who may assign to, mention or configure an agent, in both directions | v2026.1202.0: "restrict ... whether other agents may assign it tasks" | messages to a space's coordinator (anfs-tu6kr); no allow-list | adapt | `space.yml` could list which spaces or organisations may message and wake its coordinator. |
| Agents cannot change their own budgets through side routes | v2026.1202.0: "Agents can no longer change budgets through side routes" | budgets live in space.yml on a guarded default branch; `merge: person` | already have | The guard plus person-only merge cover it. |
| Done gate: a task with a pull request deliverable stays open until the merge is verified | v2026.1202.0: "only a verified merge passes" | Dsm-Item progress (merged); `agm job merge`; `done` is set by hand | adapt | `dsm` refuses or warns on `done` while the item's job branches are unmerged. |
| Inbox requests can be claimed, transferred and snoozed; decision and budget owners per company and project | v2026.1202.0: "claim, transfer, personally close, snooze, and restore requests" | `anfs inbox` and approvals (anfs-yaem, anfs-iwpr3); the register's RACI (anfs-zil8n) | adapt | When a second person joins (anfs-zzmqe), an approval's owner comes from RACI, and snooze is kiv. |
| Plan mode: the harness's native plan becomes the task's Plan document behind a gate; Approve resumes, Request changes sends the reason back | v2026.1117.0: "proposed plan becomes the task's Plan document behind the confirmation gate" | `anfsd.approvals` covers merge, install, push and policy; dsm `needs: person`; no plan gate | adapt | A `plan:` approval kind fits anfsd's existing approve/answer flow and catches wrong work before any code |
| Emergency STOP: block starts and retries, cancel all work, terminate sandboxes, show proof of zero active, persist across restarts | v2026.1221.0: "an **Emergency STOP** that verifies everything actually stopped" | `agm dispatch pause` (persists in agm's KV), `agm session remove` one at a time; no single stop, no verification | adapt | One command with a printed proof is what you want when a run misbehaves |
| Agents set up connections within their grants; steps that need a person (sign-in, consent, credentials) become handoffs and the agent continues afterwards; it cannot approve its own requests or edit its own grants | v2026.1117.0: "steps that need a person ... are saved as handoffs" | The three tiers; `agm message --to person`; `agm message answer <id> approve` (anfsd performs it); grants derived from RPC grants | adapt | anfs has the handoff; what it lacks is resuming the waiting run when the person finishes |
| Agent-created task trees stop at parent → child; a grandchild request is flattened (`parentAdjusted`) | v2026.1117.0: "Agent-created task trees stop at parent → child" | The `loop` guard rejects only an event whose actor is a run of the same rule (anfs-ahq1); A→B→A chains are not caught | adapt | A depth cap on run-caused runs closes the gap the loop guard leaves |
| A scheduled routine has a Responsible user; its tasks run as that person and link back to the routine | v2026.1117.0: "Routines show a **Responsible user** you can transfer" | anfsd scheduled commands (anfs-qn379); dsm Responsible/Consulted (`demand:`) | adapt | A scheduled rule should name its responsible person and stamp its items with the rule |
| Retry delegated to one agent, at most 3 times per task per rolling day | v2026.1207.0: "grant a single agent `tasks:retry`" | Rule `retries:`; otherwise a run is never restarted (kernel AGENTS.md) | already have | Static `retries:` covers it |
| Questions take a free-text "Other" answer by default, plus screenshots; independent questions are batched into one card; a "question" reaction wakes the assignee once | v2026.1221.0: "offer a written **Other** answer by default" (+v2026.1117.0, v2026.1207.0) | `dsm ask`/qa.yml; batch asks, `n — why`, `?`, `— note` (the person's answer table) | already have | Same model; screenshots are the only gap |
| `gh repo create`/`fork` refused under the managed credential and routed to governed tools | v2026.1117.0: "`gh repo create`, `gh repo new`, and `gh repo fork` are refused" | The run env drops `GH_TOKEN`/`GITHUB_TOKEN`; push is the person's (`anfsd.approvals`) | already have | Runs hold no GitHub credential at all |

### skills (10)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Company skills library: pinned GitHub skills, update checks, synced to every harness, delete with a usage check | v2026.325.0: "pinned GitHub skills with update checks" | psm (source commit recorded, `psm update`, spaces' `psm:` blocks, who asked: anfs-8uxg; search and audits: anfs-bk802) | already have | psm covers it. |
| Mentioned skills auto-enabled for a run | v2026.414.0: "Mentioned skills are automatically enabled for heartbeat runs" | Every synced skill is available to a run; psm syncs all of them | not for us | We sync every skill; there is nothing to enable. |
| Skills catalog CLI: install, reset, audit, export, assign, with provenance (bundled, catalog, runtime) | v2026.529.0: "install, reset, audit, export, and assign company skills"; 618 store | psm list (SKILL STATUS HOW BY, shadowed), skills-lock.json, wsm psm: block; anfs-ujoh1 (rated catalog, draft) | already have | Install, provenance and per-space assignment exist; the audit side is anfs-ujoh1 |
| Skill Studio: sandboxed test runs of a skill; forks prechecked before landing | v2026.720.0: "three-pane skill IDE with sandboxed test runs" | none (anfs tool validate covers tools only) | adopt | A `psm test <skill>` running its evals in a temp HOME, before a skill ships |
| Skill sync never silently replaces the operator's choices; replacement needs an explicit merge mode | v2026.817.0: "replacement now requires an explicit merge mode" | psm says `replaced` when a source's copy replaces a link (psm README) | already have | Shown, not silent |
| Project repositories become skill sources: refreshed on their branch, with the whole repo snapshotted at the scanned commit | v2026.1106.0: "imported as skill sources automatically" | psm, `psm.skills` in space.yml, sources; skills cascade (anfs-49rxo) | already have | Skills come from sources already. |
| Each run pins the skill versions it started with | v2026.1106.0: "each run pins the skill versions it started with" | psm's record keeps each install's commit; nothing per run | adapt | Record the skills' commits in the run's start event, for provenance and to reproduce a run. |
| Third-party skills load only after an approval bound to their content digest, revoked when the content changes | v2026.1202.0: "approval, which is bound to the content digest" | psm install; psm search with audits (anfs-bk802); `install` approvals | adopt | psm records the reviewed digest. An update that changes a third-party skill's content needs a new approval. |
| `search_skills`/`load_skill`: an agent finds and reads skills it was not assigned, under its existing access checks | v2026.1117.0: "New `search_skills` and `load_skill` tools let an agent" | psm syncs skills to every harness; `psm search` covers the catalog (anfs-bk802); a fenced run gets only its space's skills | adapt | A narrowly fenced run could pull the one skill it needs over RPC instead of carrying all of them |
| A line diff between an installed tracked-source skill and its pending upstream update | v2026.1117.0: "a line diff between an installed tracked-source skill and its" | `psm update` with `-n` (README); `diff -r` only for backups (anfs-xyil) | adopt | `psm update -n --diff` shows what changes before it lands ("changes shown and reversible") |

### observability (22)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Liveness watchdog for silent runs; next-action hints; bounded auto-recovery | v2026.427.0: "active-run watchdog plus runtime lifecycle recovery surfaces silent runs" | `timeout:` (default 1h) kills the run; no check that its output is still moving | adapt | `run.silent` when `out.log` hasn't grown in N minutes, before the hard timeout. Advisory first. |
| Productivity review: auto-opens a review for comment streaks, long runs, churn loops | v2026.428.0: "productivity review service automatically opens review issues" | Breaker (3 failures in a row), budget per event, one automatic redispatch; nothing spots churn across events | adapt | An rsm or cxm check over `run.*` events: the same item run many times, or spend with no landing → a message to the person. |
| Thumbs-up/down feedback on a run | v2026.403.0: "Thumbs-up/down feedback capture flow with voting UI" | none (a run's outcome is its verdict; the person's judgement is not recorded) | adapt | The person's rating and note on a run, recorded as an event: data for prompt evals and rule tuning. |
| Show why an agent did not wake (skipped wakeups) | v2026.403.0: "surfaces skipped wakeup messages for better observability" | `run.rejected` with a reason (stale, loop, budget, hold); `agm message ls --kind=unhandled` | already have | Done. |
| Work Timeline: a Gantt of when agents worked, handoffs, overlap | v2026.707.0: "Gantt-style SVG view of when your agents worked" | `agm session ls --headless` (table); none visual | adopt | A ui page over run.* events; cheap and useful with several coordinators |
| Read-only diagnostics: why is it stuck (blocker subtree, branch ancestry) | v2026.707.0: "expose issue-subtree, issue-blocker, and workspace branch-ancestry" | anfs bus status; dsm `after:`; no "why" command | adapt | A `dsm why <id>` / `agm job why` walking after: and the job's branch |
| One Activity page: who changed what, agents only toggle, responsible user on each entry | v2026.817.0: "One Activity page for 'who changed what'"; 720 | The event log carries actor and session (kernel/AGENTS.md); no ui audit page | adapt | A ui page over the log, filtered by actor kind |
| Granular OTel spans for run startup and sandbox steps | v2026.817.0: "granular OpenTelemetry spans"; 618 opt-in OTel | TRACEPARENT passed to runs (anfs-f03d); ui traces (anfs-37q5x) | adapt | Spans per run phase (job, harness, verify, land) would show where runs spend time |
| Failed-run metrics and a rate alert | v2026.720.0: "failed-run metrics ... with a rate alert" | breaker; anfs-rlvxb (alerts become events, draft) | adapt | Rate over time beats 3-in-a-row |
| Telemetry data contract; DO_NOT_TRACK honoured | v2026.722.0: "disabled with DO_NOT_TRACK=1"; 707 contract | anfs-glhg (telemetry with an opt-out, draft) | adopt | Honour DO_NOT_TRACK when anfs-glhg is built |
| Silent-run detection only surfaces a level (suspicious at 5 min, critical at 15) and never acts on its own | v2026.831.0: "no longer creates evaluation issues"; v2026.1012.0 5/15 min | run.working events; breaker; run timeouts; no silence level | adopt | A silence level on run.working, shown in the ui with no automatic action, would give early warning without manufacturing work. |
| Run failure reports keep exit details, stack, cause, runtime activity and the stage that failed | v2026.1005.0: "retain exit details, stacks, causes, runtime activity"; v2026.1012.0 | `run.failed` reasons (verify, merge, install, push, expired) | adapt | Add `stage` and `cause` to run.failed so the bug-fix skill can triage from the event alone. |
| Opt-in, fail-open error monitoring for server and browser | v2026.831.0: "Opt-in error monitoring with Sentry" | GlitchTip, operations unit (anfs-mszto, anfs-rlvxb) | already have | — |
| Durable lifecycle journal of agent and project events as groundwork for plugin hooks | v2026.1012.0: "a durable lifecycle journal of agent hire, pause, resume" | anfsd event log (CloudEvents JSONL to JetStream) | already have | — |
| Harness logs and traces go to your own OTLP backend; spans for each preparation phase | v2026.1106.0: "sends native Codex and Claude Code logs and traces" | telemetry collector (anfs-wesi, anfs-u7vhm); TRACEPARENT through dispatch (anfs-f03d) | adapt | Set the harness's OTEL_* env for coordinator runs, pointed at pcm's telemetry. |
| Configuration blockers stay out of the error tracker; run failures go there only when unexpected | v2026.1023.0: "proven configuration blockers ... stay out of Sentry"; v2026.1106.0 default off | GlitchTip → bus → agent triage (anfs-rlvxb, anfs-mszto) | adopt | Classify outcomes (config blocker vs unexpected) so the triage agent wakes only for unexpected ones. |
| A failed setup names its step, exit code and redacted output tail; a queued turn says why it waits and its place in line | v2026.1202.0: "its step, exit code, and redacted output tail"; "X of Y in line" | run.* events; queue and concurrency (anfs-ahq1) | adopt | Put these in the run outcome event (redacted with anfs_mask) and in `agm session ls`. |
| Telemetry of enum and count fields only, with DO_NOT_TRACK honoured | v2026.1202.0: "events with only enum, boolean, or count fields" | none (local-first, no phone-home) | not for us | anfs reports nothing home. |
| A starting run shows its step (preparing workspace, connecting tools, starting agent) instead of "Thinking" | v2026.1207.0: "a starting run shows its step: Getting ready" | Run states `submitted → working` (anfs-ahq1); `agm session ls` STATUS | adapt | Cheap `run.progress` events would show where a slow start is stuck |
| A failed run shows the provider's sanitized error, phase and HTTP status; a rejected model fails at once ("Model unavailable") | v2026.1117.0: "failed runs show the provider's sanitized error, provider, phase" | `run.failed` reasons: exit, timeout, job, spawn, orphaned | adapt | A provider error class (rate_limit, auth, model) parsed from stream-json drives the limit hold and fail-fast |
| Agent turns, tool outcomes and usage exported to OTLP, with spans for lease, turn and skill preparation | v2026.1117.0: "exports native OpenCode turns, tool outcomes, and usage to ... OTLP" | `traceparent` on events; the ui sends OTel traces (anfs-37q5x); a telemetry container (anfs-wesi) | adapt | anfsd run spans (prep, harness, land) into the existing telemetry stack |
| Telemetry carries minimal fields; `DO_NOT_TRACK=1` honoured | v2026.1117.0: "`PAPERCLIP_TELEMETRY_DISABLED=1` and `DO_NOT_TRACK=1` still turn" | anfs-glhg (idea, draft): `ANFS_TELEMETRY=off`, `DO_NOT_TRACK` | already have | Already planned in anfs-glhg |

### docs-records (20)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Issue references persisted, with backlinks | v2026.427.0: "persist as durable reference relationships … backlinks" | dsm refs and backlinks across stores (anfs-ivt4w, done); anfs-ds7iv | already have | Done in dsm. |
| Document and routine revision history with diff and restore | v2026.403.0: "Issue document revision history with a restore flow" | Git: every item and document is a file in git | already have | Git is the history. |
| Full search across issues, documents, agents and comments | v2026.512.0: "company-scoped search API span issues, documents, agents" | `dsm search` (FTS5: items, docs, Q&A, commits, events); the ui's search (anfs-yntw1) | already have | Done. |
| System notices as their own message type in the thread (`author_type`, presentation) | v2026.512.0: "optional `author_type`, `presentation`, and `metadata` fields" | dsm notices (register); events carry an actor; run outcomes leave `run.resolved` | already have | Machine notices are already events or notices, not comments. |
| Document locks: an approved snapshot is kept, agent writes go to a derived document | v2026.517.0: "document locks preserve approved snapshots, route agent writes" | none (git history; guard on default branches) | adapt | A `ready` plan's Spec frozen; agent changes land as a new revision or a supersedes item (anfs-wfuad) |
| Inline, revision-anchored annotation threads on a document passage | v2026.529.0: "inline, revision-aware annotation threads" | dsm qa sidecar per item (FORMAT 2.10), not anchored to a passage; anfs-hzhgq (Q&A second pass, draft) | adapt | Anchoring a question to a passage would fix anfs-hzhgq's "no context" complaint |
| An index of every work product (files, media) across tasks and runs | v2026.609.0: "Company Artifacts ... indexes every work product"; 618, 626 | Item attachments (research docs) only; runs' outputs not indexed | adapt | A dsm or agm view of jobs' outputs (reports, screenshots, logs) by item |
| Agent-generated status card or summary of watched work | v2026.817.0: "status card view compiles a single-prompt ... status"; 720 summarizer | rsm reports; anfs-rcld0 (cxm per space, draft); anfs-rthj0 (periodic reports, draft) | already have | Planned in rsm and cxm |
| Cases: a structured, document-backed record (releases, threads) | v2026.720.0: "first-class Case object" | dsm items and units; vrm (anfs-s1gc3) | already have | Items are this |
| Search with filters, sort, operators; palette parity | v2026.720.0: "Search gains filters, sorting, and operators" | `dsm search` (FTS5 OR/NOT, title:, --type/--kind/--state, --grep) | already have | Same |
| Run-artifact inventory and rich cards on the task | v2026.916.0: "a run-artifact inventory on the task Artifacts tab" | dsm documents and attachments; Dsm-Item trailers give progress | already have | — |
| Announcements from a validated JSON feed, dismissals kept per account | v2026.916.0: "renders a validated JSON feed with native components" | dsm register notices | already have | Notices cover it, in git. |
| Document annotations reach the agent that acts on the document | v2026.824.0: "Issue-document annotations are also included in agent review context" | dsm Q&A sidecar (anfs-nvjor); anfs-0cdi answering from the ui | adapt | Comments a person leaves on a document in the ui should land in qa.yml, where the coordinator reads them. |
| Provenance: an item made while working on another defaults to it as its parent and shows "Created from X by agent" | v2026.1023.0: "defaults to that task as its parent" | dsm `after:`, references, `generated: {by:}` | adapt | `dsm` creating an item inside a job could record the job's Dsm-Item as its origin automatically. |
| Cases: one primary task across handoffs with a durable handoff ledger | v2026.1106.0: "durable handoff ledger" | an item, its agm job and its Dsm-Item trailers | already have | The item is the case and git is the ledger. |
| A person's answer to an agent's question continues the work the question blocked | v2026.1202.0: "Your answer ... continues the task it blocked" | dsm ask / qa.yml (anfs-nvjor); waiting as a session state (anfs-1yo3j) | adapt | The answer event should wake the coordinator with the item and the question. That is part of anfs-1yo3j. |
| A queued comment is delivered again unless the run says it handled it | v2026.1202.0: "redelivered unless the run cites it as handled" | `message.answered` (verb done) | adapt | A woken run that ends without answering its message puts the message back in the queue, so nothing is dropped. |
| Record Databases: typed, company-scoped records with relations, views, a CLI and agent tools | v2026.1221.0: "typed, company-scoped record databases (columns, relations, files" | dsm items (Markdown in git), rsm reports | not for us | dsm in git is the record; typed tables would be a second store |
| Activity shows the acting person's name, not "Board" | v2026.1221.0: "show the acting person's name when it is known" | `ANFS_ACTOR`, commit trailers, hrm identities | already have | Actors are named already |
| A request for a plugin that isn't in the catalog is saved as a backlog task | v2026.1214.0: "send a request for a plugin that isn't listed" | `psm search` (anfs-bk802); `report` for tool bugs | adapt | When `psm search` finds nothing, offer to file an idea item, which turns demand into items |

### dev-experience (15)

| Feature | Where | anfs today | Verdict | Why |
|---|---|---|---|---|
| Isolated dev instances per worktree (own DB, secrets, ports); cleanup and reseed | v0.3.1: "`paperclipai worktree:make` command provisions isolated development instances" | `agm job` (worktrees, `ANFS_JOB_NUMBER`, port bases, TMPDIR, `PMM_SOCK_DIR`; `agm job remove`) | already have | Same idea, already built. |
| Eval framework: YAML test cases for agent behaviour (promptfoo) | v2026.325.0: "Promptfoo-based evaluation framework with YAML test cases" | anfs-koj0a (LLM-as-a-judge, draft); rsm scores and a judge (anfs-esvxe) | adapt | Regression evals for dispatch prompts and skills: fixed events in, expected verdicts out. |
| Bounded git scans: concurrency, queue, timeout, coalescing, short cache, degraded reply | server/CHANGELOG Unreleased: "Bound full-tree workspace Git scans with process-wide concurrency" | ui poller (anfs-7pdh3, review its robustness); `wsm list`/`agm job show` walk many repos | adapt | Give the ui's git reads a cap, a timeout and a "degraded, retry" state. |
| Plugin scaffolding with a local dev loop (`plugin init`, watch, validate) | v2026.513.0: "paperclipai plugin init scaffolding now ships with a CLI-first" | `anfs tool new`, `anfs tool validate` (anfs-tool skill) | already have | Same idea, CLI-first |
| CLI/API parity tests; the CLI carries the run id so an agent may change its own work | v2026.609.0: "CLI/API parity tests"; "sends X-Paperclip-Run-Id" | ui only calls the CLI over RPC (anfs rpc), grants from commands' rpc grants | already have | The CLI is the API |
| Fresh worktrees based on the latest upstream main; unstarted reuses refreshed | v2026.626.0: "New worktrees are based on origin/master" | `agm job new`; base freshness not stated in kernel/AGENTS.md | adapt | Check that agm job branches from a fetched main; stale bases make merge --ff-only fail |
| Search relevance judged against a scored corpus (relevance bands, typo recovery) | v2026.916.0: "judged against a scored corpus" | `dsm search` FTS5 (anfs-h6hz7 benchmarked speed, not ranking) | adopt | A small scored query set as a bats test would keep dsm search ranking from regressing. |
| One canonical question set and identical completion-tool guidance across Claude, Codex, OpenCode | v2026.1012.0: "identical completion-tool guidance across Codex, Claude, and OpenCode" | `agm apply`: the same instructions and skills to every harness | already have | — |
| Agent as a scheduled GitHub PR review bot (App install, required checks), plus the Actions toolset | v2026.1001.0: "turns a Paperclip agent into a GitHub review bot" | code-review skill; anfs-bjxsp (an app per organisation, draft) | adapt | A PR-opened event through an anfsd route could wake a review run under the org's app identity, not the person's. |
| Every destructive CLI command requires `--yes` | v2026.1106.0: "requires --yes like the other destructive CLI commands" | core cli.sh's -y/--yes on every command (anfs-lyx1); -n (anfs-d955c) | already have | Same rule. |
| Invalid tool arguments come back with the schema location and how to fix them | v2026.1106.0: "return schema locations and repair guidance" | cli.sh usage errors; one command grammar (anfs-gptfs) | adapt | Put it in the anfs-tool skill and cli.sh: an error names the field and the next command. |
| New automatic cleanup ships in dry-run first | v2026.1106.0: "`PAPERCLIP_GIT_CACHE_EXPIRATION_DRY_RUN` (default `true`)" | -n flags (anfs-d955c) | adopt | Any new reaper (job prune, store upkeep anfs-0kplf) starts by logging what it would remove. |
| "Set it up with your agent": a live checklist, or a ready-made prompt for an agent to finish a setup | v2026.1207.0: "\"Set it up with your agent\" now shows a live checklist" (+v2026.1221.0) | Skills and `anfs-interactions`; tools print their next command | adapt | A tool's person-facing setup step could print a copyable agent prompt next to its command |
| Workspace cleanup recognizes squash-merged PRs | v2026.1117.0: "workspace cleanup recognizes squash-merged GitHub PRs" | `agm job remove` refuses a branch with commits not in main; anfs merges `--ff-only` | not for us | ff-only merges make it unnecessary |
| GitHub review bots as checks: `in_progress` while running, a superseded review stops, a per-bot check name | v2026.1221.0: "report queued and running reviews as `in_progress` checks" | anfsd `land:` with `verify`; no review bot | adapt | If a coordinator reviews branches, report it as a check and cancel superseded runs |


## 3. The approach, theirs against ours

### 3.1 Paperclip's

- **Architecture**: one always-on server (Node, Express, React UI) over Postgres, "a full
  control plane, not a wrapper", with twelve systems in the README's diagram (identity and
  access, work and tasks, heartbeat execution, governance and approvals, org chart and agents,
  workspaces and runtime, plugins, budget and costs, routines, secrets and storage, activity and
  events, company portability). Two layers: the control plane, and execution services
  (adapters). Deployment modes `local_trusted` and `authenticated` (private or public), bind
  loopback, LAN, tailnet or custom; Cloud tenants.
- **Core abstractions**: instance, company, goal (mission, project goal, agent goal, task),
  project, issue (single assignee, atomic checkout, blockers, documents, comments, work
  products, labels), agent (role, title, reporting line, budget, adapter), routine, approval
  and execution policy, connection, skill, team template, record database.
- **Runtime model**: heartbeats. A DB-backed wakeup queue with coalescing; each wake checks the
  budget, resolves a workspace (optionally a git worktree), injects secrets and skills, and
  invokes an adapter; "Agents run wherever they run and phone home." 13 or more harness
  adapters, process and HTTP adapters, sandbox providers (E2B, Cloudflare, Daytona, Modal,
  Kubernetes and five more).
- **Who drives**: the human is "the board" ("approve hires and strategy, pause or terminate any
  agent"; "Autonomy is a privilege you grant, not a default"); a CEO agent breaks goals down
  and delegates down the org chart; routines on cron, webhook or API; chat and email
  connectors; Agent Chat hands work to tasks.
- **State and documents**: Postgres is the system of record (tasks, documents and their
  revisions, comments, costs, activity); files on disk or S3; export and import as company
  packages (zip, content-addressed blobs); backups by tier.
- **Extensibility**: §5.
- **Licence and business**: MIT, Paperclip Labs, Inc., a free Cloud beta, telemetry on by
  default; no paid tier shown.

### 3.2 anfs's

- **Architecture**: a small toolkit of bash tools that read git repositories (sources) of
  organisations: ppm, pcm, pmm, psm, wsm, stm, and the agents layer (agm, dsm, rsm, cxm, hrm).
  No server is needed for the base; the `bus` stack adds NATS and anfsd as user services, the
  `ui` stack the dashboard (Roda and Phlex, each tool's plugin calling its CLI over RPC).
- **Core abstractions**: organisation, source, the catalog, resource (package, container,
  machine, image, skill, stack), space, docs store, item, unit, document, notice, harness,
  agent session, the coordinator, job, event.
- **Runtime model**: events. Every tool writes CloudEvents to a log; anfsd ships them to the
  bus and records the bus's; the space's coordinator wakes on the event types it names
  (`agm.coordinator.wake`); work happens in jobs (git worktrees on one branch), landed under the
  space's `anfsd.approvals`. Runs are fenced (an environment allow-list, no network for claude,
  grants derived from the commands' RPC grants). anfsd is becoming the bus only (anfs-0y7yr).
- **Who drives**: the person, with the coordinator as their first point of contact; one
  standing position per space, a subspace for a second duty (roles retired, anfs-5biq8); the
  three tiers decide what an agent does alone.
- **State and documents**: git. Items, decisions, questions, notices and research are Markdown
  in the space's docs store; progress read from `Dsm-Item:` trailers; the event log is files.
- **Extensibility**: anything is a package in a source; a source of your own layers over ours
  ("your repo wins"); harnesses are packages with an adapter; skills through psm.
- **Licence and business**: open source; Roteoh helps organisations adopt it; no telemetry.

### 3.3 Point by point

| Point | Paperclip | anfs | Who is ahead, or the difference by design | What each choice costs |
|---|---|---|---|---|
| What it manages | a company of agents doing business work | a person's (or an organisation's) machines, and the agents working on them | by design: they start at the org, we start at the machine | they own nothing below the agent; we have no story for support, sales or finance work |
| System of record | Postgres | git (dsm, sources) | by design; ours is diffable, reviewable, portable without an export | theirs needs backups, exports and migrations (582); ours needs merges and has no live queries |
| Runtime | an always-on server, heartbeats and a wakeup queue | bash tools; the bus and anfsd optional; events | by design; we are ahead on footprint (nothing runs for the base) | theirs is one process to monitor; ours is several small parts to explain |
| Who does the work | many agents in an org chart; a CEO agent delegates | one coordinator per space; subspaces for more | by design; critics call theirs "productivity theater" and a "telephone" effect (baseline) | theirs looks bigger in a demo; ours needs a subspace for a second duty |
| Harnesses | 13+ adapters, external adapter plugins, HTTP and process | claude, opencode, pi, antigravity (dispatch); more as packages | they are ahead (large) | breadth costs them a model audit every few weeks |
| Isolation | worktrees by default (since Sep); sandbox providers; full-auto harnesses governed by policy | jobs (worktrees), the guard on default branches, fenced runs; boxes planned (anfs-i7wc) | we are ahead on the local fence; they are ahead on remote sandboxes | their runs hold the person's host; ours have no remote runner yet |
| Cost control | budgets by company, agent, project; hard stops; rollups; usage-limit waits; caps by window | `budget_usd` per run, a daily ceiling per machine, `rate:` per rule | they are ahead (medium) | ours is thin outside claude, which alone reports cost |
| Governance | approvals, review stages, plan gates, decisions, emergency stop, privacy per task | `anfsd.approvals`, the guard and skips, `needs: person`, the tiers | even; theirs is typed, ours is written down in git | theirs is a UI to learn; ours relies on the coordinator following AGENTS.md |
| Machines and services | none (it runs on one) | packages, containers, VMs, stacks, a tailnet, a fleet, `anfs implode` | we are ahead (not their goal) | the part a newcomer must install first is ours |
| Skills | Skill Studio, versions, evals, a catalog, digest approvals | psm: every harness, every space, from sources | they are ahead on testing and review; even on distribution | ours has no test for a skill |
| Integrations | a connector catalog, an MCP gateway with Allowed/Ask/Off per action, chat, email, voice | `agm mcp` per space, `anfs notify`, Tailscale | they are ahead (large) | theirs is a SaaS-sized surface to keep working |
| UI | a polished product, mobile ready, inbox, chat | the anfs ui, its plugins over the CLI; the phone through herdr mobile | they are ahead | ours comes after the command, by rule |
| Extension model | in-process modules, out-of-process plugins with capabilities | packages and sources, layered | by design; ours needs no SDK | their plugin UI runs as trusted same-origin code |
| Multi-person | humans, roles, invites, SSO, per-person secrets and identities | hrm seats (drafts), one person today | they are ahead | ours is one person's until hrm lands |
| Openness | MIT, telemetry on, a Cloud beta | open source, no telemetry, nothing hosted | by design | they can fund a team; we have no revenue path but Roteoh |
| Pace and maturity | about 2,100 commits a month, 173 authors in 90 days, weekly releases | one person and agents | they are ahead on pace | their churn makes a pin stale in a week (baseline) |

**Where they compete with us**: for the developer with many agent sessions open ("20
simultaneous Claude Code terminals"), Paperclip is the answer to the job agm, the coordinator,
dsm and the ui do. Their /vs/ page already lists **Herdr and Orca**, both anfs packages, as
competitors ("Paperclip AI is a shared team space with tasks, review and budgets"): they would
list us next. Their pitch to that developer is a task board and a team; ours is the record in
git and whole machines.

**Where they could complement us**: everything below the agent is ours and not theirs. anfs can
install Paperclip and its harnesses (a ppm package or pcm container, the baseline's rec 3,
unbuilt), give it machines and boxes to run in (pmm VMs or pcm containers as a sandbox
provider), and give its agents skills (psm) and a tailnet (tsm). A person who wants Paperclip's
business-work board on anfs-made machines is served by that, with one rule from anfs-todoh: one
coordinating layer per space, so Paperclip and our coordinator do not run the same space.

## 4. Audience and marketing

### 4.1 Theirs

- **Audience**: builders, founders and solo operators who run several agents at once and want
  "autonomous companies", widening to teams ("multi-player": every /vs/ line), with solution
  pages for coding agents, engineering, support, sales and marketing, operations and finance.
  Headline: "A team of agents for every person."
- **The problem they lead with**: "You have 20 Claude Code tabs open and can't track which one
  does what. On reboot you lose everything"; "Runaway loops waste hundreds of dollars of
  tokens"; recurring jobs nobody kicks off; "you have to find your repo, fire up Claude Code,
  keep a tab open, and babysit it".
- **Positioning**: the company layer above agents ("If OpenClaw is an employee, Paperclip is
  the company"); "Not an agent framework. We don't tell you how to build agents. We tell you
  how to run a company made of them"; "Manage business goals, not pull requests"; the vision
  is grand: "the backbone of the autonomous economy", output that "rivals the GDP of the
  world's largest countries" (GOAL.md).
- **Tone**: confident, playful, startup; corporate metaphors carried all the way (hire, board,
  CEO, org chart, salary budgets, performance reviews).
- **Key phrases**: "If it can receive a heartbeat, it's hired"; "Agents have a boss, a title,
  and a job description"; "Autonomy is a privilege you grant, not a default"; "Nothing happens
  in the dark"; "No runaway costs"; "Nothing merges until a person approves it".
- **Proof points**: a wall of X testimonials ("Loved by builders", eleven people, several
  repeated); "works with" logos (twelve harnesses); MIT; a star-history badge and a security
  posture badge in the README; "about five minutes" to set up. No user counts or customer
  logos.
- **Calls to action**: "Join the waitlist" (Cloud, first), "or install the local version"
  (`npx paperclipai onboard --yes`), "Star on GitHub", "Read the docs", "Just ask your agent to
  install Paperclip".
- **Pricing**: none; Cloud free during an invite-only beta.

### 4.2 Ours today

Three framings disagree. **anfs.io** (the website repo; content from March) and the marketing
space's `ans` README tell the first vision: "Build your organization from the ground up as a
living organic system, not a static org chart", the Autonomous Nervous System, application
primitives, a CRM primitive, for founders, developers and teams. **The kernel README** tells the
toolkit as it is: "anfs makes a machine reproducible from git repositories you control", "Your
repo wins", "A machine is disposable". **DELIVERABLE.md** says 1.0 is "a person, or an
organization, makes any Mac or Linux machine theirs from git repositories they control, in one
command; and the AI agents working on it have the same footing as the people". anfs-j9ru (the
site rewrite) waits on the one-sentence pitch; anfs-aq89 recommended "a self-hosted backplane
for one person's machines and agents: local-first, a bus with a record, the backlog in git,
spend guards".

### 4.3 What to align with, and what to differ from

- **Align**: lead with the problem, not the metaphor (their before/after table is the most
  persuasive thing on the page); a five-minute path from the landing page; harness logos once
  four or more work end to end; an honest /vs page (they already compare against two of our
  packages); "Nothing happens in the dark" is our record in git, said plainly; the phone story
  (remote-agents).
- **Differ, deliberately**: no company metaphor (no CEO agent, no hiring, no org chart: the
  ANS site's own "not a static org chart" is the foil, and roles are retired here); the record
  in git, not in a database you must export from; whole machines, not only agents; nothing sent
  home; no waitlist before a product.
- **Audience segments**: (1) the developer running many agent sessions across their own Macs and
  Linux hosts, who wants the work and the machines on the record (Paperclip's "20 tabs" person,
  developer-only); (2) small engineering teams and consultancies adopting agents, through Roteoh,
  who need a reviewable trail; (3) home-lab and platform people who want VMs, containers and a
  tailnet from git.
- **One-line positioning**: "Your machines and your agents, from git repositories you control:
  every host rebuilt in one command, every agent's work on the record."
- **Three messages**:
  1. *Everything is a file in git.* Your setup, your backlog, your decisions and the questions
     your agents ask you are Markdown and YAML you can read, diff and take elsewhere.
  2. *Agents work with the footing of people, inside fences.* Each has an identity, a record and
     a coordinator per space; the guard keeps main safe, approvals and budgets decide what
     lands, and no secret reaches a run.
  3. *A machine is disposable.* One command makes a Mac or Linux machine yours; `anfs implode`
     takes it back, which proves anfs writes only where it says.
- **What to avoid copying**: "zero-human company" and GDP-scale claims; the org chart and CEO
  metaphor (it invites the "productivity theater" critique); testimonial walls of X posts;
  telemetry on by default; a Cloud waitlist ahead of the open product; "If it can receive a
  heartbeat, it's hired" (agents as staff, the opposite of our tools-with-footing).

## 5. Extensions

### 5.1 What Paperclip offers to extend it

- **Platform modules** (trusted, in-process): `registerAgentAdapter`, `registerStorageProvider`,
  `registerSecretProvider`, `registerRunLogStore`.
- **Plugins** (out-of-process workers, instance-wide, categories connector, workspace,
  automation, ui): a host-worker RPC (`onEvent`, `runJob`, `handleWebhook`, `getData`,
  `performAction`, `executeTool`), static capabilities in about 60 names (`issues.read`,
  `agents.invoke`, `http.outbound`, `ui.page.register`...), **forbidden capabilities** (approval
  decisions, budget override, auth bypass, checkout override, direct DB access), and an upgrade
  that **adds capabilities waits for the operator's approval**. Caveat in their own spec: plugin
  UI is trusted same-origin code, not sandboxed.
- **Adapters** (13 harnesses, external adapter packages), **sandbox providers** (ten), a
  **connector catalog** and an MCP gateway, catalogs of skills, teams and routines, REST and an
  MCP server, the `pc` CLI.

### 5.2 What people build or ask for (awesome-paperclip, 16 plugins, 3 tools, 2 resources)

The list is small and quiet: 33 commits, the last on 2026-05-15, seven months behind a project
that ships weekly. Its plugins target:

- **Chat platforms**, the largest group: Slack, Telegram and Discord (notifications on created,
  completed and needs-approval; Discord with slash commands); an ACP plugin that runs Claude
  Code, Codex and Gemini CLI "from any chat platform"; a chat copilot inside Paperclip.
- **Trackers and notes**: bidirectional GitHub Issues, Linear and WritBase sync (issues,
  comments, status, webhooks, reconciliation); an Obsidian plugin to browse, comment on and
  assign issues.
- **Attention**: paperclip-aperture ranks approvals and human-facing events "into now, next,
  and ambient".
- **Memory**: Hindsight, "recall before every heartbeat, retain after every run".
- **Trust**: Agent Veil Protocol (DIDs, EigenTrust reputation, signed attestations, trust gates
  before delegation).
- **Setup and fun**: a company wizard with presets; Agent Pixels (pixel-art agents in rooms);
  a live analytics widget.
- **Tools**: a plugin bundle (oh-my-paperclip), a Discord community bot, an MCP server over the
  REST API; **resources**: an open-source book, *Headcount Zero: How to Build an AI-Run Company
  with Paperclip*.

**What that says about the extension points**: people extend Paperclip at its edges, where the
person is (chat, trackers, notes, attention) and where agents need what the core lacks (memory,
trust); nobody in the list extends the core loop. Most of these are notification sinks and
syncs, which the plugin API's `onEvent` plus `http.outbound` make easy; several (the MCP
server, the chat copilot, a Linear sync, memory) were later absorbed into core (v2026.414.0's
MCP server, Agent Chat, connectors, memory connections in v2026.1005.0), so the list records
demand that the core then met.

### 5.3 Each concept against anfs

| Concept or target | anfs today | Verdict | Why |
|---|---|---|---|
| Chat notifications and approvals (Slack, Telegram, Discord) | `anfs notify`, web push from the ui, `notify: person` routes; anfs-qhu8q (chat as a client, draft) | adapt | Make `notify: person` take sinks a package ships (Telegram, Slack, ntfy), answers coming back as `agm message answer`; fold into anfs-qhu8q |
| Running harnesses from chat (ACP) | herdr mobile (remote-agents), `agm session send` | already have (in part) | The phone already reaches the sessions; a chat bridge is anfs-qhu8q's |
| Tracker sync (GitHub Issues, Linear, WritBase) | anfs-941c (`dsm export|import`), anfs-9lut (drafts); "other work sources" later (DELIVERABLE.md) | adapt | Import and export first, two-way sync only if a person asks: dsm stays the record |
| Obsidian over the backlog | ovm (Obsidian vaults, extensions' `obsidian` package); dsm's files are Markdown | already have | A vault can open the docs store as it is |
| An attention ranking (now, next, ambient) | `agm message ls --to person`, dsm "Waiting on you", `open?`, the ui's attention lines (anfs-z4d1u) | adopt | A deterministic now/next/ambient order on the ui's Home is cheap and is what the person's `open?` asks for |
| Long-term memory (recall at start, retain at end) | cxm's context at a session's start (agm hooks), dsm records; memory providers not for us | adapt | The seam exists (lifecycle hooks); a package could add recall and retain without core knowing |
| Trust and reputation between agents (DIDs, EigenTrust) | hrm identities, dvm keys | not for us | One standing position per space; nothing to rank |
| A setup wizard with presets | stacks, `-i` on every command, onboarding (setup unit) | already have | Stacks are the presets |
| A plugin bundle | stacks | already have | Same |
| MCP server over the API | `anfs rpc` with grants; no MCP face | adapt | Top 10, #9 |
| Agent visualisation (Agent Pixels), site analytics widget | none; anfs-jvis (site analytics, draft) | not for us | Not our layer |
| A book on AI-run companies | none | not for us | Their story, not ours; a note for marketing only |

## 6. Sources (read 2026-12-26)

- https://github.com/paperclipai/paperclip (clone at `6c29d0bb`): README.md, ROADMAP.md,
  doc/GOAL.md, doc/DEPLOYMENT-MODES.md, doc/plugins/PLUGIN_SPEC.md, LICENSE, releases/*.md (39
  files), server/CHANGELOG.md, cli/CHANGELOG.md, packages/ (listing), git log.
- https://paperclip.ing/, /about/, /vs/, /solutions/, /waitlist/, /product/open-source/.
- https://github.com/gsxdsm/awesome-paperclip (clone): README.md, CONTRIBUTING.md, git log.
- Ours: records/op6dkcqdek-orchestrators-eval.md, anfs-todoh, anfs-aq89, anfs-j9ru, anfs-0y7yr, anfs-3x19l,
  anfs-f03d, the kernel README, docs/concepts/glossary.md, docs/architecture/overview.md,
  runtime/README.md, DELIVERABLE.md, AGENT-NATIVE.md, website/src/pages/index.astro,
  marketing/ans/README.md.
