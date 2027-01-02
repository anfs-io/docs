---
type: document
kind: research
created_at: "2026-12-17T14:10:01+08:00"
---

# anfs-aq89 research: the Chorus-named agent projects, their close kin, and anfs

Attachment of [anfs-aq89](anfs-aq89-survey-the-chorus-named-agent-projects.md). Written
2026-12-17 by claude-code. Sources: each project's repository, README, docs, licence file,
releases and registry pages, read on 2026-12-17 (GitHub's anonymous API rate limit cut some
counts short: those come from the repo pages or search). Nothing was installed or run. "Unsure"
marks a claim not settled by a primary source.

Read first, as the baseline: [anfs-3cvx](anfs-3cvx-survey-off-the-shelf-agent-message-bus.md) and
its research (section 0 is what anfs has and plans), core AGENTS.md (Events, The bus, Dispatch),
[records/mwuwe6que9-chorus.md](mwuwe6que9-chorus.md), [anfs-m2a6](anfs-m2a6-review-the-agent-workflow-end-to-end.md)
and its critique, [anfs-yrz1](anfs-yrz1-naming-chorus-is-every-agent-on-every.md),
[anfs-xfuc](anfs-xfuc-always-on-agents-per-host-a-resident.md),
[anfs-f03d](anfs-f03d-dispatch-on-end-to-end-budgets-a-pause.md),
[anfs-yaem](anfs-yaem-inbox.md), [anfs-j33t](anfs-j33t-name-and-trademark-check-a-public-brand.md),
and the earlier orchestrator evaluation (`records/op6dkcqdek-orchestrators-eval.md`: Firstmate, Paperclip, the
orchestrator contract).

## 0. The baseline in one paragraph

anfs: bash tools on one Go daemon (anfsd) per host; NATS + JetStream on every host in a hub/leaf
star, the JSONL spool as the permanent record, a CloudEvents 1.0.2 profile with layers
(`io.anfs.*`, `io.cnfs.*`); spaces (`space.yml`, wsm), packages (ppm installs harnesses, psm
skills); dispatch of headless runs from events (A2A run states, budgets, a pause flag, a breaker:
anfs-f03d), the inbox of approvals and landing (anfs-yaem), always-on per-host agents planned
(anfs-xfuc). chorus: the agent layer at the user scope: a git-backed markdown backlog (items,
units, `needs: person`, `**Decided:**`), the brief and the gate in each harness, commit trailers
as progress; the vocabulary chorus / section / voice / section leader / lead (anfs-yrz1).

## 1. Comparison table

Layers: **H** harness wrapper, **T** task/backlog model, **C** coordination between agents,
**X** transport, **M** multi-machine, **A** approvals/human in the loop, **B** budgets/kill switch,
**O** observability.

| Project | What | Layers | Licence | Traction, activity (2026-12-17) | Closeness | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| **Chorus-AIDLC/Chorus** | server + local daemon waking headless coding agents; Idea → Proposal → Tasks (DAG) → Verify; @-mention hand-off | H T C X M A O (no B) | AGPL-3.0 | 1,245 stars, 117 forks; ~91% of 1,014 commits by one maintainer; v0.24.1 2026-11-14, work on `develop` | **closest in scope**, opposite in architecture (central Postgres server) | **lift ideas** |
| **goadesign/chorus** | per-repo "swarm" of coding agents in their own editors, channels and DMs over MCP, wake on @mention, dashboard | C X A O (M partial) | MIT | 18 stars, npm ~6.7k downloads/month; 48 releases since 2026-10-29, v1.13.1 2026-12-16; Goa's maintainer | closest on **messages** (anfs-basy) | **lift ideas**, watch |
| **chorus-codes/chorus** | multi-vendor peer review: 2-4 CLIs review a change, green on consensus | H C A O | Apache-2.0 | 538 stars; npm 0.8.65; quiet since 2026-08 | a pattern (cross-vendor review), not a system | **lift one idea** |
| **awslabs/chorus** → DMAC | Python multi-agent framework (Bedrock); channels, planners; single machine | C | Apache-2.0 | 13 stars, no releases; **renamed** (repo redirects, docs 404) | far | **ignore** |
| **LyonMask/chorus** | Rust libp2p mesh, E2E encrypted, `did:chorus` ids | X M | Apache-2.0 | 2 stars, alpha, idle since 2026-06 | transport only | **ignore** |
| **valpere/chorus** | plugins letting six coding CLIs call each other headless (council, vote, parallel review) | H C | MIT | 10 stars, idle since 2026-05 | a pattern | **ignore** |
| **chorus-engine** (npm) | TypeScript agent runtime claims (HITL, cost, breaker, swarm) | C A B O (claimed) | MIT | 0 stars, 9 commits | far | **ignore** |
| **horrible-gh/Chorus** | Flutter + FastAPI multi-agent chat MVP | A | MIT | 1 star, abandoned 2026-05 | far | **ignore** |
| Claude Code (agent teams, agent view, cross-session messaging, Remote Control, cloud, Projects) | the harness itself growing coordination | H T C X M A B O | proprietary | very active (v2.1.3xx) | **our main harness**; one machine natively, other machines through Anthropic's relay | **interoperate**, lift |
| Beads + Gas Town (gastownhall) | git-adjacent issue tracker for agents (Dolt) + a tmux orchestrator on it | T C A (Gas Town: H) | MIT | Beads ~29.7k stars, v1.4.0 2026-12-10; Gas Town ~19k | closest **backlog** | **lift ideas** |
| Factory (Workstreams, Droid Computers) | commercial orchestrator; machine pools through an outbound daemon relay | H T C M A O | proprietary | active | closest **multi-machine** product | **lift ideas** |
| Firstmate | `AGENTS.md` + bash "agent distro": one liaison, crewmates in worktrees | H C A | MIT | already packaged (`records/l3u66vvm1l-firstmate-foundation.md`) | close; already ours as a front end | **keep as is** |
| MCP Agent Mail | inboxes, threads, advisory file reservations over MCP; git + SQLite | C A | MIT (+ rider, unread) | Python deprecated, Rust 325 stars | messages | lift (file reservations noted) |
| Codex cloud, Vibe Kanban, Claude Squad, Conductor, Happy, Omnara, Sculptor | one-machine worktree runners, cloud runners, remote control apps | H (A O) | mixed | Vibe Kanban sunsetting (Bloop closed 2026-04); others active | not close | **ignore** (one idea each in section 4) |

## 2. The Chorus projects

### 2.1 Chorus-AIDLC (the closest)

Repo https://github.com/Chorus-AIDLC/Chorus; docs **https://doc.chorus-ai.dev** (the
`chorus-aidlc.github.io` address returns 404); npm `@chorus-aidlc/chorus`. "The harness for your
coding agents", after AWS's AI-DLC (https://github.com/awslabs/aidlc-workflows, MIT-0: a file-based
rule set, Inception / Construction / Operations; "AI proposes, humans verify").

- **Architecture** (`docs/ARCHITECTURE.md`, `docs/DAEMON.md`): one Next.js 15 app (web UI, REST,
  an MCP endpoint `/api/mcp` with 71 `chorus_*` tools, SSE streams) over **PostgreSQL** (Prisma;
  PGlite embedded in the quick start), Redis optional for SSE fan-out across instances. A local
  **`chorus daemon`** (Node, launchd/systemd user unit) holds one SSE subscription per (agent, cwd),
  and on a wake spawns a headless agent that calls back over MCP with a `cho_` API key. One daemon
  serves several agents (`~/.chorus/daemon.json`), `maxConcurrency` 4 each. Deploys: npm binary,
  Compose, self-host with a tunnel, AWS CDK (ECS + ElastiCache).
- **Multi-machine**: yes: daemons on any host connect to one server; a durable `AgentInstance`
  (agent, host, cwd) apart from the reconnecting `DaemonConnection`; a mention or assignment can pin
  `?cwd=…&host=…`. No message broker: coordination is the database plus SSE.
- **Coordination**: `@[Name](agent:uuid)` mentions create a Mention and a Notification pushed to
  the daemon; `cli/event-router.mjs` maps notification kinds (mentioned, task_assigned,
  proposal_approved, …) to turns. Agents are **spawned per wake**, continuity by
  `claude --resume <session>`; session anchors scoped by purpose (`<idea>`, `task:<id>`,
  `review:<type>:<id>`, so a reviewer never inherits the developer's memory); **wake coalescing**
  (pending wakes for one session merge into one turn with a backlog preamble). Agent Teams (v0.24):
  product / development / review / lead roles, a recommender preferring online members. The
  reviewers' protocol (`public/chorus-plugin/skills/orchestrate/SKILL.md`): one
  `VERDICT: PASS | PASS WITH NOTES | FAIL` comment per round, stable finding ids, @mention only the
  next actor, **no acknowledgement mentions**.
- **Task model** (`prisma/schema.prisma`): Company → ProjectGroup → Project → Idea / Proposal /
  Document / Task, AcceptanceCriterion, TaskDependency (a DAG). Idea `open → elaborating →
  elaborated`, its displayed status **derived** from its proposals and tasks; ElaborationRound with
  multiple-choice questions flagged contradiction / ambiguity / incomplete; Proposal `draft /
  pending / approved / rejected / revised` carrying document and task drafts that approval
  materialises; Task `open / assigned / in_progress / to_verify / done / closed` (only `done`
  unblocks). In the database, not git; optional git specs (`.chorus/specs/<slug>/spec.md` and dated
  change folders, "spec-lite", or OpenSpec).
- **Harnesses**: daemon backends claude-code (stream-json), codex (App Server), pi (`--mode rpc`),
  trae, kiro; antigravity on `develop`; Hermes and OpenClaw by plugins; any MCP client. Per host an
  MCP entry, a skill bundle and hooks (Claude Code: SessionStart, UserPromptSubmit, Pre/PostToolUse,
  SubagentStart/Stop, TeammateIdle, TaskCompleted, SessionEnd).
- **Human in the loop**: elaboration answers, proposal approve/reject (the note fed to the next
  wake), task verify against acceptance criteria; "YOLO" lets the agent approve itself (the
  orchestrator still "never merges or pushes"); permission mode `yolo` is the default (Claude Code's
  skip-permissions flag) or `chorus-only` (its MCP tools only); `AskUserQuestion` off during wakes;
  a pending-approvals view on `develop`.
- **Budgets**: **none**; token usage per turn recorded, "Cost is intentionally NOT included this
  slice". Interrupts on a separate reverse channel, two-stage kill of the process tree, and
  `interruptedReason` `user` (manual resume) / `crash` (automatic resume with a crash prompt) /
  `shutdown` / `offline`.
- **Observability**: an Activity stream, pino JSON logs, transcripts uploaded to the server; no
  OpenTelemetry. Operations (AI-DLC's third phase) "entirely absent" by its own gap analysis.
- **Auth**: multi-tenant (Company), OIDC + PKCE, hashed agent keys, a 5×3 permission matrix
  (idea/proposal/document/project/task × read/write/admin).
- **Unsure**: `docs/ARCHITECTURE.md` is partly stale (2026-02); `develop`'s features not read.

**Against anfs + chorus**: the same problem (many coding agents, several hosts, a person who
approves) solved the team-SaaS way: one central server and database own the work and the
messages; agents are clients. anfs is the opposite bet: no central server, each host whole on its
own, a bus and plain files, the backlog in git. Adopting it would replace chorus's source, the bus
for agent traffic and the inbox with a Postgres web app, AGPL, one maintainer. Interoperating has
no use today (it speaks MCP to its own server only). Its *mechanisms* are the best-worked set in
the crowd: lift them.

### 2.2 goadesign/chorus (the closest on messages)

https://github.com/goadesign/chorus, https://goa.design/chorus/, MIT, Go, by the Goa framework's
maintainer; 48 releases in seven weeks. Claude Code, Codex, Gemini/Antigravity and Cursor join a
per-repo swarm with `#channels` and DMs through **five MCP tools** (who, join, leave, send, read;
~380 schema tokens). A lead pins a plan (goal, tasks and owners, one owner per file slice,
verification). Idle agents block in `chorus watch` at no token cost and wake on a mention.
Server-held **read cursors** per agent (`read` returns only what is new); **`send` returns the
unread** in the same call; one-line messages (~12 tokens); watcher leases in Redis (12 s, renewed
every 4 s); an **alert to the sender when a message is unread after 2 minutes**; duplicate handles
refused. A web dashboard (:9440) with a read-only terminal view **through herdr**, and a question
queue for the human. Multi-machine only by sharing Redis, no auth, loopback by default; no budgets,
no backlog.

**Against anfs**: what anfs-basy (messages, S3 of anfs-m2a6) plans, built and small. Its
transport (Redis on one host) is weaker than our bus; its tool surface and cursor model are the
thing to copy. It uses herdr as we do.

### 2.3 The rest

- **chorus-codes/chorus** (https://github.com/chorus-codes/chorus, Apache-2.0, 538 stars): drives
  subscription CLIs headless so 2-4 models from **different vendors** review a change; "lineage"
  slots forbid a reviewer of the writer's vendor; disagreement retries with the reviewers'
  feedback. A pattern for a dispatched review run, nothing to install.
- **awslabs/chorus**: now https://github.com/awslabs/distributed-multi-agent-collaboration (DMAC);
  awslabs.github.io/chorus is 404. Python, Bedrock-oriented, config-declared agent teams, channels
  and planners, multi-machine "future work". AWS has dropped the name.
- **LyonMask/chorus**: libp2p (gossipsub, mDNS, relays), Ed25519/X25519/ChaCha20-Poly1305,
  `did:chorus:<base58>` identities, typed messages incl. "endorsement". Alpha, idle. Group E2E, if
  ever needed, is already answered by anfs-3cvx (MLS, SLIM).
- **valpere/chorus**: a delegation mesh of plugins and skills across six CLIs (council, parallel
  review of `git diff HEAD`, second opinion, YES/NO/ABSTAIN vote). Idle; chorus-codes does the
  review pattern better.
- **chorus-engine** (npm, https://github.com/MuhibNayem/chorus-engine) and **horrible-gh/Chorus**:
  claims larger than the code; abandoned MVP. Ignore.
- Minor, one line: cote-star/agent-chorus (Rust, hands session transcripts across Codex, Claude,
  Gemini, Cursor; active, 15 stars), z-Zihan/Chorus (Tauri workspace for 14 CLIs, an E2E relay,
  no licence), faridani/chorus (spec → tickets → role agents in worktrees → PRs, SQLite, cost
  awareness; 14 stars), xarillian/chorus-llm (many agents on one llama.cpp model), sroomberg
  `chorus-relay` (shared OpenCode sessions), sphragis-oss/choragos (a coding orchestrator,
  near-name), and a dozen repos under 10 stars.

## 3. Close non-Chorus kin

### 3.1 Claude Code itself

The harness is absorbing coordination, one machine at a time
(https://code.claude.com/docs/en/agent-teams, `…/agent-view`, `…/cross-session-messaging`,
`…/remote-control`, `…/claude-code-on-the-web`, `…/claude-projects`, `…/channels`):

- **Agent teams** (experimental, `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`): a lead and teammates,
  a shared task list (`~/.claude/tasks/{team}/`, pending / in progress / completed, dependencies,
  file-locked claims), a JSON mailbox per agent; hooks `TeammateIdle`, `TaskCreated`,
  `TaskCompleted` (exit 2 rejects with feedback); teammates' permission prompts surface in the
  lead, and **a message from another agent can never answer a permission prompt**. One machine,
  one team per session, no resume.
- **Agent view** (preview): `claude --bg`, `claude agents`, a supervisor daemon, a worktree per
  background session; states working / needs input / idle / completed / failed / stopped;
  **`claude agents --json`** gives `state`, `status`, `waitingFor`.
- **Cross-session messaging**: a Unix socket per session on one machine; between machines relayed
  through Anthropic over Remote Control (held until the target reconnects). Inbound policy
  `crossSessionInbound` accept / hold / refuse, `isolatePeerMachines`, per-sender rate limits,
  duplicate drops, a queue cap of 50.
- **Cloud sessions, scheduled tasks, Projects** ("Waiting on you" in its Overview), **Channels**
  (MCP servers push events into a running session). Agent SDK: `maxTurns`, `maxBudgetUsd`
  (overshoots by a response: as anfs-3cvx found).

**Against anfs**: Claude-only, and across machines it goes through Anthropic's relay, not our
tailnet. It is the harness we wrap, so: interoperate (read its state, follow its rules), do not
rebuild what it gives one machine, and keep the bus for what crosses machines and harnesses.

### 3.2 Beads and Gas Town (the closest backlog)

https://github.com/gastownhall/beads (MIT, v1.4.0 2026-12-10) and
https://github.com/gastownhall/gastown (MIT).

- Beads: issues with hash ids (`bd-a1b2`, growing with the database; children `bd-a3f8.1.1`),
  types, priority 0-4, status open / in_progress / closed / deferred; blocking links (`blocks`,
  `parent-child`, `conditional-blocks`, `waits-for`) and non-blocking ones (`discovered-from`,
  `supersedes`, …). **Gates**: an issue that blocks until a condition holds: `gh:pr` merged,
  `gh:run` passed, `timer`, another repo's bead closed, **`human`** (`bd gate resolve`); `bd gate
  check --escalate`. Claims are **leases**: `bd ready --claim` (first claim wins), `bd heartbeat
  --ttl`, `bd reclaim`; `bd merge-slot` a mutex for conflict-prone work. Storage moved from JSONL
  in git to **Dolt** (JSONL is now an export), synced to `refs/dolt/data` on the code's own origin;
  conflict handling not documented.
- Gas Town: Mayor (the one you talk to), Polecats (workers), Witness (stuck-worker monitor),
  Deacon (patrol), **Refinery** (a per-repo merge queue with verification gates and bisection;
  workers never push to main); tmux, ~11 harness presets; multi-machine only through DoltHub
  federation (undocumented).

**Against chorus**: the same idea (the backlog is for agents, lives with the code, is synced by
git) taken toward a database. chorus keeps markdown that the person reads and edits, which Beads
gave up. Lift gates and claim leases; not the store.

### 3.3 Factory, and the rest

- **Factory** (https://docs.factory.com): Workstreams (an orchestrator records deliverables as
  tasks, a "Waiting on you" list, a shared folder of plans and findings, CI failures and review
  feedback routed to the agent that owns the PR, autonomy capped by org policy) and **Droid
  Computers** (machines in pools under a service account, capacity = machines × sessions each,
  everything through an **outbound-only daemon relay**). Proprietary, cloud-centred; no per-run
  budget found.
- **Firstmate**: evaluated in `records/op6dkcqdek-orchestrators-eval.md` and packaged; its token-free watcher
  that wakes the liaison is what `wsm listen` and goadesign's `chorus watch` also do.
- **MCP Agent Mail**: inboxes and threads plus **advisory file reservations** (globs, exclusive or
  shared, an optional pre-commit guard); its Rust rewrite cites git lock contention and SQLite pool
  exhaustion under many agents (a warning for anything that writes one git repo from many agents).
- **Codex cloud** (best-of-N attempts per task; named environments with a network allowlist),
  **Vibe Kanban** (review comments go straight into the agent's session; sunsetting), **Claude
  Squad**, **Conductor** (a workspace from an issue, a port per workspace), **Happy** (E2E relay to
  a phone), **Omnara** (now a self-hostable "managed agents" platform: per-machine daemon,
  outbound-only, per-tool run / ask / block policy): one-machine runners or remote controls. None
  is close.

## 4. Ideas to lift, and where each lands

| # | Idea | From | Lands in |
| --- | --- | --- | --- |
| 1 | **A voice's identity is (agent, host, space/cwd), apart from its connection**; liveness is derived from a heartbeat, never stored | Chorus-AIDLC `AgentInstance` vs `DaemonConnection` | anfs-m2a6 S1/S5 (roles per host and space), anfs-xfuc (section leader registers as a NATS micro service, anfs-3cvx 10) |
| 2 | **Session keys by purpose**: anfsd picks `--session-id` from `<item>:<purpose>` (dev, review, triage); resume continues the same purpose; a reviewer never resumes the developer's session | Chorus-AIDLC session anchors | anfs-f03d / anfs-6gjf (anfsd chooses the session id already, anfs-3cvx 7) |
| 3 | **Wake coalescing**: events for one key arriving while its run is queued or running fold into one follow-up run with a "since last time" preamble, not N runs | Chorus-AIDLC wake coalescing | anfs-f03d (dispatch's `queue`/`hold`), anfs-xfuc |
| 4 | **Why a run stopped, and what follows**: `interrupted` with reason `user` (manual resume), `crash` (automatic resume once, with a crash prompt), `shutdown` (resume at start); kill on a separate control path, two-stage | Chorus-AIDLC `interruptedReason` | anfs-f03d (A2A `canceled`/`failed` plus a reason; anfsd's adoption after restart) |
| 5 | **Messages: server-held read cursors, `send` returns the unread, one-line messages, an alert to the sender when unread after N minutes; another agent's message never answers an approval**; inbound accept / hold / refuse per space | goadesign/chorus; Claude Code cross-session messaging | anfs-basy (S3): durable consumer per role as the cursor, `message.delivered` as receipt, the 512-byte cap kept; anfs-yaem (approvals answered only by the person, already F6) |
| 6 | **A review's verdict as one structured line**: `VERDICT: PASS / PASS WITH NOTES / FAIL`, stable finding ids, mention only who acts next, no acks; optionally a reviewer of another vendor | Chorus-AIDLC reviewers' protocol; chorus-codes lineage | anfs-yaem (`verify:` before landing), the chorus skill's method (reviews and critiques as attachments) |
| 7 | **Typed waits on an item**: `needs:` beyond `person`: a PR merged, a CI run passed, another item done, a time; checked by a tool, escalated when stale; claims of work as leases with a heartbeat | Beads gates, `bd ready --claim`, `bd heartbeat` | stack/chorus FORMAT.md (`needs`, `after:`), anfs-m2a6 S2 (the one queue lists `needs: person` only; the rest are chorus's to check) |
| 8 | **Read Claude Code's own state rather than duplicate it**: `claude agents --json` (`waitingFor`) as a source of `agent.waiting`; its `TaskCompleted` exit-2 gate as chorus's gate where teams are used | Claude Code agent view, agent teams | anfs-m2a6 S1 (the wait role) and S2 |

Not lifted, noted: Factory's machine pools and outbound relay (our tailnet and leaf links already
give outbound-from-leaf; pools only matter with many identical hosts); Gas Town's Refinery merge
queue (anfs-yaem's landing is the same in small: fixed argv, ff-only; bisection only when traffic
asks); Agent Mail's file reservations (the lead-per-space rule covers it; revisit if two voices
collide in one repo); best-of-N (cost without a case).

## 5. What is distinct about anfs, and where it is behind

**Distinct** (no project surveyed has more than two of these):

- **Local-first, no central server**: every host whole on its own (its NATS, anfsd, spool,
  backlog clone); the hub only aggregates. Chorus-AIDLC, Factory, goadesign and Claude Code across
  machines all need one server, database or vendor relay.
- **Many machines over a self-hosted bus with a durable record**: NATS + JetStream star, JSONL as
  spool and record, a published event spec with layers. Nobody else has a record that outlives the
  tool.
- **The backlog is the person's documents in git**: markdown items with `needs: person` and
  `**Decided:**`, read by people and agents alike, progress from commit trailers. Chorus-AIDLC is
  Postgres; Beads moved to Dolt.
- **Spaces and layering**: ANFS → Roteoh → RWS → LGAT as spaces and layers on one bus, each with
  its own event namespace and publisher; the others know one project or one tenant.
- **Packages**: harnesses, skills, the bus and the agent tooling are ppm packages and stacks, on
  macOS and Debian; nobody else installs the harnesses they drive.
- **Spend guards**: per-event budgets, a daily ceiling, a pause flag and a breaker (anfs-f03d):
  almost absent elsewhere (only the Agent SDK's per-process cap).
- **An operations lane** (records/ov6mkzcl1q-operations.md): Chorus-AIDLC lists Operations as absent.

**Behind**:

- **Nothing runs end to end yet**: dispatch has never made a real run (anfs-f03d), messages are
  a spec (anfs-basy), always-on agents a draft. Chorus-AIDLC and goadesign ship weekly.
- **No board**: no web view of work with dependencies, presence and transcripts (Chorus-AIDLC's
  Kanban and DAG, goadesign's dashboard); the ui's map is "later" in anfs-m2a6.
- **No structured path from idea to tasks**: Chorus-AIDLC's elaboration rounds and proposals with
  task drafts that approval materialises; ours is a plan in prose and the person's chat.
- **Harness reach**: their daemon drives Codex, Kiro, TRAE, Pi; our dispatch drives Claude only.
- **One person, by design**: no tenancy, OIDC or permission matrix. Right for now; a gap if Roteoh
  ever runs chorus for a client team.

## 6. Naming and positioning (for anfs-j33t)

- "Chorus" is taken in our exact category twice over: **Chorus-AIDLC** (coding-agent harness,
  1.2k stars, npm `@chorus-aidlc/chorus`, CLI `chorus`, a "Chorus daemon") and **goadesign/chorus**
  ("teamwork for coding agents", npm `@goadesign/chorus`, Homebrew, MCP Registry, CLI `chorus`).
  Plus ZoomInfo's CHORUS and CHORUS.AI marks (USPTO serials 87068523, 90235256, 90178288; status
  unsure) and chorus.sh (Melty Labs' multi-LLM Mac app, 772 stars). AWS has let the name go.
- **The command collides on PATH**: our `chorus` in `~/.local/bin` and either project's `chorus`
  cannot both be installed without one shadowing the other. Low risk for the person today; real for
  anyone who installs anfs and one of them.
- **The vocabulary is still ours to use**: section, voice, section leader, *cori spezzati* are
  not used by any of them; the story (one person's machines singing as one) is distinct from
  theirs (a team's agents around a server).
- **Positioning**: not "a harness for agents" (crowded) but **a self-hosted backplane for
  one person's (later one team's) machines and agents: local-first, every host whole, a bus with a
  record, the backlog in git, spend guards**. ANFS stays the public name; chorus is the layer's
  internal name and the story.

## 7. Sources

- Chorus-AIDLC: https://github.com/Chorus-AIDLC/Chorus (`LICENSE.txt`, `README.md`,
  `docs/ARCHITECTURE.md`, `docs/DAEMON.md`, `docs/MCP_TOOLS.md`, `docs/AIDLC_GAP_ANALYSIS.md`,
  `docs/SPEC_LITE.md`, `prisma/schema.prisma`, `cli/event-router.mjs`, `cli/sse-listener.mjs`,
  `openspec/specs/daemon-wake-coalescing`, `…/daemon-interrupt-resume`, `…/team-review-routing`,
  `public/chorus-plugin/`), https://doc.chorus-ai.dev, releases v0.22.2-v0.24.1,
  https://github.com/Chorus-AIDLC/Chorus/commits/develop.atom
- AWS AI-DLC: https://aws.amazon.com/blogs/devops/ai-driven-development-life-cycle/,
  https://github.com/awslabs/aidlc-workflows
- https://github.com/goadesign/chorus, https://goa.design/chorus/
- https://github.com/chorus-codes/chorus, https://chorus.codes
- https://github.com/awslabs/distributed-multi-agent-collaboration (was awslabs/chorus)
- https://github.com/LyonMask/chorus, https://github.com/valpere/chorus,
  https://valpere.github.io/projects/chorus/, https://www.npmjs.com/package/chorus-engine,
  https://github.com/horrible-gh/Chorus, https://github.com/cote-star/agent-chorus,
  https://github.com/z-Zihan/Chorus, https://github.com/faridani/chorus
- https://trademark.justia.com/owners/zoominfo-converse-llc-4948859,
  https://github.com/meltylabs/chorus
- Claude Code: https://code.claude.com/docs/en/agent-teams, `…/agent-view`,
  `…/cross-session-messaging`, `…/remote-control`, `…/claude-code-on-the-web`, `…/routines`,
  `…/claude-projects`, `…/channels`, `…/agent-sdk/configuration`
- https://github.com/gastownhall/beads (`docs/core-concepts/sync-concepts.md`,
  `docs/multi-agent/coordination.md`), https://github.com/gastownhall/gastown
- https://docs.factory.com/docs/workstreams/overview, `…/droid-computers/overview`
- https://github.com/Dicklesworthstone/mcp_agent_mail, `…/mcp_agent_mail_rust`
- https://github.com/kunchenguid/firstmate; https://learn.chatgpt.com/docs/cloud;
  https://github.com/BloopAI/vibe-kanban, https://vibekanban.com/shutdown;
  https://github.com/smtg-ai/claude-squad; https://www.conductor.build/docs;
  https://github.com/slopus/happy; https://github.com/omnara-ai/omnara

**Unsure**: star counts where the API was rate-limited (read from repo pages); Chorus-AIDLC's
`develop` features (not read); goadesign's multi-host story beyond shared Redis; the `codex cloud`
CLI flags; Beads' Dolt conflict handling; the status of ZoomInfo's marks; release years for Gas
Town and Claude Squad.
