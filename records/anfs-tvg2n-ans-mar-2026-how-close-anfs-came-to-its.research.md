---
type: document
kind: research
created_at: "2026-12-24T00:24:53+08:00"
description: "anfs built the lower half of ans's vision (sources you own, events and the bus, signals, agents under approvals), moved its applications (primitives, the CRM, the app catalog) up to cnfs and the products, and has the autonomous loop still ahead; ans's reading path, per-page guarantees and status, and its concrete examples are worth taking for a story page and the architecture pages, its words and most of its claims are not"
generated: {by: claude-code, at: "2026-12-24T00:22:11+08:00"}
---

# Research: ans (Mar 2026): how close anfs came to its first vision, and what its docs' voice offers

For [anfs-tvg2n](anfs-tvg2n-ans-mar-2026-how-close-anfs-came-to-its.md).

What was read. ans whole (anfs-io/ans at `~/spaces/anfs/marketing/ans`, 7be5ece of 2026-03-04: README.md,
CLAUDE.md, seven pages in `docs/architecture/`, five in `docs/implementation/`, about 1,050 lines).
Today's anfs: kernel's AGENTS.md (its opening rules and "Documentation"), README.md and all of
`docs/` (kernel 94ae2cb), the extensions' cim README, the docs store (GLOSSARY.md, ROADMAP.md,
ROADMAP-apps.md, AGENT-NATIVE.md and its overview and review, CHORUS.md, units website, metal,
tutorial; items found with `dsm search` for each of ans's ideas), runtime's and events' READMEs,
the sdk's README, and the website: `main` (ce86cfa) and branch `9s6kb` (a719519, the Starlight
docs site, not merged).

One fact first: the website's `main` still serves ans. `src/pages/index.astro` is ans's README in
Astro (the Shift, the ANS, Don't Vibe Code, Day 1 and its CRM, a GitHub button to
`anfs-io/anfs-ans`), and the six `src/pages/architecture/*.md` are ans's architecture pages with
their diagrams, "Current Status" and previous and next links taken out. anfs-j9ru (ready, needs
the person) rewrites them; nothing is deployed yet (anfs-mu2l).

## 1. How close anfs came to ans

Each row is one idea or promise of ans. Real: it exists now, named. Partly: some of it exists.
Changed: anfs went another way, and why. Moved: it became another layer's (cnfs, the products,
Roteoh). Dropped: nothing does it, and nothing plans to. Ahead: still to come, with its item when
there is one.

### The premise (README.md, overview.md)

| ans | Now | Where, and why |
| --- | --- | --- |
| Own everything: your infrastructure, no vendor lock-in | Real | sources are git repos you choose, "your repo wins" per resource, `anfs implode` takes the machine back (kernel README, "Two ideas"); every change shown and reversible (kernel AGENTS.md, anfs-fdl9a) |
| "Using nondeterministic agents to build deterministic infrastructure and applications" | Real, as the method | agents work on branches in jobs (`agm work`), behind an item (the `Dsm-Item:` trailer), stopped on default branches by chorus's guard, landed after approval (`anfs inbox`). The framework that makes them deterministic is the workflow, not an ANS |
| Agent native: software built to be understood and changed by agents | Real, sharper | AGENT-NATIVE.md (2026-10-23) split agent-compatible (CLIs with `--json`, `-n`, skills) from agent-native (agents as actors: work items, events, identity and an inbox, dispatch, grants, supervision); the toolkit API (`anfs rpc`, OpenRPC with a grant per method) and its SDK (anfs-io/sdk) |
| Agents at the organisational level, not assigned to a person | Partly | a space's `rules:` wake a role, not a person; the coordinator lease; the chorus (CHORUS.md). Most work still runs in a session with the person; the always-on agent per host is anfs-xfuc (draft) |
| No required runtime: Compose, Swarm, Kubernetes, bare metal | Changed | one runtime per kind: podman compose (pcm), qemu and tart (pmm), Proxmox clusters (cim). No Docker, no Swarm; Kubernetes on RWS's cluster is anfs-7f58 |
| Six layers: infrastructure, platform, ANS, agents, primitives, catalog | Changed | the layers are by audience: anfs (the toolkit), cnfs (the Rails framework), the products (RWS, LGAT), with Roteoh helping organisations adopt it; inside anfs, core and the extensions layer, each package marked (`meta: {layer:}`, anfs-k61py) |
| Day 1: the CRM is the first app; leads from anfs.dev flow into it through the ANS | Moved, then dropped for anfs | the CRM is cnfs's appwork engine (anfs-krnm); Twenty runs as a container in lgat's source; anfs.io (not anfs.dev) is not deployed; lead capture was taken off the site's plans (records/iqcl717dw4-website.foundation-log.md, anfs-j9ru) |
| We dogfood everything | Real, differently | anfs is built with anfs: its docs store, chorus, dispatch on `anfs bug` reports, the ui; cnfs was the first consumer (AGENT-NATIVE.md's worked example) |
| Founders, developers, teams | Changed | the docs' reader is "a person with a goal" (kernel AGENTS.md); builders read the docs store; founders and organisations are Roteoh's and cnfs's audience |
| Open source: "the nervous system belongs to everyone" | Real for the toolkit and the contract | kernel, extensions and anfs-io/events are public; the website and infra repos are private (unit website) |

### Infrastructure (infrastructure.md, PCS)

| ans | Now | Where, and why |
| --- | --- | --- |
| PCS, one tool from a home lab to a public cloud | Changed | split by job: pmm (VMs and their images), cim (a site's metal, cluster, network and services, converged in layers from one site directory), the home-lab guide over both. pcs itself is "written last and small": an inventory of hosts and the path from powered off to registered (records/28zokkhuhj-metal.md) |
| Provisioning: Proxmox VMs, bare metal, cloud instances | Partly | pmm machines; cim's Proxmox clusters; things made outside the machine by OpenTofu are the `blueprints/` and `targets/` kinds and an infrastructure tool, design only (anfs-mnbg, working name pim); installing hardware from an image is the metal unit (idea) |
| Configuration: declarative, reproducible, hardened | Real | ppm packages, pmm images (provision steps, cloud-init), cim's Ansible, settings as `<tool>.env` |
| Bootstrap: the platform and the ANS wired up | Real on a dev machine | `install.sh`, then `anfs setup`; `stm install agents` adds the bus |
| Personal, private, public: "the P is a journey" | Partly, moved at the top | personal and private are real (a laptop, a home lab, a cluster you have); the public, multi-tenant cloud is RWS, a product, not anfs |
| Same tool, same commands at every scale | Partly | the same sources, kinds and command conventions everywhere; different tools per scale (pmm for a lab, cim for a site) |
| Node-level telemetry from the start | Real | the telemetry container (otel-collector, VictoriaMetrics, VictoriaLogs, Tempo, Grafana), the node-exporter package, cim's `pcm-telemetry` service kind; Proxmox's notifications to VictoriaLogs |

### Platform (platform.md)

| ans | Now | Where, and why |
| --- | --- | --- |
| Isolation per tenant: network, resources, data, identity | Changed | the isolation anfs built is for agents: a dispatched run in its own job, an environment allow-list, a deny-list of commands, the harness's sandbox (architecture/security.md). Isolating tenants is cnfs's (its tenanted engine) and RWS's |
| Service discovery without hard-coded config | Partly | `x-pcm.depends_on` and `pcm bind` give a service its dependencies' addresses; Traefik routes by labels (stack/traefik). "Every web service behind the proxy" is a plan still to write (ROADMAP.md) |
| Every request traced, every metric collected | Partly | an app opts in (`pcm bind telemetry`); the ui is traced (guide "See what your dashboard is doing"); nothing traces by default |
| Encrypted and authenticated everywhere (mTLS) | Changed | loopback by default, the tailnet for reach (tsm, "Grafana on your tailnet"), the toolkit API's socket and grants; telemetry ingest has no auth or TLS (the signals page says so) |
| PCS sets up the runtime you choose | Dropped | see "No required runtime" |

### The nervous system (nervous-system.md)

| ans | Now | Where, and why |
| --- | --- | --- |
| OTel in every primitive, by contract | Changed | signals are a service an app opts into, not a contract every resource meets |
| Event routing through an event bus | Real | the event log (a CloudEvent per line, per space) and the bus (NATS JetStream, stream `ANFS`), shipped by anfsd; several hosts share one bus as hub and leaves |
| Schema registry | Real, as a spec | anfs-io/events: SPEC.md, REGISTRY.md (namespaces `io.anfs`, `io.cnfs`, `io.lgat`, the type catalog), a JSON Schema, conformance examples that runtime vendors and tests |
| Event replay; history queryable; new components bootstrap from it | Real | the files are the permanent record, the stream keeps 90 days, anfsd ships the files' history when it first starts |
| Guaranteed delivery | Real | appending never blocks or fails; `Nats-Msg-Id` dedupes; durable consumers; the recorder keeps what other layers publish directly |
| Context graph: entity graph, data lineage, impact analysis | Ahead, no item | nothing builds it. Nearest: dsm's links and backlinks between records, cxm's contexts |
| Surfaces: dashboards, alert channels, a query API | Real | the ui's Events pages, Grafana, `anfs notify` (a space's `notify: person` rules), `anfs event ls`, the toolkit API |
| Autonomous: signals in, agents respond, nothing waits for you | Ahead | two Grafana alert rules and GlitchTip's new issues become events (`telemetry.alert`, `error.created`), and "no dispatch rule acts on them yet" (architecture/signals-events-work.md); an agent acting on them is anfs-rlvxb (draft, blocked) |
| One nervous system for the organisation, at every scale, in production | Changed | anfsd "never goes to production": it is a dev-environment tool, and what cnfs, LGAT and RWS inherit is the contract, implemented on their own infrastructure (AGENT-NATIVE-OVERVIEW.md, section 1; AGENT-NATIVE-REVIEW.md, section 7: an outbox, a bus gem) |
| Telemetry and events as one system | Changed, for the better | three layers with one job each: signals (the raw record), events (what someone may act on), work (what someone decided to fix); "signals are never the bug list" (signals-events-work.md). ans had no place for work at all |

### Agents (agents.md)

| ans | Now | Where, and why |
| --- | --- | --- |
| Builder agents: code, tests, deployments, configuration | Real | dispatched runs in jobs, chorus's workflow, skills (psm), items in a docs store. The website is not maintained by agents yet |
| Monitor agents: baselines, anomalies, causes | Ahead | Grafana's alert rules are the monitor today; the agent that reads the signals behind an alert and files one item is the dashed line in the signals page (anfs-rlvxb) |
| Healing agents: restart, roll back, scale, reconfigure | Ahead, no item | nothing heals; podman restarts what its policy says. Escalation exists: `anfs bug`, items, questions, notifications |
| Every agent action logged, a full audit trail | Real | `run.*` and `approval.*` events, an `actor` on every event, each run's record under anfsd's state |
| Configurable autonomy: auto, propose and wait, escalate; tune it as trust builds | Real | a space's `approvals:` (`auto`, or the person in `anfs inbox`), `rules:`, `notify: person`, dsm's questions; the policy (anfs-m1y4f) |
| The agent contract: structured configuration, health endpoints, documented failure modes, runbooks | Partly | policy is configuration (kernel AGENTS.md); `container.yml`, compose health checks; skills are the runbooks agents read; READMEs keep the gotchas. No machine-readable failure modes |
| Agent identity | Real, not in ans | actors, space ids, roles and leases, agm's agents, hrm's people |

### Primitives (primitives.md)

| ans | Now | Where, and why |
| --- | --- | --- |
| Business primitives (contacts, pipelines, invoices) composed into apps | Moved to cnfs | Rails engines: partitia (auth, telemetry), appwork (CRM, marketing), chatter, ... (ROADMAP-apps.md's layers, anfs-krnm); LGAT is built on them |
| The primitive contract: schema, events, OTel, health, deployed alone | Changed | what all layers share is the event spec; the rest is cnfs's engine conventions |
| The word "primitive" | Changed meaning | in anfs it names what the toolkit gives agents (AGENT-NATIVE.md's six) or the toolkit's kinds (ROADMAP-apps.md) |
| The primitive SDK | Changed | anfs-io/sdk is a client of the toolkit API (the Ruby gem `anfs-sdk`, generated from `rpc.discover`); scaffolding an app is cnfs's templates (ROADMAP-apps.md) |
| Primitives talk through the ANS, never by direct calls | Dropped | services call each other as services do; the bus carries facts, the tracker owns the record (AGENT-NATIVE.md, primitive 1) |

### The catalog (catalog.md, implementation/catalog-marketplace.md)

| ans | Now | Where, and why |
| --- | --- | --- |
| A catalog of ready-to-deploy applications | Changed meaning | the catalog is every resource of every source, merged by priority (`anfs catalog list`): packages, containers, images, skills, spaces, stacks. An app arrives as a container from any source (lgat's Twenty) |
| Contributors: build, conform, submit; the ecosystem lights up | Partly | anyone ships a source, a git repo; `from:` adapts a resource without forking it (concepts/resources.md). No submission or review flow |
| A curated catalog, then a marketplace with ratings and reviews | Ahead | anfs-ujoh1 (a curated, rated catalog for subscribers, every resource type: decided), anfs-kgb74 (the catalog as a hosted app on anfs.io) |
| Integration depth badges (native, wrapped, event connected, telemetry only) | Dropped | no item |
| The SaaS replacement thesis (Salesforce, QuickBooks, Jira, ...) | Moved | cnfs and the products; appwork's feature catalogs survey Twenty, HubSpot and Mautic, "features only, never code" (anfs-krnm) |
| Revenue: managed hosting, premium skills, support, certification | Moved | hosting is RWS; a subscription catalog is anfs-ujoh1 (who runs it is open: anfs-io, Roteoh or cnfs); consulting is Roteoh |

### The implementation notes (docs/implementation/)

| ans | Now | Where, and why |
| --- | --- | --- |
| An evaluation skill: assess a project's readiness | Real, generalised | the project-eval skill: an outside project against ours, written as an item with numbered recommendations (anfs-y3w6q, anfs-9s6kb and this one are its output) |
| An adaptation skill: wrap a project, package it, test it | Partly | pcm-containers (a service as a pcm container: compose file, `.env.schema`, dependencies, bind hooks) and pmm-images; no step for an OTel sidecar or an event bridge |
| A reverse-engineering skill: SaaS docs to primitive specs | Moved, by hand | cnfs's feature catalogs with provenance per row (anfs-krnm); no skill |
| The cluster as the ANS's first citizen | Real | cim's telemetry service on a site, node-exporter, Proxmox's notifications, alerts onto the bus |
| Twenty as a wrapped primitive (telemetry, webhook bridge, schema) | Partly | Twenty runs as lgat's container on postgres and valkey; no bridge, no schema |
| Notes, then tier plans in `docs/foundation/` | Changed | the docs store: ideas, plans and decisions as items and units (dsm's format); the website's own tier plans were moved there (anfs-h0i9) |

### Overall reading

Of the 56 rows, 19 are real, 10 partly, 14 changed, 5 moved, 3 dropped and 5 ahead (a row with
two marks is counted by its first).

- The lower half of ans is built, and often deeper than ans drew it: sources you own, declared
  configuration, the event log and the bus with a public spec, signals in a telemetry stack,
  agents with identity, dispatch, approvals and an audit trail. Things ans never imagined
  became central: the work layer (the docs store, items, questions, the guard), the toolkit API,
  and "every change shown and reversible".
- The upper half moved up a layer. Primitives, the CRM and the application catalog are cnfs's
  and the products'; "catalog" now means the resources of the sources. That follows the layering
  the person set (anfs, then cnfs, then the products), and AGENT-NATIVE.md's finding that the
  missing primitives were the agents', not the apps'.
- The heart of ans's metaphor is still ahead: the autonomous loop (a signal, a monitor that
  finds the cause, a healer that acts) and the context graph. Only the first link is built
  (alerts become events); the next is anfs-rlvxb; the healer and the graph have no item.
- One deliberate reversal: ans's nervous system ran the organisation in production; anfs's bus
  is a dev-environment tool and the contract is what travels. And the metaphor changed with it:
  from a body's nervous system to a chorus ("a chorus of machines singing in unison", the
  person's pitch of 2026-12-17 in anfs-j9ru).

## 2. ans's structure and tone for the user docs

### Structure: what ans does

- The README is a landing page in the order a newcomer asks: a one-line promise; the thesis as a
  quote; the problem ("The Shift"); the core idea with its metaphor; who it is for; a picture of
  the whole with every box a link; a table of the parts, "What it does" beside "Why it matters";
  two contrasts ("Don't Vibe Code. Build.", "Define the What"); a first concrete case ("Day 1");
  how to take part.
- Each architecture page has the same shape: what it is in one paragraph, a diagram, the parts,
  "What this layer guarantees" (to the layers above it), "Current status", then previous and next
  links. The pages read in one order, bottom up (overview, infrastructure, platform, nervous
  system, agents, primitives, catalog, back to the overview).
- The implementation notes say what they are for and when they go stale ("once an item has a
  plan, the plan is the source of truth").

### Today's user docs, beside it

- kernel/docs has the friendly rule ans lacked (kernel AGENTS.md, "The voice of `docs/`"): a page
  opens with the reader's situation and goal ("So you're setting up a home lab..."), then what
  they will have, then what they need, and introduces each tool in plain words before any table.
  The guides follow it well (home-lab.md, agents.md, security.md open that way).
- The README orders by category (What's new, Architecture, Concepts, Guides, Reference,
  Elsewhere), each entry a goal, not a tool. The Starlight build (website branch `9s6kb`) makes
  the sidebar from those sections, fails on a page the README does not reach, on front matter and
  on `:::` directives; Starlight's previous and next links follow the sidebar. anfs-9s6kb decided
  a newcomer's Help (Start here, Guides, Concepts, What's new) apart from the admin's
  (Architecture, Reference), and a Getting started tutorial.
- kernel's README orders by doing: what it is (a table of tools), "Two ideas shape everything
  else", the docs, a quick start, then recipes named by goal ("A terminal you'd want to live in",
  "Secrets and ssh, without private keys on disk"), down to "Removing it all".
- What today's docs do not have and ans did: a page that says why anfs exists and what it bets
  on; who it is for; a statement per architecture page of what the reader can count on; a fixed
  place for what is not built yet (security.md and the signals page each do it their own way: "a
  first draft", "Dashed lines are not built yet"); a deliberate reading order through the
  architecture.
- An aside, found while reading: `docs/releases/0-51.md` is reached from neither README (both
  still point at 0.50), which the Starlight build and the ui's Help test both reject.

### Tone: passages that work

These read as a person talking to a person, and the technique in each carries over:

- The thesis, still true, in one line:
  > Using nondeterministic agents to build deterministic infrastructure and applications.
- The reader's worry, as questions:
  > You can vibe code a CRM in an afternoon. But can it talk to your invoicing system? Can agents
  > monitor it at 3am? Can it heal itself when the database connection drops?

  The device works; the questions must be ones anfs answers today (can you rebuild the machine it
  runs on? can you see what your agent changed, and undo it?).
- A before and after, concrete to the noun:
  > A monitor agent doesn't just say "response time is elevated." It says "response time for the
  > CRM contact lookup is elevated because the database connection pool is saturated, which
  > started after the last deployment increased the batch import size."

  Today's signals page does the same with its 404 that raises no exception.
- Growth without re-platforming:
  > the same system that runs your side projects on a Saturday can run your production workloads
  > on a Monday.
- Trust as something the reader tunes, true today with `approvals:`:
  > Agents aren't unsupervised. The architecture supports configurable autonomy [...] so you can
  > tune the autonomy level as trust builds.
- The contrast, used once:
  > It's not "install this app and figure out how to connect it." It's "deploy this and it's
  > already part of your organization."

What does not carry over: the pitch's superlatives ("at light speed", "agents that never sleep",
"institutional knowledge made executable"); "This isn't X. This is Y." as a refrain; fragments
as a list of feats ("Fix a bug. Implement a feature for a prospective client while the sales team
is mid pitch."); Title Case headings; the construction-sign emoji on every status line; claims
with no command behind them. The house style is plain sentences, colons, sentence-case headings,
and every claim something the reader can run.

### Framing worth taking

- Problem, premise, promise: the order of ans's README, for a story page.
- "Each layer guarantees something to the layers above": true of anfs today in two places, the
  layering rule (core defines the contract, the extensions provide the adapter) for builders,
  and signals, events and work for consumers.
- "The P is a journey" (personal, private, public): today's path is one machine (ppm, your
  dotfiles), then your agents' work (a docs store, the agents stack), then several machines on
  one bus, then a site (cim, the home-lab guide). Public is RWS's.
- Honest status per page, which today's rule ("only what is true now", "no history") allows as
  long as it says what is not built rather than what is planned.

### How accurate each ans page still is

| ans page | Still true | Would mislead a reader today |
| --- | --- | --- |
| README.md | own your stack; the thesis line; agents watched and approved | the ANS as a product; primitives and the CRM; "agents that never sleep"; anfs.dev; the click links (maxcole/cnfs-infra) |
| overview.md | principles 2, 3 and 5 (agent native; nondeterministic agents, deterministic systems; own everything) | principle 1 (every component in the ANS, or it is not an ANFS application), 4 (composable primitives), 6 (Compose, Swarm, Kubernetes); the six layers |
| infrastructure.md | the home-lab ethos and origin story; declarative, reproducible configuration | PCS as a tool; one tool and the same commands from 1 to 1000 nodes; public cloud as anfs's |
| platform.md | little | the runtime spectrum, per-tenant isolation, service discovery and mTLS as guarantees; "PCS handles the setup" |
| nervous-system.md | events with schemas, replay, delivery; telemetry's three kinds; "nothing happens in silence" | the context graph, the autonomy ("telemetry flows in, events are routed, agents respond"), OTel by contract |
| agents.md | the audit trail, human in the loop and its three levels, nondeterministic agents and deterministic systems | builder, monitor and healing agents as running parts; the website maintained by agents |
| primitives.md | nothing of anfs's (it is cnfs's story now) | all of it, read as anfs |
| catalog.md | "you own all of it"; the dogfooding idea | the catalog of apps, the replacement table, the contributor flywheel |
| implementation/ | the evaluation idea (project-eval exists) | the wrapping depths, badges and phases as plans |

### Words: where ans uses one the glossaries avoid or define otherwise

| ans says | The glossaries | In the user docs |
| --- | --- | --- |
| "event emission", "emits and consumes events" (implementation/CLAUDE.md) | consumers': event, Avoid "emit an event" | a tool logs an event; anfsd publishes it to the bus |
| a machine for a physical computer ("a spare machine", "machines exist, are reachable") | consumers': machine is a virtual machine pmm runs; builders': fleet node, Avoid "physical machine" | no consumers' word yet for a physical computer (the home-lab guide also says "a few machines in a cupboard"): one to settle |
| the catalog (applications) | consumers': the catalog is everything installable from the sources | keep the consumers' meaning |
| the stack ("The Stack", "Full Stack") | consumers': a stack is resources installed together; builders': stack, the layer the extensions hold | "Agent Native Full Stack" as the name only |
| a layer (infrastructure, platform, ...) | consumers': one of several copies merged, the higher winning | "part" or "piece", as the overview says |
| a tenant (isolated per customer) | builders': anything acting on the bus by its public conventions | not in the user docs |
| a contract, an adapter (layer) | builders': what core defines, and a stack package's side of it | not in the user docs |
| "Observability Hooks" | consumers': a hook is a script a program runs at a point of its lifecycle | not this meaning |
| "Event Bus" | consumers': the bus | the bus |
| ANS, nervous system, primitive, platform, runtime | in neither glossary; "runtime" is a repository's name (anfs-io/runtime) | not in the user docs |
| organization | the docs' prose says organisation (the command is `anfs organization`) | organisation |
| ANFS | the docs write anfs | anfs, the full name spelled out once |

One more, for the recommendations below: "voice" is a builders' term (a named agent, the chorus),
so a guide to how the docs sound should not be called a voice guide; kernel AGENTS.md's heading
"The voice of `docs/`" uses it in the ordinary sense.

## Recommendations

1. A story page: `docs/start/the-story.md` in kernel/docs, the first page of the newcomer's Start
   here section (anfs-9s6kb's split), adapted from ans's README order: the problem ("The Shift",
   rewritten for a person and their agents), the thesis line, what anfs is in the pitch the person
   chose, the promises that are true today (your repo wins, a machine is disposable, every change
   shown and reversible, agents on a branch behind a plan, landed when you approve), who it is
   for, and a short "not built yet" (the loop from an alert to a fix). Plain Markdown, the friendly
   rule, no item ids.
2. A growth path, from ans's "The P is a journey": a section of the story page, one machine, then
   your agents' work, then several machines on one bus, then a site, each step linking its guide
   (Getting started, Keep your work in a docs store, Set up your agents, A home lab).
3. Two fixed sections on every architecture page, from ans's page shape: "What you can count on"
   (ans's "What this layer guarantees", as promises to the reader) and "Not built yet" (ans's
   "Current status", saying what does not exist, never what is planned or when): Overview,
   Signals, events and work, How the parts talk, Security first. They go into the docs skill's
   page rules (anfs-6j6jt).
4. A reading order for Architecture, as ans's previous and next links gave: Overview, Signals,
   events and work, How the parts talk, Security, in the README's order, which Starlight turns
   into the previous and next links.
5. A tone guide for kernel/docs, in the docs skill (anfs-6j6jt), not named a voice guide: the
   friendly rule from kernel AGENTS.md, ans's techniques that work (the reader's worry as
   questions anfs answers; a concrete before and after; one contrast, used once; at most one
   metaphor a page), what it forbids (superlatives, fragments as feats, Title Case headings,
   emoji, a claim with no command behind it), with the passages quoted above as its examples.
6. anfs-j9ru's landing page takes ans's README order with today's content (the pitch, the thesis
   line, the problem, what it is, who it is for, the picture of the parts, try it in five
   minutes, take part), and the website's six architecture pages go: the site links to
   docs.anfs.io, so there is one copy.
7. The thesis line, "Using nondeterministic agents to build deterministic infrastructure and
   applications", kept as the second line under the pitch, on the landing page and the story page.
8. The domain-modeling skill settles, with the person, the consumers' word for a physical
   computer (ans's and the home-lab guide's "machine" collides with pmm's), and adds the ans
   words the user docs must not use where they collide (ANS, primitive, and "layer" for a part)
   to the glossaries' Avoid lines.
9. Two ideas from ans with no item are filed in unit operations, after anfs-rlvxb: an agent that
   heals under the policy (restart, roll back, escalate, each an approval unless `auto`), and the
   context graph (what is linked to what, what a failure affects) for the agent that triages.
10. anfs-io/ans is archived on GitHub with one line at the top of its README: the first vision of
    March 2026, and where anfs is today (anfs.io and the story page). The person's step: it edits
    and archives a public repo.
