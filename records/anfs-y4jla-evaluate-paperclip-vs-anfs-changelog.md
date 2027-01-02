---
type: item
id: anfs-y4jla
title: "Evaluate: Paperclip vs anfs (changelog, approach, audience, extensions): a peer, lift its mechanisms"
kind: idea
state: draft
unit_id: 4oxn1ouk65
needs: person
tags: [ecosystem]
name: bunny
created_at: "2026-12-26T09:47:44+08:00"
generated: {by: claude-code, at: "2026-12-26T09:43:52+08:00"}
---

# Evaluate: Paperclip vs anfs (changelog, approach, audience, extensions): a peer, lift its mechanisms

## Spec

The person, through the coordinator, 2026-12-26: evaluate Paperclip
(https://github.com/paperclipai/paperclip, https://paperclip.ing/) in three parts: (1) the
changelog, parsed whole, every feature worth considering for anfs with where it appears, what
anfs has for it and a verdict, grouped by theme, the top 10 first; (2) the approach, theirs
against ours, where each is ahead, where they compete and where they complement; (3) audience
and marketing, with an audience, a one-line positioning, three messages and what not to copy.
Then a fourth, the same day: (4) extensions, from https://github.com/gsxdsm/awesome-paperclip:
what people build and target, what that says about Paperclip's extension points, and a verdict
per concept. Focus: lift and compete. Baseline: [records/op6dkcqdek-orchestrators-eval.md](op6dkcqdek-orchestrators-eval.md)
(2026-10-04; Paperclip an optional pcm service, never part of anfs) and
[anfs-todoh](anfs-todoh-evaluate-firstmate-vs-anfs-incorporate.md) (one coordinating layer per
space).

## Plan

The full research, every changelog row and the sources:
[the research](anfs-y4jla-evaluate-paperclip-vs-anfs-changelog.research.md).

**Verdict.** Nothing to adopt or integrate: Paperclip is a heavy, always-on control plane
(Node, Postgres, 582 migrations) that wants to be the system of record for a "company" of
agents, and that is the opposite of our records in git and one coordinator per space. But its
changelog is the best list we have of what breaks when agents run unattended: 39 release notes,
308 mechanisms, of which **41 adopt, 158 adapt, 87 already have, 22 not for us**. Lift about a
dozen. It now competes with us for the developer with many agent sessions open (its /vs/ page
lists Herdr and Orca, both our packages); our answer is the record in git and whole machines,
and our positioning should say so.

**The top 10** (the research §2.1 has the quotes and the items):

| # | Feature | Where | anfs today | Verdict |
|---|---|---|---|---|
| 1 | Usage limits are a wait, not a failure: classified, wait for the reset, one notice per window, headroom shown | v2026.916.0 to v2026.1207.0: "Waiting for usage limit reset" | the breaker counts all failures (leaving, anfs-0y7yr); anfs-t1eky plans `usage` | adapt |
| 2 | Unblock wakes: the last blocker done wakes the owner, level-triggered | v2026.414.0, v2026.831.0: "level-triggered and cycle-aware" | dsm `after:`, `--unblocked`, `[lint: cycle]`; no event | adopt |
| 3 | Spend and run caps per rolling window; an emergency stop that proves zero remain | v2026.1221.0: "an Emergency STOP that verifies everything actually stopped" | `budget_usd`, `ANFSD_DAILY_USD`, `rate:`, `agm dispatch pause` | adapt |
| 4 | A plan gate: a planning mode, approve or request changes, then resume | v2026.512.0, v2026.1117.0: "the task's Plan document behind the confirmation gate" | dsm plans and `needs: person`; approvals cover landing only | adapt |
| 5 | Silence levels (5 and 15 min) that never act; no detector creates work | v2026.427.0 to v2026.1117.0; v2026.916.0: "manufacture work" | a wall-clock `timeout:` only | adapt |
| 6 | Secrets around agents: inert proposals, no question may ask for a secret, output masked | v2026.817.0: "inert proposals"; v2026.1202.0 | vsm, `anfs_mask`, anfs-c3tc; run output unmasked | adopt, adapt |
| 7 | Answers delivered exactly once, into the live session or the next wake; superseded questions expire | v2026.707.0, v2026.831.0: "a dedicated delivery ledger" | `dsm ask`, `question.answered`; anfs-hzhgq, anfs-1yo3j | adapt |
| 8 | Harness preflight: declared ∩ verified ∩ configured, a cheap probe before work | v2026.512.0, v2026.824.0 | `agm doctor`; anfs-t1eky; anfs-6g8un Q4 open | adapt |
| 9 | An MCP face on the toolkit; a connection carries instructions | v2026.414.0, v2026.1012.0; awesome: paperclip-mcp | `anfs rpc` with grants; `agm mcp`; no MCP server | adapt |
| 10 | Extension sinks: chat notifications and approvals, tracker sync | v2026.916.0; awesome: 7 of 16 plugins | `anfs notify`; anfs-qhu8q, anfs-941c (drafts) | adapt |

**The approach in short** (research §3): they are a central server and database that run a
company of agents on heartbeats, with the person as its board; we are bash tools on git that
make the machine and the record, with agents woken by events and one coordinator per space.
They are ahead on harness breadth, cost control, integrations, skills testing, multi-person and
the UI; we are ahead on the record (git), whole machines, the local fence and footprint. They
complement us below the agent (machines, boxes, skills, the tailnet: anfs can host Paperclip);
they compete with agm, dsm and the ui for the developer's sessions.

**Audience** (research §4): founders and solo operators running "autonomous companies", widening to
teams ("multi-player"), led by "20 Claude Code tabs open" and runaway token spend; playful,
corporate-metaphor tone; X testimonials, logos, MIT; a Cloud waitlist first; no pricing.
**Ours** says three things at once (anfs.io's March "nervous system", the kernel README's
reproducible machine, DELIVERABLE.md); anfs-j9ru waits on the pitch. Suggested: segments (1) the
developer with many agent sessions across their own machines, (2) small teams and consultancies
through Roteoh, (3) home-lab and platform people; positioning "Your machines and your agents,
from git repositories you control: every host rebuilt in one command, every agent's work on the
record."; messages "everything is a file in git", "agents with the footing of people, inside
fences", "a machine is disposable"; not copied: the company and CEO metaphor, zero-human and GDP
claims, testimonial walls, telemetry on by default, a waitlist ahead of the product.

**Extensions** (research §5): the awesome list is small and quiet (16 plugins, last change
2026-05-15). People extend Paperclip at its edges: chat (Slack, Telegram, Discord, ACP), tracker
sync (GitHub Issues, Linear), notes (Obsidian), attention ranking, memory, trust; the core then
absorbed several. Its plugin model is worth one idea: static capabilities, a forbidden list, and
an upgrade that adds a capability waiting for the operator, which our packages' grants could
copy.

**Risks**: none of adoption (nothing adopted). Of lifting: their mechanisms grew in a central
server, and ours must stay CLI-first and per space; half of the run-level rows land only after
anfs-0y7yr decides where runs go. Of competing: their pace (about 2,100 commits a month) against
one person; telemetry and Cloud may change their licence posture (no promise the core stays MIT:
*unsure*).

**Needs the person:** the recommendations below; "yes to all" is a valid answer.

1. Paperclip stays beside anfs, not in it: nothing adopted or integrated; the baseline's
   optional Paperclip container stays unbuilt; a "superseded in part by anfs-y4jla" line at the
   top of records/op6dkcqdek-orchestrators-eval.md. Rec: yes.
2. Usage limits: the coordinator's harness adapter classifies provider limit, capacity and auth
   failures, waits for the reset, sends one notice per account and window, and `agm harness
   usage` shows the headroom; shaped after anfs-0y7yr. Rec: yes, a plan in agents.
3. Unblock wakes: dsm writes an event when an item's last `after:` item is done (a reconcile that
   re-finds them, not only the edge), and the coordinator can wake on it. Rec: yes, a task in dsm.
4. A space's spend guard and a stop with proof: a rolling cap per space (runs and cost, 24 h and
   7 d) beside the per-run budget, and one stop command that pauses, stops every session and
   prints that none remain, kept across restarts. Rec: yes, a plan in agents.
5. A plan gate: a planning mode for a coordinator's work (write the Plan, ask, no commits), the
   person's approval moving the item to ready and waking the coordinator, a "request changes"
   answer carrying its reason. Rec: yes, an idea in agents.
6. Secrets around agents: `vsm` takes inert proposals an agent files and the person approves;
   `dsm ask` and `agm message` refuse a question that asks for a password, key or token and point
   to vsm; run output and events go through `anfs_mask`. Rec: yes, a plan in secrets.
7. Silence levels: a session with no output for 5 or 15 minutes shows suspicious or critical in
   `agm session ls` and the ui, and nothing acts on it; the rule "no detector creates work on its
   own" written into the kernel's agents section. Rec: yes.
8. Harness preflight: an `agm harness check` (installed, signed in, model exists, version
   compatible, one probe on the cheapest model), and capabilities as declared ∩ verified ∩
   configured, folded into anfs-t1eky and anfs-6g8un Q4. Rec: yes.
9. An MCP face on the toolkit: `anfs rpc`'s methods and grants as MCP tools for clients without
   bash (Claude Desktop), large results returned as a path; and an `instructions:` key on a
   space's MCP entries that `agm apply` hands each harness. Rec: yes, an idea in toolkit-api.
10. Extension sinks: `notify: person` takes sinks a package ships (Telegram, Slack, ntfy), with
    answers coming back as `agm message answer`, folded into anfs-qhu8q; tracker sync stays
    anfs-941c's import and export. Rec: yes.
11. Shadow mode: every new policy (a guard rule, a run grant, an approval) first emits
    would-deny events at a warn level before it enforces. Rec: yes, an idea in agm.
12. Positioning: the segments, the one-line positioning, the three messages and the "avoid"
    list above go into anfs-j9ru as its draft pitch, for the person to edit. Rec: yes.
13. Follow Paperclip in the news item (below). Rec: yes.

**Follow-ups proposed** (not filed): plan, agents: usage limits (2); task, dsm: unblock wakes
(3); plan, agents: the space's spend guard and stop (4); idea, agents: the plan gate (5); plan,
secrets: proposals, the ask lint, masking (6); task, agm: silence levels (7); idea, toolkit-api:
`anfs mcp` (9); idea, agm: shadow mode (11). The runners-up (research §2.1) wait for these.

**Follow**: anfs-pu32, "follow Paperclip: the server-and-database peer of agm, dsm and the ui;
watch its Cloud pricing and licence, its /vs/ page (it lists Herdr and Orca), and its usage-limit,
plan-gate and stop mechanisms".

**Sources**: the research's §6 (read 2026-12-26).
