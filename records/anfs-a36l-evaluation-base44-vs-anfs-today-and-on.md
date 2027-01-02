---
type: item
id: anfs-a36l
title: "Evaluation: Base44 vs anfs today and on the roadmap (a sanity check, not a product plan)"
kind: plan
state: done
unit_id: i1bzyccu4i
created_at: "2026-12-17T01:09:10+08:00"
closed_at: "2026-12-17T01:22:38+08:00"
generated: {by: claude-code, at: "2026-12-17T01:09:09+08:00"}
---

# Evaluation: Base44 vs anfs today and on the roadmap (a sanity check, not a product plan)

## Spec

The person, 2026-12-17 ("big idea 11"): with CIM and CTM done we would have cloud infrastructure, agents and telemetry: nearly what a Base44-style AI app builder needs. Not a plan to build one: an evaluation to sanity-check where anfs stands. What Base44 offers today; the gaps between it and anfs now and on the roadmap.

The research, with sources: [the research](anfs-a36l-evaluation-base44-vs-anfs-today-and-on.research.md)
(Base44 and its peers from primary sources, 2026-12-17; anfs from this repo, the sources and
Partitia's ROADMAP). "CIM and CTM" are cim (stack's cloud-infrastructure-manager: a site's cloud
from metal to services) and ctm (the tenant operator, not built), ANFS 1.1 (DELIVERABLE.md,
`records/kwby7lxkjb-cim-eval.md`).

## Verdict

Base44 (Wix since 2025) is a hosted product for non-developers: chat to a React app with its own
schemaless database, auth, LLM calls, email, uploads, payments, Deno functions, one-click hosting
with domains, in-app agents, automations and Superagents on WhatsApp and Slack, two-way GitHub,
on monthly credits. Its backend and data cannot leave.

anfs is doing well on its own terms and is half right about "almost everything". Ahead in design:
no lock-in (git, open formats, owned hardware), agents and every tool run on one event bus with a
published spec, operations as a loop from errors to a backlog, residency by default. Not there yet,
for any hosted app and not only a Base44: an app cannot be deployed to a target (deploy paused,
ctm unwritten, cim's network and services never applied for real), cnfs apps lack email, storage,
roles and an LLM (Partitia S1-S9 open), and dispatch has never started an unattended run. The
non-developer surface (chat builder, preview, click-to-edit, sign-up, billing) is the whole of
Base44's product and none of anfs's goals. The gaps that matter all have homes in the roadmap: the
risk is order, not direction.

## The matrix, short

Gap sizes; the full table, with notes and item ids, is the research's section 3.

| Base44 capability | anfs now | anfs roadmap | Gap |
|---|---|---|---|
| Prompt to app | harnesses with skills; `cnfs new <recipe>` | Partitia D6.5 recipe builder | small (developer), large (non-developer) |
| Plan, versions, rollback | chorus items, git, jobs | chorus 03-08 | none |
| Visual click-to-edit | none | none | large, not a goal |
| Database | Postgres, Valkey, SQLite per tenant | Partitia D7 | small |
| Auth, SSO, roles | Authentik via partitia-iam and -cognito | Partitia S1, S2 | medium |
| File storage | none | Partitia S7 | medium |
| LLM calls from apps | none | no item | medium |
| Email | none | Partitia S2 | medium |
| Payments, connectors catalog | none (n8n) | none | large, not a goal |
| Functions, webhooks | Rails, n8n | anfs-ytez's receiver | none |
| Secrets | vsm, fnox (M5) | anfs-40le item 4 | small |
| One-click hosting | pcm, Traefik, cloudflare-tunnel edges | anfs-nrjj, anfs-2hxg, anfs-cajq; cim, ctm | large |
| Custom domains, TLS | Cloudflare edges | anfs-40le item 5 | medium |
| Telemetry, analytics | OTel, Tempo, Grafana, GlitchTip | anfs-ytez, Partitia S6, anfs-glhg | small |
| In-app agents | none | Partitia S9 | medium |
| Automations, schedules | dispatch rules (none load), n8n | anfs-f03d, anfs-xfuc, Partitia S3 | medium |
| Agents on chat channels | herdr mobile, `chorus notify` | anfs-xfuc, anfs-ceeb | medium |
| MCP exposure | none | none | small |
| Code export, lock-in | all git, owned infra | | none (ahead) |
| CLI, local dev | the toolkit (M1) | cli 03-05 | none (ahead) |
| Mobile wrappers | none | none | large, not a goal |
| Enterprise SSO, audit, residency | Authentik, events (M6), own hardware | Partitia S4, anfs-ceeb | small |
| Multi-tenancy | partitia-tenanted; cim supernets | ctm | medium |
| Spend controls | none | anfs-f03d budgets and breaker | small |
| Backups, data lifecycle | none | Partitia S8, anfs-40le item 6 | medium |

## The top 5 gaps for anfs's own goals

Whether or not anything Base44-like is ever built: these stand between LGAT and production and
between RWS and its first tenant.

1. **An app deployed to a target.** Nothing puts an app anywhere but the host that built it.
   Lands in: deploy (anfs-nrjj, anfs-2hxg, anfs-cajq, paused) folded into ctm's deployments as
   `records/kwby7lxkjb-cim-eval.md` recommends; cnfs's requirements are anfs-40le items 1-4 and 6.
2. **cim proven and ctm started.** cim's network and services layers have only met stand-ins; ctm
   is a name. Lands in: ROADMAP step 8 (waiting for the person); proposed new: a plan for ctm's
   contract with cim (a tenant layer, outputs per kind, a ctm-scoped token: cim-eval's step 4).
3. **Agents that run unattended.** The bus and the spec exist; dispatch has never started a run.
   Lands in: anfs-f03d (ready, needs the person), then anfs-xfuc and the operations pilot anfs-ytez.
4. **App services for cnfs apps, an LLM among them.** Roles, email, storage, jobs and the bus gem
   are Partitia S1-S3, S7, S9; nothing gives an app (or a tenant's agents) model access with keys,
   budgets and traces. Lands in: Partitia's ROADMAP for S1-S9; proposed new (agents unit): an LLM
   service for apps and agents, next to anfs-c3tc's credentials proxy and anfs-f03d's budgets.
5. **A public edge for tenants.** Wildcard DNS and TLS for tenant subdomains, and the first thing
   anfs itself serves in public. Lands in: anfs-40le item 5; anfs.io's own deploy (anfs-yctw,
   anfs-mu2l, anfs-ernu, ready) as the first proof that anfs puts something on the internet.

## Questions

**Decided:** (the person, 2026-12-17: yes to all four recommendations below)

1. Make ANFS 1.1's done-criterion one end-to-end test: a cnfs app from a recipe, live at a public
   URL on an RWS tenant, with telemetry and the operations pilot triaging its errors?
   Recommendation: yes; it orders gaps 1-5 by itself and is what "the cloud and its tenants" means
   in practice. DELIVERABLE.md would gain the line.
2. Settle the cim / ctm / deploy boundary as `records/kwby7lxkjb-cim-eval.md` recommends (deploy becomes ctm's
   deployments, not a fourth tool), so gap 1 has one home? Recommendation: yes, now; it is already
   ROADMAP step 8's first open point, and this evaluation adds the reason.
3. Create the two proposed items (ctm's contract with cim; an LLM service for apps and agents)?
   Recommendation: yes for ctm's contract (unit deploy until ctm has its own); the LLM service as
   an idea only, until anfs-f03d's budgets exist.
4. Keep the non-developer surface (chat builder, preview, click-to-edit, sign-up, billing) out of
   scope, with the Partitia D6.5 recipe builder as the furthest anfs goes toward generation?
   Recommendation: yes; a recipe builder run as a dispatched agent that ends in a preview URL is
   the developer's version of Base44's loop, and costs little once gaps 1, 3 and 5 are closed.
- 2026-12-17, **Decided:** (the person) yes to all four: ANFS 1.1's done-criterion is one
  end-to-end test (a cnfs app from a recipe, live on an RWS tenant, with telemetry and error
  triage); the cim/ctm/deploy boundary settles as cim-eval.md recommends (deploy becomes ctm's
  deployments); file ctm's contract with cim as an item, and the LLM service for apps and agents
  as an idea until anfs-f03d's budgets are proven; the non-developer surface stays out of scope
  (Partitia's recipe builder is the furthest toward generation).

## Log

### 2026-12-17

- state: draft → done (claude-code)
