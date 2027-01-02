---
type: item
id: anfs-mwz3
title: "Evaluate: Orca (orca.dev) vs anfs (gaps, lift, incorporate)"
kind: plan
state: draft
unit_id: 65cb1y2n5d
needs: 
name: fox
created_at: "2026-12-17T17:54:06+08:00"
generated: {by: claude-code, at: "2026-12-17T17:52:38+08:00"}
---

# Evaluate: Orca (orca.dev) vs anfs (gaps, lift, incorporate)

**Was needed from the person (decided below):** 
## Spec

The person, 2026-12-17: review orca.dev and compare it to anfs: the gaps, what we can lift, and
whether we could incorporate it. Focus: gaps, lift, incorporate.

## Plan

The research, with sources and what is unsure:
[the research](anfs-mwz3-evaluate-orca-orca-dev-vs-anfs-gaps-lift.research.md).

**Verdict: integrate it as an optional front end, adopt nothing into core, lift six ideas; it
already ships much of the agent layer we are designing.** Orca (Stably AI, YC, MIT, TypeScript
and Electron, created 2026-03, daily releases, 22.7k commits in 90 days) is a desktop IDE that
runs any CLI agent in parallel worktrees, with a CLI, a headless server, mobile apps,
orchestration, schedules and Slack/GitHub/Linear bots. Our assumption that coordination, always-on
agents, triggers and the phone were ours to build is half wrong: Orca has them working, at a
pace we will not match. Our ground is underneath (packages on macOS and Debian, the bus with a
record across hosts, the backlog in git, approvals and spend guards on by default, no hosted
dependency), which is where `records/op6dkcqdek-orchestrators-eval.md` already put front ends. Its weak
points for us: bots and the relay need Orca Cloud (closed connector service), telemetry and Full
access are on by default.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| The app as a front end | Desktop IDE, chat or terminal, any CLI agent | Firstmate, herdr (firstmate-foundation, remote-agents) | large, not a goal | **integrate** | a front end over our installed harnesses, scored on the orchestrator contract |
| Parallel worktrees | `orca.yaml` setup/archive, `.worktreeinclude`, shared dirs | `anfs work` (anfs-ca1h); anfs-0sn2, anfs-t8hc | small | **lift** | the per-repo file is a cleaner contract than ours |
| Orchestration | Run, Task, Dispatch, decision gates, depth cap | dsm items; anfs-m2a6, anfs-basy, anfs-s148 | medium | **lift** | completion authority and gates are worked out |
| Bots and triggers | Slack, GitHub, Linear, webhooks via Orca Cloud | anfsd dispatch rules; anfs-f03d, anfs-xfuc, anfs-ytez | medium | **lift** (ideas), not integrate | its connectors are hosted and closed; ours stay on the bus |
| Automations | cron/RRULE prompts on a repo | none running; anfs-f03d | medium | **lift** (presets, prechecks) | the same shape as dispatch rules |
| Usage and accounts | plan windows, resets, credits | dollar budgets designed; anfs-f03d | small | **lift** | subscription windows matter more than dollars for Claude Code logins |
| Remote server, SSH | `orca serve`, pairing by link over Tailscale | herdr-core over SSH; anfs-n9lr | none | **watch** | equivalent; herdr fits our install model |
| Mobile | app, relay or Local only over Tailscale | herdr mobile over SSH (remote-agents) | small | **watch** | ours has no hosted relay; Orca's Local-only path is the one to compare |
| Cloud VM per worktree | recipe: create/suspend/resume/destroy, returns URL or SSH | pmm, pcm; anfs-i7wc, factory-vm | medium | **lift** | the recipe's contract shape for boxed runs |
| Review | line notes on a diff sent to the agent | none in the ui; anfs-2ywq | medium | **lift** | a ui plugin later |
| Browser, design mode, emulators, computer use | yes | design unit | large, not a goal | **ignore** | IDE features |
| Plugins, MDM, telemetry | catalogs; fail-closed policy; PostHog opt-out | none; `<tool>.env` | | **ignore** | not our model; set its opt-outs if packaged |

### Ideas to lift (MIT: code allowed with the notice; in practice ideas, our code is not TypeScript)

1. **A per-repo worktree file**: setup and archive scripts, files carried into a new worktree
   (`.worktreeinclude`), shared directories, agent start waiting for setup. → anfs-0sn2, anfs-t8hc.
2. **Completion authority and gates**: a task's attempt (dispatch) is the only thing that can
   complete it, and the completion message names both the task and the attempt; a decision gate
   blocks a task until the coordinator answers; a nested-worker depth cap; "start workers, end
   your turn, the runtime wakes you". → anfs-m2a6, anfs-basy, anfs-s148 T003/T007.
3. **Subscription windows as a guard**: read the 5-hour and weekly percentages and reset times
   (from Claude Code's status-line rate-limit data, not its OAuth token) and hold dispatch near a
   limit, beside the dollar budgets. → anfs-f03d.
4. **An always-on agent's shape**: `SOUL.md` and `MEMORY.md` as plain files the person edits; a
   nightly memory tidy-up that has no tools; a "who can ask" list checked before a request reaches
   the host; outside text marked as information and never saved to memory as an instruction. →
   anfs-xfuc, anfs-ceeb.
5. **A box's recipe contract**: create, suspend, resume, destroy as scripts in the repo; create
   returns either a pairing address or SSH details. → anfs-i7wc.
6. **Review notes back to the agent**: line comments on a diff collected and sent as one prompt.
   → anfs-2ywq.

### Our distinct ground, and where we are behind

**Ours**: installed and removed as packages on macOS and Debian; a bus with a durable record
across hosts and a published event spec; the backlog as markdown in git with progress from
trailers; spaces and layers (ANFS, RWS, LGAT); approvals on and spend guards by default; nothing
hosted by a vendor. **Behind**: a GUI; anything running unattended (dispatch has never started a
run); orchestration beyond Firstmate; mobile beyond herdr's; Slack, GitHub, Linear as inputs;
review in the ui.

### Risks

Orca Cloud between the person and their agents for bots and the relay (closed connector
service, requests held up to a day); provider terms for unattended runs on personal
subscriptions and OAuth usage polling (*unsure*); telemetry and Full access on by default; a
paired phone gets files and terminal input on every host it reaches; churn (22.7k commits a
quarter, commands retired within months); one startup behind the cloud parts.

**Was needed from the person (decided below):**

1. **Position**: Orca is a front end anfs can host, like Firstmate (orchestrators-eval), not a
   part of anfs; nothing of it is adopted into core. Recommendation: yes.
2. **A spike** (one item, firstmate-foundation or agm): package `stack/orca` (the Homebrew
   cask `stablyai/orca/orca`, the AppImage or AUR on Linux, `orca-ide serve` headless) with
   `DO_NOT_TRACK=1`, `ORCA_TELEMETRY_DISABLED=1`, no sign-in, Ask for approval; score it against
   the orchestrator contract's eight items in a throwaway repo, `chorus-hello` included.
   Recommendation: yes, after anfs-f03d, so a front end does not displace the dispatch work.
3. **The six ideas**: fold each into its item's spec when that item starts (as anfs-aq89 4a), in
   one tracking item like anfs-s148. Recommendation: yes.
4. **The phone**: keep herdr mobile as remote-agents' base; compare Orca's Local-only path over
   Tailscale in the spike, and change only if it is clearly better. Recommendation: yes.
5. **Bots and the relay**: not used for anfs work (Orca Cloud in the path, a closed service);
   anfs's inputs stay anfsd dispatch and anfs-ytez's webhook receiver. Recommendation: yes.
6. **Follow it** in the news item (below). Recommendation: yes.

### Follow-ups proposed (not filed)

- task, firstmate-foundation: spike `stack/orca` against the orchestrator contract (recommendation 2).
- plan, agm: ideas lifted from Orca, tracked as anfs-s148 is (recommendation 3).

### Follow

For anfs-pu32: "follow Orca (stablyai/orca, MIT, daily releases): its orchestration CLI
(Run/Task/Dispatch, gates), `orca serve` and the mobile Local-only path, and any change to what
needs Orca Cloud; re-read before anfs-m2a6 S2 and anfs-xfuc are designed."

### Sources

Read 2026-12-17; the research's list in full: https://orca.dev,
https://github.com/stablyai/orca (README, LICENSE, `cloud/`, docs sources under
`docs/site/content/docs/`), GitHub's API for `stablyai/orca`.

**Decided:** the person, 2026-12-17: all six recommendations accepted.
