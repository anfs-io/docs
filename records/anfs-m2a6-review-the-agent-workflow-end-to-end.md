---
type: item
id: anfs-m2a6
title: "Review: the agent workflow end to end (agm and the bus)"
kind: plan
state: draft
unit_id: 4oxn1ouk65
priority: 0
needs: person
name: mantis
created_at: "2026-12-16T11:48:11+08:00"
generated: {by: claude-code, at: "2026-12-16T11:46:24+08:00"}
---

# Review: the agent workflow end to end (agm and the bus)

**Needs the person:** decide the numbered questions at the end (reply with the numbers you
change; the rest go as recommended). Then the proposed items are created in the order below and
the agent layer is the top of the roadmap.

## Why

The person, 2026-12-16:

> Now that we have made so many enhancements we should review the entire
> shebang along with the chorus items we have put in the backlog: things like the wsm state configs
> that indicate a coordinator. Sapphire's agent told me I have a message in my `anfs inbox`, which
> means I have two places to monitor. Review the entire workflow soon; chorus should move back to
> the top of the backlog.

The agent layer at P0.

What changed since the 2026-12-15 revision (decisions 12-20): the bus spans two Macs (mbp2 hub,
Sapphire leaf); sessions on both talk over Claude Code's Remote Control (no receipts, Claude
only; sapphire-main does all git network on Sapphire); a short message protocol (pointers,
one-line milestone reports, no acks); the ui on the phone over the tailnet is the person's main
window, and its Waiting on you is dsm's `needs: person`; `anfs inbox` holds anfsd's approvals
and unhandled dispatch work apart from it; answers are recorded by agents as `**Decided:**` lines;
`chorus` 0.18 (projects found from `chorus.yml`, format 2, cnfs converted).

## 1. The flows as they are

The walk-throughs, with the state read on mbp2 today, are in the attachment
[anfs-m2a6-review-the-agent-workflow-end-to-end.flows.md](anfs-m2a6-review-the-agent-workflow-end-to-end.flows.md). In short:

| Step | What exists | What the person sees | Friction |
| --- | --- | --- | --- |
| Work arrives | reports and events on the bus (every host's at the hub); asks in chat; Remote Control between sessions | `chorus-notify` for reports; the ui's Events; the chat | a report is not an item; an ask lives in a transcript; Remote Control leaves no trace |
| An agent picks it up | the coordinator lease (Claude only, per host, at a space's root); dispatch rules; sessions the person starts (brief + gate in three harnesses) | the status line's role | **no lease held, and dispatch dead on the hub** (both rules invalid: `anfs work` not installed); the coordinator's policy is `space.yml` + two STATE records + `WSM_ANFS`, stale until `wsm install` |
| It needs the person | items (`needs: person`), `anfs inbox` (per host), the chat, two OS notifiers split by type, the inbox line in Claude prompts | Waiting on you (items, then this host's inbox read-only; the count is items only) | **five places**, two of them per host; a session waiting on an answer is seen only in its terminal |
| The person answers | ui (phone): item state; terminal: `anfs inbox approve`; chat: `**Decided:**` | | the phone cannot answer a question or an approval; it can write anything else because the proxy looks local (anfs-4ojg) |
| It lands | anfsd's land steps (fixed argv, ff-only) for dispatched work; by hand, or `anfs inbox request merge`, for the rest; pushes by hand, on Sapphire through sapphire-main | | the safe path is the unused one |
| Another host or harness | one bus; everything else (leases, inbox, policy, notify, ui) per host; OpenCode/Pi have gate and brief only | | two coordinators of one space can exist, unaware; Remote Control is Claude-only |

**Where the built does not match the design** (details in the attachment): decision 13's one
dispatcher is two hook owners on Claude Code (stack/claude's coordinator hook and `stack/chorus`'s
gate hook), and its report role does not exist (no `io.anfs.agent.*` type); decision 16's moves
went elsewhere (`anfs agents|inbox` to core/anfsd by decision 20, the coordinator adapter to
stack/claude); decision 12's drop-ins are not built; the `chorus` package carries `chorus notify`,
which needs the bus (decision 20 says the package is light); `chorus report` still lives in
`stack/chorus` (decision 14). agents/06's framing (the coordinator a companion; reliability from
dispatch and the inbox) is inverted in practice: dispatch is off, and what the person relies on is
items and the ui.

## 2. Decisions 12-20 re-checked

| # | Verdict | Why |
| --- | --- | --- |
| 12 agm wraps the harnesses, user scope | **Keep, amend** | Still right: every session in every harness is agm's to see. Amend: the harness's package keeps the settings merge (harnesses decision 1, as built in stack/claude); agm is the only agent-layer contributor to it, one entry per event |
| 13 one dispatcher per harness, gate + report | **Keep, amend** | Fold stack/claude's `wsm.d/claude/hook` (coordinator, inbox line, status line) into agm's hook: one owner per harness, any harness can hold a role. Add a third role, *wait*: a session waiting on the person is published (it feeds the queue) |
| 14 the workflow a separate package | **Keep, defer** | Not what hurts now; plan 04 after the queue and the roles |
| 15 psm stays the skills manager, space scope | **Keep** | Unchanged by today |
| 16 agent tooling moves into the agent layer (since split: dispatch and notify anfsd's, sessions agm's) | **Amend** | Move what is policy and person-facing: the queue, roles and their settings, dispatch rules, notifications, messages. Keep in anfs what is mechanism: leases, `wsm listen`, anfsd's landing (fixed argv, terminal-only push/policy) and its approval records; `anfs inbox` stays the verb for approvals, no longer a place to watch (question 4) |
| 17 no orchestrators, no other sources | **Keep** | Nothing today needs them |
| 18 agm is anfs's agent layer, a tenant of the bus | **Keep, extend** | Plus: the bus is the one channel between sessions and hosts, and agm owns its agent verbs (messages, the queue) |
| 19 built at the end of the roadmap, on the VMs | **Drop** | The person: P0. The slices below run on the two Macs; only Linux checks wait for VMs |
| 20 the base, and the `chorus` stack | **Keep, amend** | The split works (built and installed). Amend: whatever needs the bus (`chorus-notify`, the cross-host queue) is the `bus` stack's side, not the light package's |

## 3. The scattered pieces, placed

| Piece | Today | Place in the sequence |
| --- | --- | --- |
| Coordinator, leases, `coordinator:`/`anfs:` and their STATE records (anfs-604g) | stack/claude hook, wsm keys, per host | S1 (the hook into agm), S5 (one stanza, read at run time; roles per host) |
| Dispatch (anfs-6gjf, 02b) | anfsd; rules invalid on the hub | S6 |
| Inbox and approvals (anfs-yaem) | core/anfsd, per host | S2 (a source of the queue), S4 (answered from the ui) |
| Messages (anfs-basy) | spec only | S3 |
| Notifications (anfs-5nld, anfs-9i7j) | two notifiers | S2 (one notifier, queue entries only) |
| The ui's Waiting on you (anfs-skck, anfs-xhlj) | items + local inbox | S2 (the queue's view) |
| Who may write from the phone (anfs-4ojg), answering questions (anfs-0cdi) | parked | S4 |
| One bus loose ends (anfs-wliw, anfs-dj40) | open | before S2 (the queue reads the hub's stream) |
| Unified ui (anfs-n9lr) | deferred, ssh aggregation | S7, re-based on the bus (question 11) |
| Asks between spaces (anfs-shvh) | parked | absorbed by S3: an ask is a message of kind `ask` with a default |

### One "waiting on you" queue

Everything that waits on the person is one list, in one place, fed by every source:

| Source | Entry | Answered by |
| --- | --- | --- |
| An item with `needs: person` (any project, any host's pushed docs) | the `**Needs the person:**` paragraph | chat, or the ui (`dsm answer`, S4) |
| An approval (`approval.requested`, any host) | step, what, host | `anfs inbox approve` on that host, or the ui (merge, install); push and policy at a terminal |
| Unhandled dispatch work (`run.resolved outcome=inbox`) | rule, why | redispatch or dismiss |
| A message to `person` (`message.sent`, S3) | the line and its ref | a reply |
| A session waiting on the person (`agent.waiting`, S1) | host, harness, space, item, one line | that session (terminal, herdr, Remote Control) |

- **Built from the bus at the hub** (every host's events are there), plus the items of the
  projects found on the hub; each entry names its host and how to answer.
- **Three views of one list**: the ui's Waiting on you (its count is the queue's), the line in
  every agent's prompt (replacing the inbox line), and `chorus waiting` in a terminal.
- **One notifier**, `chorus-notify`, and only for a new queue entry (batched, at most one a
  minute); anfsd's notify off by default. Reports and other events stop notifying.
- `anfs inbox` stays as the approval verb on each host; nobody has to watch it.

### The bus as the one channel

Sessions and hosts talk through events: `message.sent` with receipts (anfs-basy), addressed to a
role (`<host>:<space>/<role>`), woken by `wsm listen`. Remote Control remains for the person
talking to a session directly, and as a fallback when a host has no bus link.

## 4. The target design

- **Roles.** A role is held per *host and space* by one session of any harness, through agm's
  dispatcher and core's lease: `coordinator` per space (a candidate only at the space's root, as
  now), and host roles (`<host>:host/git`: the session that does git network on a host, what
  sapphire-main is by convention). Leases stay host-local files; their events give every host's
  holders at the hub. A role unique across hosts (a JetStream KV lease) waits for a case that
  needs it. Dispatched runs are tasks, never holders (as now). Which roles a space has is one
  harness-neutral stanza in `space.yml`, read when a session starts (no recorded STATE copy).
- **The person** holds one queue (above), seen in the ui (phone or Mac), a terminal, and every
  agent's prompt; one notifier; answers from the ui for items, messages, merge and install, at a
  terminal for push and policy.
- **Channels.** The bus for everything between sessions and hosts (events, messages, receipts);
  the ui for the person; Remote Control as a fallback; OS notifications only as the queue's
  doorbell.
- **Per harness, one dispatcher** (agm's, in each harness's own extension point): *gate* (the
  workflow's rules, answered at once), *report* (a small, path-only set of `io.anfs.agent.*`
  events), *wait* (published when the session waits on the person), and *role* (claim, wake,
  release through `wsm lease`/`wsm listen`). Claude Code first, then OpenCode and Pi.
- **Mechanism stays anfs's**: events, the bus, leases and listen, anfsd's landing and approval
  records, the spec. agm is the tenant that turns them into a workflow for agents and the person.

## 5. The proposed sequence (not created yet)

| # | Item | Delivers | Was |
| --- | --- | --- | --- |
| S0 | One bus: finish | anfs-wliw's and anfs-dj40's leftovers; the post-merge failure on core | open items |
| S1 | One dispatcher per harness | agm's hook takes stack/claude's coordinator, inbox and status line entries; the report and wait roles; `io.anfs.agent.session.started`, `.ended`, `agent.waiting`, `agent.gate.blocked` (spec minor); OpenCode and Pi hold roles; pi's tested range | plan 03 |
| S2 | The one queue | `chorus waiting` from the hub's stream and the items; the ui's Waiting on you and its count; the prompt line; `chorus-notify` the one notifier (anfs-5nld, anfs-9i7j closed) | new; parts of 05 |
| S3 | Messages over the bus | anfs-basy's five steps, as agm's verb; asks (anfs-shvh's 07a) as `kind: ask`; Remote Control a fallback; the skill | anfs-basy |
| S4 | Answering from the phone | write policy per tailnet identity (anfs-4ojg); questions as a checklist, open and decided, `dsm answer` (anfs-0cdi); approvals answered in the ui (merge, install) | new |
| S5 | Roles and their settings | the `space.yml` stanza replacing `coordinator:`/`anfs:`; the STATE `.policy` records removed; host roles (`host/git`); holders of every host in the ui | plan 05 (coordinator part) |
| S6 | Dispatch under anfsd | rules read by anfsd; the invalid rules fixed or disabled; jobs no longer anfs-dev's `anfs work` | plan 05 (dispatch part) |
| S7 | One ui across hosts on the bus | anfs-n9lr re-based on the hub's stream | anfs-n9lr |
| later | 04 workflow, 06 status, 07 next/note, 08 statusline | as written in the unit | plans 04, 06-08 |

S1 and S2 are the person's daily experience; S3 removes Remote Control from the normal path. S4
can run beside S3.

## Decisions

**Decided:** (the person, 2026-12-16) 1: P0 now: S0-S4 go ahead of pmm and the VMs; the agent layer at
the top of the roadmap.
**Decided:** (the person, 2026-12-16, in discussion) one first mate per space; a session leads at
most one space. The gate is on **writes** in a space (reading any space is always fine). Crew
acting for a first mate (its subagents; another host's session asked over the bus) may write. A
session asked to work in another space restarts there (or hands the work to that space's first
mate), rather than cd-ing mid-session.
**Decided:** (the person, 2026-12-16) agm starts **strict** (refuses another space's writes);
loosen only where real friction shows, as the Touch-ID pushes showed today.
**Decided:** (the person, 2026-12-16) the role is called **lead** (not first mate: Firstmate's
term; not coordinator). "First mate" in the notes below means lead.
**Decided:** (the person, 2026-12-16) the harnesses agm supports are **every harness package in
stack** (today: claude, opencode, pi, antigravity, hermes), not a fixed list: a new one is its
package and adapter.
**Decided:** (the person, 2026-12-16) agm is installed at the user scope; **a space opts in**,
which gives it a lead and the rest. Where the opt-in is written is open (proposed: a `chorus:`
stanza in `space.yml` saying managed, strict and which backlog; `chorus.yml` stays in the docs
repo describing the backlog; spaces and backlogs are not one-to-one, e.g. anfs-admin's work in
anfs-dev/docs).
**Decided:** (the person, 2026-12-16) **who leads is the nearest `chorus:` stanza up the tree**: a
stanza makes that space's lead the lead of its subtree; a space below with its own stanza carves
out its subtree (wsm's nearest-space rule, as .gitignore). Replaces the explicit `lead:`
delegation idea. cnfs and lgat are trees and fit as they are.
**Decided:** (the person, 2026-12-16) anfs keeps its shape: two roots (anfs-dev, anfs-admin), each
its own lead, sharing one backlog: a useful case.
**Decided:** (the person, 2026-12-16) the stanza names its docs by **wsm repository id**
(`docs: anfs-dev/docs`), never a relative path.
**Decided:** (the person, 2026-12-16) work is tied to **repos**, never to a space or an agent: a
unit names the repos it concerns by identity (the remote URL, resolved by wsm to wherever it is
cloned), items inherit their unit's; the lead of a piece of work is **derived** (the repo's space
now, then the nearest stanza). A stanza names its docs the same way (by URL, not a wsm id, which
moves with the space). "Worth testing, not yet solid": names, even remote URLs, can change.
The one queue (2, 3), who owns what (4, 5) and roles (8, 9) are to be **discussed** back and forth
with the person, not answered as options.

## The design as discussed (2026-12-16)

The person's discussion replaced parts of section 4. As it stands, to be tested:

1. **Spaces only.** One concept: a directory with a `space.yml`, at any depth. Organizations
   (ANFS, CNFS, LGAT), projects and products are what a person calls a space. dsm's
   "project" becomes "a space's backlog" in its terms (a rename).
2. **agm at the user scope; a space opts in** with a `chorus:` stanza in its `space.yml`:
   `strict` and `docs` (the backlog repo, by remote URL). No stanza anywhere above: unmanaged,
   left alone.
3. **Leads.** The nearest `chorus:` stanza up the tree decides: a stanza's space has a lead, which
   leads its subtree; a space below with its own stanza carves out its subtree. anfs keeps two
   roots (anfs-dev, anfs-admin), each with its lead, sharing one backlog.
4. **One lead per space group; a session holds at most one lead lease.** At start the lead works
   out (through wsm, one place) the spaces it covers and records itself on the bus: a JetStream
   key-value entry per space (space → lead: host, harness, session), claimed only-if-empty (so
   exclusive across hosts), kept by the lease's heartbeat, expiring with it; recomputed when
   spaces change.
5. **Strict mode first** (the default): the gate is on **writes** in a managed space; only its
   lead and the lead's crew may write (its subagents; another host's session acting on the
   lead's message). Work for another space: restart there, or hand it to that space's lead over
   the bus. Reading any space is always fine. Loosen where real friction shows.
6. **Work is tied to repos.** A unit names its repos by remote URL; items inherit; the lead of an
   item is derived (repo → its space now → nearest stanza). Moving a repo between spaces moves
   its work to the new lead with no docs edit. Units with no repo belong to the lead of the
   docs repo's space.
7. **The bus is how agents talk**: messages to a space reach its lead wherever it runs (anfs-basy,
   amended: addressed to a space); a bug another space's agent hits is one message to the
   owning space's lead, which triages. Remote Control is a fallback.
8. **What needs the person:** development decisions (now: in chat with the lead, recorded as
   `**Decided:**` lines; the items are the backend, chat, the ui and the terminal are views) and,
   later, an operations lane (alerts from events). The lead keeps crew traffic apart from the
   person's decisions.
9. **Harnesses: every harness package in stack** (claude, opencode, pi, antigravity, hermes), each
   through an adapter to one contract (brief, write gate, report to the bus, lease), in
   capability levels: hooks; no hooks (git pre-commit and the brief); driven from outside (herdr).

Still open: who owns what between agm and anfsd (4, 5); the operations lane; approvals and
credentials (pushes, Touch ID; parked); the ui's map.

## After the critique (2026-12-16): build now, later

The adversarial critique (attachment `.critique.md`) found the ambitious parts fragile: a write
gate that sees few real writes (hooks see editor tools, not shell or git), exclusivity across
hosts that the hub/leaf bus cannot give, leads derived from repo URLs that hosts disagree on,
strict contradicting a shared backlog, crew that can only be claimed. The person's read: the
design grew faster than the need ("we're trying to write some code"); the bus is still the
long-term bet (agents reacting to events, backplanes), made sturdy by carrying real traffic, not
by design up front; no Jenga tower of assumptions. Proposed (the person to confirm when fresh):

**Build now**, small pieces each useful alone, aimed at the four pains:
1. Push approvals and Touch ID (the policy per space; the credentials fix).
2. One "waiting on you" view (items needing the person, approvals, from every host).
3. A lead per space by the nearest `chorus:` stanza, with today's per-host lease; the hub
   shows who leads what and flags two holders (no cross-host claim).
4. Bug reports between spaces as plain bus messages (an id and a title) to a space's lead.

**Later**, written down, built when a real problem asks: the strict gate (first warn-and-log,
at git rather than edit hooks; backlog repos never gated); exclusivity across hosts; work tied
to repos and derived leads (meanwhile a unit may name its `lead:` space); the "project" →
space rename; crew verification.

## 6. Questions for the person

1. **P0 now, on the two Macs?** a) yes, S0-S4 ahead of pmm and the VMs; b) after the main tools.
   **Rec: a**, and ROADMAP's agent layer entry moves to the top.
2. **One queue** (section 3), fed by items, approvals, unhandled runs, messages and waiting
   sessions? a) yes; b) keep items and `anfs inbox` apart. **Rec: a.**
3. **Where the queue is built:** a) the hub, from the bus; b) each host its own. **Rec: a**; a
   leaf shows the hub's when linked, its own otherwise.
4. **Decision 16 amended** (section 2): anfsd keeps landing and approval records; agm owns the
   queue, roles, dispatch rules, notifications, messages. a) as amended; b) move everything as
   written. **Rec: a.**
5. **One hook per harness:** fold stack/claude's `wsm.d/claude` into agm's. a) yes; b) keep
   two owners. **Rec: a.**
6. **Notifications:** a) one notifier, queue entries only, anfsd's off by default; b) both, split
   by type, as now; c) none (the ui only). **Rec: a.**
7. **Messages (anfs-basy's three):** command `agm send` (not `anfs msg`: agent verbs are
   agm's); address by role `<host>:<space>/<role>`; a 512-byte cap. a) all three; b) say
   which. **Rec: a.**
8. **Roles across hosts** (open question 8): a) per host and space, local leases, the hub shows
   all; b) one coordinator per space across hosts (KV lease). **Rec: a**; plus host roles
   (`sapphire:host/git` for sapphire-main).
9. **Where a space's roles are set** (open question 3): a) one harness-neutral `space.yml`
   stanza, read at session start, replacing `coordinator:`, `anfs:` and the STATE records;
   b) agm's own config by space id. **Rec: a.** And the default: a) a space has no coordinator
   unless it says so; b) every space does (now). **Rec: a.**
10. **Phone writes** (anfs-4ojg): a) per tailnet identity, push and policy still terminal-only;
    b) read-only from the tailnet; c) one switch. **Rec: a.**
11. **The unified ui** (anfs-n9lr): a) from the hub's bus (amends its decision 2); b) ssh
    aggregation as decided. **Rec: a.**
12. **The events agm publishes** (open question 5): a) session started/ended, waiting, gate
    blocked; paths and ids, never prompts or file contents; b) more (each tool call). **Rec: a.**
13. **Dispatch on the hub now** (both rules invalid): a) disable them (`enabled: false`) until
    S6, so `bus status` is honest; b) install anfs-dev/dev so they load. **Rec: a.**
14. **The unit's other open questions:** 2 (where the tracking lives) answered by `chorus` 0.18's
    `chorus.yml`: close it; 4 (rules vocabulary), 6 (the workflow's name) and 7 (jobs and
    harness worktrees) wait for plan 04. **Rec: as stated.**

## Plan

When the questions are decided: create S0-S7 as items (`--unit chorus`, S3 stays anfs-basy and
S7 anfs-n9lr, re-pointed), with `after:` in that order; amend decisions 12, 13, 16, 18-20 in
`records/mwuwe6que9-chorus.md`; move the agent layer to the top of ROADMAP.md.

## Log

### 2026-12-16

- Written from the unit, the agents, remote-agents, workflow, harnesses and wsm-spaces units, the
  items named above, core AGENTS.md, stack/claude's and `stack/chorus`'s READMEs, and the state
  read on mbp2 (the attachment). Nothing changed outside the docs.
- 2026-12-16, discussion with the person (notes, not decisions yet):
  - Two kinds of "needs you": development decisions (now, best in chat) and operational events
    (later: a container failed on a host). Different lanes.
  - The items are the backend; chat, the ui and the terminal are views onto it. Chat feeding the
    items (Decided lines) is right and stays. The ui lacks a map (units, dependencies, what is
    related to what): later, but it decides where the person works.
  - The person is caught in the middle of low-value asks ("can I push?" after the work is done)
    and Touch ID timeouts on every push: must be solved (approval policy, credentials).
  - One agent to talk to, as Firstmate: the first mate runs the crew (subagents, other sessions,
    other hosts) and brings the person only what needs them.
  - Inter-agent traffic belongs on the bus: an LGAT agent that hits an anfs bug messages ANFS's
    first mate on the bus (any host); the first mate triages. No docs ticket and push from LGAT.
  - Today the first mate mixes the streams in chat (relays and backlog together), which muddies
    it for the person.
  - A space is its own universe (anfs-admin: the website and infra): an agent per space feels
    right. The coordinator may date from before subagents, but its one-holder-per-space
    exclusivity still matters.
  - **Spaces only** (the person): ANFS, CNFS, LGAT are organizations, not projects; there is one
    concept, the space (a `space.yml`, at any depth), and a space may be what a person calls a
    project. A first mate works in a space. Proposed from it (to confirm): a space may declare a
    first mate; a space without one is served by the nearest enclosing space that has one (wsm's
    nearest-space rule); one first mate per space, held by a lease (the exclusivity the
    coordinator gave); messages are addressed to a space, delivered to its first mate on whatever
    host. Consequence: chorus's "project" (chorus.yml, `chorus project ...`) becomes the space's
    backlog source in the terminology: a rename for the sequence.
  - **The original impetus for `chorus`** (the person): an agent started in a random directory, then
    asked to work on anfs. The hook, at the first work in a space: no first mate there, this
    session assumes it; already the first mate of another space, refuse ("start someone in that
    space"). A chorus setting **strict** (yes/no): strict refuses work for another space (quit and
    restart there; or cd and make it home if the harness can). A space's work is done only by its
    first mate (and its crew); none: one is created. To discuss: the trigger is the first *write*
    in the space (reads always fine); crew acting for a first mate (subagents; another host's
    session asked over the bus) may write; a restart rather than a cd (the harness loads its
    instructions at start); cross-space cleanup like this session's on anfs-admin/website.
  - **Naming** (the person): not "first mate" (Firstmate's term, borrowed; a collision). Candidates:
    owner, foreman (workers), the current coordinator. Weighed: **lead** (plain, no collision;
    the recommendation), foreman (the Ruby gem `foreman`, Red Hat's Foreman), owner (a person,
    CODEOWNERS), conductor (the Conductor app for parallel Claude Code agents). "First mate" in the
    notes and decisions above means whatever the person picks.
  - **Harnesses: open-ended** (the person): not Claude Code, OpenCode and Pi only; Antigravity
    (agy) soon, and others. Any harness through an adapter package (`meta.agent`), one contract
    chorus defines (brief, write gate, report to the bus, wake, lease), in capability levels:
    hooks (refuse before a write), no hooks (git's pre-commit and the brief), driven from outside
    (herdr as the cockpit, carrying the lease and the bus link for any harness). Touch ID and the
    push approvals: not critical now; chorus and the bus first.
  - **Delegating the lead** (the person's idea; evaluated, recommended): `space.yml`'s `chorus:`
    may name the space whose lead manages it (`chorus: {lead: anfs-dev}`); no `lead:` means the
    space's own lead, in that space. Better than an implicit nearest-space rule: covers siblings
    (anfs-admin is not inside anfs-dev), declarative and visible ("anfs-dev's lead manages
    anfs-dev, anfs-admin"), names a space not a session, one line to split later; `backlog:`
    defaults to the lead space's. Refinements proposed: one hop only (the target leads itself; no
    chains or cycles, flagged invalid); one lead lease covers the space and every space
    delegating to it (a session holds at most one lead lease); nested spaces without a stanza
    inherit the enclosing managed space's setup, an explicit stanza wins; the lead's brief lists
    the spaces it covers and their instructions, and work in a delegated space goes to a crew
    member started in that space (its AGENTS.md and skills load there); messages to a delegated
    space reach its lead. Open: delegation across organizations (sources): proposed same source
    only by default.
  - **A lead announces itself** (the person's idea; evaluated, helpful): at start the lead works out
    the spaces it covers (its own and every space below without a stanza) and declares on the bus
    "lead of these spaces, on this host, this harness"; anyone wanting a space asks the bus and
    messages its lead. Refinements: computed by wsm/chorus (one place: the lead, the ui and the
    gate agree), recomputed when spaces change (source.updated); a JetStream key-value record (space
    → lead, kept by the lease's heartbeat, expiring with it) rather than only an event, so a late
    reader sees it; claimed only-if-empty, which gives exclusivity **across hosts** (today's lease
    is per host). Gives the ui its "who leads what" map and the gate its check.
  - Open: shared docs need items tied to a lead's spaces (proposed: a unit names its space,
    `website` → anfs-admin), so two leads on one backlog don't take each other's items.
