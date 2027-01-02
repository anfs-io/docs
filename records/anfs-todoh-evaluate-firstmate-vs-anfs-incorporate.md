---
type: item
id: anfs-todoh
title: "Evaluate: FirstMate vs anfs (incorporate, partial adoption): beside anfs, not part of it"
kind: plan
state: draft
unit_id: l3u66vvm1l
needs: person
tags: [deferred, ecosystem]
name: figure
created_at: "2026-12-24T13:15:22+08:00"
generated: {by: claude-code, at: "2026-12-24T13:13:14+08:00"}
---

# Evaluate: FirstMate vs anfs (incorporate, partial adoption): beside anfs, not part of it

## Spec

The person, 2026-12-24: "anfs is a full stack framework, but another user might want to bring
FirstMate into their project somehow. How would that be even practical, or do we have to just
say: if you adopt anfs, you do it whole hog, or not at all? Is this something we could adopt into
anfs?" Focus: incorporate (adopt or integrate), and partial adoption. Baseline:
[records/op6dkcqdek-orchestrators-eval.md](op6dkcqdek-orchestrators-eval.md) (2026-10-04), which made FirstMate
the default interactive front end, shipped as a package.

## Plan

The research, the package check and the sources:
[the research](anfs-todoh-evaluate-firstmate-vs-anfs-incorporate.research.md).

**Verdict.** Nothing of FirstMate goes into anfs. Its own vision says it "owns exactly one
thing: the layer between the captain's intent and the agents", and since the baseline that layer
is anfs's: agm (agents, sessions, jobs, the guard), the space's coordinator (its harness named and
inherited, anfs-6g8un Q4), runs through agm and a session host (anfs-t1eky), the records in dsm
(chorus retired). Every option that wires them together (a harness package, a session host, a
front end over agm, its backlog on dsm) costs a lot and leaves two coordinating layers in one
space. What does work is **beside**: a person runs FirstMate in their project and takes from anfs
what composes with it (a door, ppm to install it, psm's skills, dsm's documents). So keep
`anfs/firstmate` as a refreshed third-party package, retire the "default front end" premise, and
lift two ideas.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Supervisor | the first mate, never edits | the coordinator (agm, anfs-1msga, anfs-b5z1z) | none | ignore | one coordinating layer per space |
| Parallel work | crew in treehouse worktrees | jobs, `agm work` (agm) | small | ignore | ours ties a job to an item and a merge approval |
| Where agents run | 10 backends, hc experimental | session hosts: herdr-core, plain process (anfs-t1eky) | medium, unneeded | lift (labels) | breadth is not our need |
| Harnesses | 8 launch templates | harness packages, agm adapters (harnesses) | small | watch | capabilities decided, not built |
| Supervision | token-free watcher, hooks | anfsd, bus, lifecycle hooks (agents) | none | ignore | same idea, a service |
| Backlog | tasks-axi (markdown) | dsm | not a goal | ignore | a second system of record |
| Authority | captain's word, `+yolo` | guard, `approvals:`, `needs: person` | none | ignore | equal |
| Worker safety | approvals bypassed, worktree only | confined runs (anfs-t1eky) | ours ahead | ignore | |
| Extension seam | process-event-adapter/1 | capabilities, shape open (anfs-6g8un) | small | lift | name plus versions |
| Always-loaded text | 9,000-word ceiling | kernel AGENTS.md: 77,419 words | large, ours behind | lift | every kernel session reads it |
| Install | `git clone`, run claude | `anfs/firstmate` 0.1.7 (firstmate-foundation) | stale | integrate (package only) | the practical way in |

**Partial adoption, anfs's answer.** anfs is not whole hog: there are three doors (core alone:
ppm and stm; agents, the default; fleet), any package installs on its own, dsm needs only core and
wsm, agm core, wsm and psm. What is one-or-the-other is the **coordinating layer of a space**: a
space has one coordinator, and FirstMate is one. So: FirstMate plus anfs's core, packages and
skills works today; FirstMate on dsm's backlog does not (no tasks-axi backend); FirstMate and
anfs's agents layer in the same space is two of the same thing. One wrinkle: `anfs/firstmate`
depends on `anfs/claude`, which brings agm, wsm and psm, so the core door plus FirstMate is not
minimal today (inert outside a space: *unsure*).

**The package** (read only): `ppm validate package` passes; it should still install on its pin
(`42dd906d`, 2026-10-04, 460 commits behind upstream; FirstMate has no releases or tags). Its
round trip is broken: it copies the sources `core` and `stack` (now `kernel`, `extensions`) and
installs `herdr` (now herdr-core) where the package needs `herdr-tui`.

**Ideas to lift** (MIT: code may be copied with the notice; these are ideas):
1. Capabilities as a name with the versions spoken (`process-event-adapter`, `versions: [1]`),
   unknown names refused, never read optimistically: the open shape of anfs-6g8un Q4 (agents).
2. A word ceiling on the always-loaded contract, a change over it pruning first: kernel
   AGENTS.md (platform).
3. Herdr.app shows a terminal only when it carries `herdr.space`/`herdr.tab` labels (their
   hc-backend doc, checked against a real window); agm's herdr host sets org, space, harness,
   agent and role only, so agm's sessions may be hidden in the app anfs-t1eky names for watching
   runs (agents; *unsure* until checked here).

**Our distinct ground**: records shared in git (dsm), several people and organisations, confined
runs, a bus and services. **Behind**: harness and backend breadth (8 and 10 against 3 and 1), and
the size of what an agent must read first.

**Risks**: FirstMate's churn (588 commits in 90 days, no releases: a pin is a commit); its crew
runs with approvals bypassed as the person; its toolchain is one author's; two herdrs on one
machine (herdr-tui for it, herdr-core for agm); two systems of record if a space runs both.

**Needs the person:** the recommendations below; "yes to all" is a valid answer.

1. FirstMate is no longer anfs's default interactive front end (the space's coordinator under
   agm is): a "superseded in part by anfs-todoh" line at the top of
   records/op6dkcqdek-orchestrators-eval.md, the units factory-e2e and factory-vm (built on that premise; all
   their items done or none) closed, firstmate-foundation kept as the package's unit with its
   objective's `ai/firstmate` read `anfs/firstmate`: yes?
2. The package: (a) refreshed: the pin to upstream's head, the mise pins to its floors, the round
   trip fixed (sources `kernel`, `extensions`; dependency `herdr-tui`), staying on FirstMate's
   verified herdr line, not its experimental hc; (b) frozen as is, marked unmaintained; (c)
   dropped. Recommendation: (a): it is how a person brings FirstMate in beside anfs, at one
   refresh per bump.
3. No integration is built: no harness package or `coordinate` for FirstMate (it runs inside a
   harness and keeps its own contract, not agm's), no session host, no front end over agm, no
   dsm backend for tasks-axi; revisited only when someone asks for FirstMate on dsm's backlog:
   yes?
4. The partial-adoption answer goes in the user docs: a guide "anfs beside another agent
   orchestrator", FirstMate the example: what composes (a door, ppm, psm's skills, dsm's
   documents), what does not (its backlog, its crew as agm sessions, dispatch waking it), and the
   rule, one coordinating layer per space: yes?
5. Capabilities' shape (anfs-6g8un Q4, open): a map of each capability to the versions it speaks
   (`capabilities: {coordinate: [1]}`), an unknown name or version refused, settled with the
   space.yml review and anfs-wro23's words: yes?
6. A ceiling on kernel AGENTS.md's words: (a) a ratchet at commit, set at today's count and
   lowered as sections move to docs read on a trigger; (b) a split now; (c) leave it.
   Recommendation: (a), an item of its own.
7. Check whether the Herdr app hides agm's sessions for want of `herdr.space`/`herdr.tab`, and
   if so label them (one app space per anfs space): yes, as a bug item?
8. Follow FirstMate in the news item (below): yes?

**Follow-ups proposed** (not filed):
- task, firstmate-foundation: refresh anfs/firstmate (pin, mise pins, round trip) (2).
- task, ui or platform: the guide "anfs beside another agent orchestrator" (4).
- task, platform: the kernel AGENTS.md word ratchet (6).
- bug, agents: agm's herdr sessions without Herdr.app's labels (7).

**Follow**: anfs-pu32, "follow FirstMate: the one-person peer of agm and the coordinator; watch
its hc backend leaving experimental, a release or tag scheme, tasks-axi's backends".

**Sources**: the research's section 6 (read 2026-12-24).

**Decided:** (the person, 2026-12-25) kept in view: deferred, tagged `ecosystem` (outside agent frameworks and AI tooling, evaluated for how they integrate with anfs or not: FirstMate, Paperclip and the like). Its recommendations wait.

## Log

### 2026-12-28

- Glossary (the person, 2026-12-28): agent orchestrator written to the consumers' glossary, kernel 6fc2b07b: the category; anfs, FirstMate, Paperclip and Orca its examples. Whether anfs's orchestrator layer is a contract (FirstMate as a backend) is silver's (anfs-t11yo).
