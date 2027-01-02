---
type: document
kind: research
created_at: "2026-12-17T01:16:05+08:00"
---

# Base44 vs anfs, today and on the roadmap: the research

Attachment of [anfs-a36l](anfs-a36l-evaluation-base44-vs-anfs-today-and-on.md). An evaluation, not a
product plan. Base44 read on 2026-12-17 from its site, docs, pricing page and changelog (and Wix's
press room); criticism from secondary sources, marked. anfs read from this repo, the installed
sources and cnfs's Partitia repo. Nothing installed, run or changed.

## 1. Base44 today

An AI app builder for people who do not write code: describe an app in chat, get a running
full-stack web app on Base44's hosting, with its database, auth, AI calls, email, payments and
agents built in. Acquired by Wix on 2025-06-18 (about $80M up front plus earn-outs to 2029; run as
a separate product):
https://www.nasdaq.com/press-release/wix-further-expands-vibe-coding-acquisition-base44-hyper-growth-startup-simplifies

### 1.1 Generation and the editing loop

- Stack: React on TanStack Start (Router + Vite), Tailwind, shadcn/ui; older apps React Router.
  Projects carry `@base44/sdk`, `@base44/vite-plugin` and a `wrangler.jsonc` (suggests Cloudflare;
  not stated). https://docs.base44.com/developers/app-code/overview/project-structure.md
- Chat modes: Build (acts at once), Discuss (questions and plans to approve; about 0.3 credits a
  message), Select (click an element in the preview; manual style edits free), a two-model
  compare at 2x. https://docs.base44.com/Building-your-app/AI-chat-modes.md
- Version history (preview, restore, publish an old version; "Revert this" per prompt); Enterprise
  adds data version history. https://docs.base44.com/Getting-Started/app-editor-overview
- Models: Auto and Base44's own "Base 1", plus current Anthropic, OpenAI and Google models; manual
  choice and effort levels from the Builder plan. The list changes almost weekly.
- Base Code (late 2026): the same chat pointed at an existing GitHub repo, changes as pull
  requests, no Base44 backend added. https://docs.base44.com/Getting-Started/base-code.md

### 1.2 The built-in backend

https://docs.base44.com/developers/backend/overview/features.md

- Entities: a MongoDB-compatible, schemaless store, realtime subscriptions, row- and field-level
  security. Size caps per plan from 2026-10-18 (200 MB an app on Free).
  https://docs.base44.com/developers/backend/resources/entities/security.md
- Auth: email and password; Google, Microsoft, Facebook, Apple; custom SSO providers; workspace
  SSO and SCIM on Business and Enterprise.
- Core integrations: InvokeLLM, GenerateImage, UploadFile (public and private, signed URLs),
  SendEmail, ExtractDataFromUploadedFile; custom integrations from an OpenAPI spec, proxied.
  https://docs.base44.com/developers/references/sdk/docs/type-aliases/integrations.md
- Backend functions: TypeScript on Deno, an HTTP endpoint each (webhooks), a service role; about 1
  integration credit per 100 runs.
  https://docs.base44.com/developers/backend/resources/backend-functions/overview.md
- Actors (newer): live shared sessions with WebSocket messaging, storage and scheduled work.
- OAuth connectors and a catalog; on every plan since 2026-11-11.
  https://docs.base44.com/Integrations/Connectors.md
- Secrets in app settings, `Deno.env.get()`. Payments: Stripe checkout; PayPal from 2026-11-10.
- MCP both ways: App MCP exposes a published app's data, agents and tools to Claude, ChatGPT,
  Cursor and others; Base44 MCP lets an outside assistant build apps; custom MCP servers connect.
  https://docs.base44.com/Integrations/app-mcp.md

### 1.3 Hosting

- One-click publish; custom domains with automatic HTTPS from Starter (a free domain for a year on
  annual plans). The docs say SPA hosting without SSR, which sits oddly with the TanStack Start
  default (the docs look mid-migration).
- SEO controls, an "AI visibility" test, built-in analytics with session recordings, a Google
  Analytics connector.
- Mobile: iOS and Android web-view wrappers of the published app (store files from Builder; App
  Store upload without a Mac from 2026-12-14). Not native code.
  https://docs.base44.com/documentation/building-your-app/preparing-your-app-for-app-stores.md
- Environments: the CLI knows branches and the changelog a protected main; no documented dev/prod
  split of data was found (unverified).

### 1.4 Agents and automations

- In-app AI agents, built through chat, that update records, trigger workflows and call tools.
  https://docs.base44.com/Building-your-app/AI-agents
- Automations, scheduled or on events (failing ones paused; a 5-minute minimum interval in a
  developer reference), about 1 credit per 10 steps.
  https://docs.base44.com/Building-your-app/Scheduling-tasks
- Superagents (2026): standalone agents described in plain language, on triggers and schedules,
  with memory, in sandboxes; channels WhatsApp, Telegram, iMessage, LINE, Slack; a skills
  marketplace, outbound webhooks, agent-to-agent connections (2026-12-01), publishing apps with
  approval (2026-11-21).
  https://www.wix.com/press-room/home/post/base44-launches-superagents-making-autonomous-ai-agents-accessible-to-anyone,
  https://docs.base44.com/superagents/connecting-channels.md, https://docs.base44.com/changelog/product.md

### 1.5 Code, export and lock-in

- Two-way GitHub sync from Builder (automatic, cannot be paused; entities, agents, functions and
  config in the repo); GitLab and GitHub Enterprise Cloud from 2026-12.
  https://docs.base44.com/developers/app-code/local-development/github.md
- A `base44` CLI (beta): create, dev (a local backend for development), deploy, entities push,
  functions deploy and pull, secrets, connectors, `eject`, and importing Claude Code or Codex
  sessions. https://docs.base44.com/developers/references/cli/commands/introduction.md
- The backend is not portable: `eject` makes a new Base44 backend with "an empty database. Your
  entity schemas are copied, but not your data".
  https://docs.base44.com/de/developers/references/cli/commands/eject.md
  No self-hosting. Secondary: data leaves as CSV per table; secrets and password hashes cannot.
  https://www.superblocks.com/blog/migrate-from-base44
- Net: the frontend is ordinary React; everything behind it is Base44's.

### 1.6 Pricing and target user (observed 2026-12-17)

https://base44.com/pricing, https://docs.base44.com/Account-and-billing/Billing-and-plans.md,
https://docs.base44.com/Account-and-billing/Credits.md

| Plan | $/month, annual | Message credits | Integration credits | Unlocks |
|---|---|---|---|---|
| Free | 0 | 25 (5 a day) | 100 | 5 public apps |
| Starter | 16 | 100 | 2,000 | private apps, code edits, custom domain |
| Builder | 40 | 250 | 10,000 | GitHub sync, model choice, workflows, store files |
| Pro | 80 | 500 | 20,000 | |
| Elite | from 160 | sized (changed 2026-12-15) | sized | |
| Business, Enterprise | custom | chosen | chosen | SSO, SCIM, audit logs, data residency, IP allowlists, static IPs, no training |

Monthly billing is about 25% more (secondary). Credits are per workspace, reset monthly, no
rollover, no top-ups any more, no refunds for the AI's mistakes; when integration credits run
out, backend functions stop. Target: non-developers, solo founders, SMB internal tools, moving up
to enterprises through Business, Base Code and Superagents.

### 1.7 What people criticise

- Security: Wiz (July 2025) found undocumented registration and OTP endpoints letting anyone with
  a public `app_id` join a private app, bypassing SSO; fixed within a day.
  https://www.wiz.io/blog/critical-vulnerability-base44. A May 2026 report on 5,000+ AI-built apps
  leaking data names several builders, Base44 among them. https://oecd.ai/en/incidents/2026-05-07-1210
- Credit burn in debugging loops: fixes the agent claims that do not show, regressions, credits
  drained; refund and cancellation friction (secondary: https://www.trustpilot.com/review/base44.com,
  https://www.morphllm.com/base44-review).
- Lock-in (1.5); paid migration services exist, which says enough.
- Reliability: outages and failed Google sign-ins reported (secondary, partly undated).
- Scale: a schemaless store with size caps per plan.

### 1.8 Peers, for what is table stakes

| | Backend | Hosting | Code | Agents |
|---|---|---|---|---|
| Lovable | Lovable Cloud (Supabase underneath) or your own Supabase | Lovable | two-way GitHub | automations, jobs, workflows, an AI gateway |
| Bolt.new | Bolt Cloud or your own Supabase | bolt.host, custom domains | zip, GitHub | none found |
| Replit Agent | Postgres per app, dev and prod databases apart | Replit Deployments | a full container workspace, git | Agent 4, parallel agents, 24/7 automations |
| v0 (Vercel) | none of its own: Neon, Supabase, Upstash via the Marketplace | Vercel | two-way GitHub, the most portable | API and MCP |

Sources: https://docs.lovable.dev/features/cloud, https://support.bolt.new/cloud/bolt-cloud,
https://docs.replit.com/features/data-and-storage/development-and-production, https://v0.app/docs/databases

Table stakes in 2026: chat to a full-stack React/TypeScript app; a plan or discuss mode; click to
edit; version history; model choice; a managed database, auth and storage; serverless functions
and secrets; instant hosting with custom domains; two-way GitHub; an LLM gateway for the app's own
AI features; scheduled jobs; Stripe-style payments; MCP; credits. Converging: dev and prod
environments, agents on messaging channels, store wrappers, a CLI with local dev, enterprise SSO,
SCIM and audit.

## 2. anfs now and on the roadmap

Read on 2026-12-17 from this repo (ROADMAP.md, DELIVERABLE.md, AGENT-NATIVE.md, `records/kwby7lxkjb-cim-eval.md`,
the units named below), the installed sources (`~/.local/share/anfs/sources/{core,stack,rws,cnfs,lgat}`)
and cnfs's Partitia repo (`~/spaces/cnfs/partitia/partitia`: ROADMAP.md, ARCHITECTURE.md). The spaces
have no top-level CLAUDE.md on this machine; their roles come from the global context and the docs.

### CIM and CTM, as the docs define them

- **cim** (`stack/cloud-infrastructure-manager`, 0.5.0): a site's own cloud from metal to services,
  converged in layers over one site directory: devices (nmap, PiKVM, Ventoy, preseed), hosts and
  cluster (Ansible), network and services (OpenTofu kinds: `vyos`, `telemetry`, `cloud-vm`; provider
  bpg/proxmox only). A gate: a layer applies only when every entry below is `ok`. `records/kwby7lxkjb-cim-eval.md`'s
  maturity table: devices and hosts used for real; node convergence not written; cluster asserts only;
  network and services tested against stand-ins, never applied for real. Brought to anfs's conventions
  2026-12-15 (detail views, `--json`, lock, bus events `io.anfs.site.*`, the multi-member apply bug).
- **ctm**: not built; named only in cim's files. Inferred in cim-eval: the tenant operator, a tenant's
  slice of a site (supernet, router leg and NAT, telemetry, its own Proxmox token, quotas), with
  deploy (`records/mgjj62c0y0-deploy.md`, "pdm", paused) becoming ctm's deployments.
- **Where they sit**: DELIVERABLE.md puts cim and ctm in **ANFS 1.1** ("the cloud and its tenants (RWS
  builds on them)"); ROADMAP step 8. The cim/ctm/deploy/metal boundary, the node and cluster plays and
  ctm itself wait for the person.

So "CIM and CTM done" means: a Proxmox-based private cloud on owned hardware, with per-tenant network
slices, VMs from pmm images and containers from pcm, converged by OpenTofu/Ansible with a status gate
and events on the bus. That is IaaS for an operator (RWS), not a PaaS for an app.

### The layers, and what each has today

| Layer | What it is | State (2026-12-17) |
|---|---|---|
| core (anfs) | ppm/psm/wsm, pcm (containers), pmm (VMs and images), events, anfsd, the bus (NATS + JetStream), anfs-ui | 1.0 milestones M1-M6 nearly done or done; M7 (chorus) designed, part built; M8 started |
| stack | tools and packages on core: vsm/fnox (secrets), cim, chorus, harness packages (claude, opencode, pi, antigravity, hermes, herdr), pcm container definitions | containers: postgres, valkey, authentik, glitchtip, telemetry (OTel collector, Tempo, Grafana), traefik, cloudflared, n8n, penpot, dockge, netboot, dnsmasq |
| cnfs (Partitia) | Rails engines every cnfs app builds on (support, dev, telemetry, tenanted, iam, cognito, ui), the `cnfs` CLI, recipes and an engine catalog/resolver | D0-D6 done (generate an app from a recipe, provision its pcm services, sign in through Authentik, traces in Grafana, errors in GlitchTip); D6.5 partly; D7 production deploy not designed; services S1-S9 (roles, invites and email, jobs, audit, API tokens, logs, storage, data lifecycle, bus gem) open |
| RWS | the virtual cloud provider; a `backplane` stack (PiKVM, Ventoy, ...) | built on cim/ctm (ANFS 1.1) |
| LGAT | the first tenant: a Rails admin app and Solana programs; docs vault mid-bootstrap | spikes; ytez (errors to backlog) is its ops pilot |

### Units relevant to a Base44 comparison

- **deploy** (paused; anfs-nrjj targets and provider contract, anfs-cajq proxmox provider,
  anfs-2hxg deployments over OpenTofu, all `ready`): targets, providers, publications, deployments.
  cnfs's requirements for production deploy are anfs-40le (provisioning parity with pcm, one app
  definition many footprints, pcm-style scriptable commands, secrets from the space, wildcard DNS and
  TLS, data-aware releases, observability everywhere, a skill).
- **pcm** (active): Compose projects anywhere, service binding (`x-pcm.depends_on`, `pcm provision`
  printing KEY=VALUE), ingress through Traefik (`*.localhost`), **edges** (`~/.config/pcm/edges.yml`:
  `cloudflare-tunnel` publishes a service under a real domain with DNS and a tunnel), `pcm run`.
  Image push (machines/05) decided, not built.
- **machines / machine-images** (pmm): VMs on qemu or tart from a `pmm.yml`, cloud-init (Linux half),
  images with provisioners; anfs-j9p7 a VM per organization (done).
- **agents** (anfs-6gjf dispatch, anfs-f03d dispatch end to end with budgets and a breaker, `ready`,
  needs the person; anfs-xfuc always-on agents per host, draft): anfsd starts headless runs from bus
  events under a sandbox; today 0 rules load on mbp2 and no run has ever happened.
- **operations** (active; anfs-ytez the pilot, draft): errors and alerts from GlitchTip/Grafana become
  `io.anfs.ops.*` events; an agent triages into the app's backlog; action levels 0-3 under policy.
- **secrets / vsm** (M5 built): fnox over 1Password or Bitwarden, `meta.fnox.wrap`; anfs-c3tc agent
  credentials by proxy (draft).
- **remote-agents** (active): tailnet (tsm), herdr mobile; anfs-ceeb owners as tags and NATS accounts
  (draft, needs the person); anfs-wliw one bus.
- **website** (active): anfs.io not deployed; anfs-ernu, anfs-mu2l, anfs-yctw ready (Cloudflare,
  OpenTofu, Workers).
- **toolkit-api / the ui**: anfs-ui (a local web ui over the toolkit and the bus) with an Items plugin
  (anfs-skck done: a Linear-style view of chorus items); anfs-zj4i operational views (idea).
- **foundation**: anfs-glhg usage telemetry with opt-out (idea).
- **AGENT-NATIVE.md, "Beyond the dev host"**: the CloudEvents envelope is the contract into production;
  a cnfs gem implements it in Rails apps (Partitia S9); bridges between buses; a tenant in a production
  app is a space.

## 3. The capability matrix

Gap: none, small (a configuration or one plan away), medium (a unit's open plans), large (no plan,
or a product of its own). "Not a goal" marks what anfs's own goals (DELIVERABLE.md, RWS, LGAT)
do not ask for.

| Base44 capability | Base44 | anfs now | anfs roadmap | Gap | Notes |
|---|---|---|---|---|---|
| Prompt to app | chat builds a React app with a backend | the harnesses (Claude Code, OpenCode, Pi) with skills; `cnfs new <recipe>` generates a Rails app on Partitia's engines | Partitia D6.5 recipe builder (an agent skill: describe the app, get a recipe) | small for a developer, large for a non-developer | anfs generates from recipes and templates, not from a blank page: fewer surprises, no chat UX |
| Plan before building; versions; rollback | Discuss mode, version history, revert per prompt | chorus items (spec, plan, questions), git, `anfs work` jobs and worktrees | chorus 03-08, anfs-skck's ui | none | stronger: plans and decisions are durable records, not a chat |
| Click-to-edit visual mode | Select mode in the preview | none | none | large | not a goal |
| Frontend | React, Tailwind, shadcn | Rails, Phlex and RubyUI (partitia-ui, D9), shadcn tokens | partitia-ui screens for S1, S2 | none | a different, deliberate stack |
| Database | schemaless, realtime, RLS, data editor | Postgres and Valkey as pcm services; SQLite or a database per tenant (partitia-tenanted) | D7 settles SQLite vs Postgres | small | no data editor or admin console beyond the tenant console |
| Auth, SSO, roles | email, social, SSO, SCIM | Authentik through partitia-iam and -cognito, sign-in proven (D6) | Partitia S1 roles and permissions, S2 invitations | medium | the IdP is stronger than Base44's; roles are the gap |
| File storage | public and private uploads, signed URLs | none | Partitia S7 (Garage or MinIO, tenant-separated keys) | medium | |
| AI calls from the app | InvokeLLM, GenerateImage, extraction, metered | none at app level; agents' credentials by fnox | anfs-c3tc (credentials by proxy) is the nearest | medium | no item; an LLM gateway service (keys, budgets, traces) is missing |
| Email | SendEmail | none | Partitia S2 (a mailer; Mailpit in dev) | medium | production delivery not planned |
| Payments | Stripe, PayPal | none | "left to apps: billing" (Partitia); LGAT settles on Solana | large | not a goal |
| Backend functions, webhooks | Deno functions with endpoints | the Rails app itself; n8n as a pcm service | operations' webhook receiver (anfs-ytez) | none | a framework app needs no function runtime |
| Secrets | per-app settings | vsm over fnox, 1Password or Bitwarden, `meta.fnox.wrap` (M5) | anfs-40le item 4: secrets delivered to production | small | stronger locally; the production path is unplanned |
| Connectors, OAuth catalog | catalog plus OpenAPI imports | n8n | none | large | not a goal |
| One-click hosting | publish to Base44's hosting | pcm with Traefik on `*.localhost`; pcm edges (`cloudflare-tunnel`) publish a service under a real domain from any host | deploy (paused: anfs-nrjj, anfs-cajq, anfs-2hxg), cim and ctm (ANFS 1.1) | large | the core gap: nothing puts an app on a target other than the host it was built on |
| Custom domains, TLS | from Starter | Cloudflare edges, a domain per service | anfs-40le item 5: wildcard DNS and TLS for tenant subdomains | medium | |
| Environments | branches; data split unverified | pcm locally, the cnfs testbed | deploy's targets | medium | |
| Analytics, telemetry | built-in analytics, session recordings | OTel collector, Tempo and Grafana, GlitchTip (stack containers), partitia-telemetry | operations (anfs-ytez); Partitia S6 logs and metrics; anfs-glhg | small | stronger for operations; no product analytics |
| In-app agents | agents over the app's data | none in apps | Partitia S9 (the bus gem); AGENT-NATIVE.md "Beyond the dev host" | medium | the design is ahead of Base44's; nothing built in an app |
| Automations, schedules | scheduled and event workflows | anfsd dispatch rules (none load today), n8n | anfs-f03d (dispatch end to end), anfs-xfuc (timers and a resident daemon), Partitia S3 jobs | medium | |
| Autonomous agents on channels | Superagents: WhatsApp, Slack, iMessage | headless runs under a sandbox; herdr mobile; `chorus notify` | anfs-xfuc, remote-agents, anfs-ceeb | medium | anfs's agents work on machines and repos; Base44's chat with end users |
| MCP | App MCP and Base44 MCP | the harnesses consume MCP | none | small | an app's or the toolkit's MCP server has no item |
| Code export, lock-in | frontend portable; backend and data not | everything is git, open formats, owned hardware | | none | anfs's strongest column |
| CLI and local dev | `base44` CLI (beta), local backend | the toolkit's whole surface: one CLI grammar, `--json`, `anfs tool check` (M1) | cli 03-05 | none | |
| Mobile apps | web-view wrappers | none | none | large | not a goal |
| Enterprise: SSO, SCIM, audit, data residency | Business and Enterprise | Authentik; every tool run an event (M6); owned hardware | Partitia S4 audit; anfs-ceeb owners and accounts | small | residency is free when the hardware is yours |
| Multi-tenancy | workspaces | partitia-tenanted (database per tenant); cim's tenant supernets | ctm (ANFS 1.1) | medium | tenancy at both the app and the infrastructure layer, by design |
| Spend controls | credits, no rollover | none | anfs-f03d: budgets, a daily ceiling, a pause flag, a breaker | small | |
| Backups, data lifecycle | 28-day backups on Business | none | Partitia S8; anfs-40le item 6 | medium | |

## 4. Where anfs is structurally stronger

- **No lock-in by construction.** Base44's backend cannot leave (eject copies schemas, not data);
  anfs's whole stack is git, open formats and open-source services on hardware the owner holds.
  Data residency and "excluded from model training" are Enterprise features at Base44 and
  defaults here.
- **Agents on the bus, with a record.** Every tool run is a CloudEvent in a durable log and on
  NATS; a published spec (anfs-io/events v1.2.0); identity per space; dispatch with budgets and a
  breaker designed. Base44's agents are inside one app; anfs's spec reaches from the dev host into
  production apps (Partitia S9) and across organisations (bridges, anfs-ceeb's accounts).
- **Operations as a loop, not a dashboard.** Errors and alerts become events, an agent triages
  them into the app's backlog, action levels under policy (records/ov6mkzcl1q-operations.md). Base44 has
  analytics and auto-paused automations; nothing closes the loop to the code.
- **Work is written down.** chorus's items, decisions and questions are what Base44's Discuss
  mode is ephemerally; they survive sessions and harnesses.
- **Local-first and multi-harness.** The same toolkit on a Mac, a Linux box, a VM, a Pi; Claude
  Code, OpenCode, Pi and others; models chosen per tool. Base44 is one hosted editor.
- **The whole stack, down to metal.** cim converges a site from devices to services; Base44 rents
  someone else's.

## 5. Where anfs is far behind

- **The non-developer.** There is no surface for someone who does not use a terminal: no chat
  builder, no preview pane, no click-to-edit, no hosted sign-up. anfs-ui runs on localhost and
  shows the toolkit and items, not an app being built. This is the product Base44 is.
- **The generation loop.** Base44 goes from a sentence to a running app with data in minutes.
  anfs goes from a recipe to a generated Rails app with sign-in and traces (cnfs D6), which is a
  better skeleton, but the loop "describe, generate, preview, iterate" exists only as a developer
  in a harness.
- **Instant hosting.** Base44 publishes in one click with a domain and TLS. anfs runs apps on the
  host that built them; the cloudflare-tunnel edge can put a local service on a real domain, but
  there is no deploy to a target, no ctm, and cim's network and services layers have never been
  applied for real (records/kwby7lxkjb-cim-eval.md).
- **Batteries for apps.** Base44's SDK gives every app LLM calls, email, uploads, payments and
  connectors on day one. Partitia's S1-S9 (roles, invites and email, jobs, audit, API tokens, logs,
  storage, lifecycle, the bus gem) are all open, and nothing offers an app an LLM.
- **Agents actually running.** The dispatch path has never started a run on mbp2 (anfs-f03d's
  finding: 0 rules load). Base44's agents and automations run for paying users today.

## 6. What a Base44-like product on anfs would minimally need

Not a proposal: the shortest path, to measure the distance. By layer, bottom up.

1. **RWS (infrastructure):** cim's network and services applied for real on the site; ctm's
   first cut (a tenant: network slice, token, quota); a public edge per tenant (wildcard DNS and
   TLS). Roadmap: ROADMAP step 8, ANFS 1.1, anfs-40le item 5.
2. **anfs (deploy):** one app definition to a target: `deploy` folded into ctm's deployments
   (cim-eval's recommendation), image push (machines/05), secrets delivered at run time, releases
   with migrations and rollback. Roadmap: anfs-nrjj, anfs-2hxg, anfs-cajq, anfs-40le items 1-6.
3. **cnfs (the app platform):** Partitia S1 (roles), S2 (email), S3 (jobs), S7 (storage), an LLM
   service for apps, and S9 (the bus gem, so an app's agents are on the bus); the testbed's CI as
   the proof that generated apps stay green.
4. **The generation loop:** the D6.5 recipe builder as a headless agent run (dispatch, anfs-f03d)
   that takes a description, picks a recipe, generates, runs `cnfs smoke`, deploys to a preview
   target and reports the URL. This is buildable from parts already designed.
5. **The product surface (the large one):** a hosted chat and preview UI, sign-up, per-user
   tenants, metering and billing, a moderation and abuse story, and an SDK-level security review
   (Base44's own incident shows where builders fail). None of it is on any roadmap, and it is the
   part that makes Base44 Base44.

Steps 1-4 serve anfs's own goals whether or not 5 is ever built: they are how LGAT gets to
production and how RWS gets its first tenant.

## 7. Verdict

anfs is doing well on what it set out to do, and the person's intuition is half right.

- **Right:** with cim and ctm done, anfs has the parts Base44 hides: owned infrastructure,
  tenants, a generated app platform with real identity and telemetry, agents on a bus with
  budgets, and an operations loop. Several of those (portability, the event contract, ops triage
  into a backlog, residency) are ahead of Base44 in design.
- **Not yet right:** "almost everything" overstates it. Three things between anfs and any hosted
  app, Base44-like or not, are missing or unproven: deploying an app to a target (the deploy unit
  is paused, ctm unwritten, cim's upper layers never applied), app-level services (email, storage,
  roles, an LLM for apps), and agents actually running unattended (dispatch has never fired).
  The fourth gap, the non-developer UX, is the whole of Base44's product and is not anfs's goal.
- **Shape of the lead:** anfs is a toolkit and a platform for developers and their agents; Base44
  is a product for people who will never see the code. anfs is ahead on depth and openness, behind
  on reach. For anfs's goals (ANFS 1.0's sentence, RWS, LGAT) the gaps that matter are the first
  three, and all three already have homes in the roadmap: the risk is ordering, not direction.
- **One thing Base44 teaches:** its weakest points (credit burn in debugging loops, lock-in, an
  auth bypass) are exactly where anfs's choices (budgets and breakers, git and open formats,
  Authentik rather than a home-made auth) are deliberate. Keep them.
