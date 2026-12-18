---
type: guide
title: "The chorus"
---

# The chorus

Every agent on every machine, working as one over the bus. This page is its structure: the words,
the chorus as a community with an id of its own, who a voice is, the roles, and what is still open.
What exists is said plainly; what does not is marked **planned** with its item. Started 2026-12-17
([anfs-wcj6](items/anfs-wcj6-chorus-md-the-structure-of-a-chorus.md)); the vocabulary is decided
([anfs-yrz1](items/anfs-yrz1-naming-chorus-is-every-agent-on-every.md)).

## The words

| Term | Meaning | In anfs today |
|---|---|---|
| **chorus** | every agent on every machine, working as one over the bus: one community | one hub and its leaves (core AGENTS.md, "The bus") |
| **section** | a machine: its agents sit together on one host | a host: `host` on every event, its own JetStream domain |
| **guest section** | a temporary host (a VM, a borrowed box) that joins and leaves | **planned** (anfs-j9p7, anfs-xfuc) |
| **voice** | a named agent: a role in a space, on a section; each session or run is one *sitting* of it | `actorrole` + `host` + `actorspace` (below) |
| **section leader** | a host's resident agent | anfsd; the always-on agent is **planned** (anfs-xfuc) |
| **lead** | a space's lead: the one agent to talk to about that space | the nearest `chorus:` stanza (decided, anfs-m2a6; **planned**); the `coordinator` lease today |
| **crew** | voices acting for a lead: its subagents, another host's session on its message | by convention (anfs-m2a6) |
| score, part, tutti, rehearsal | only where clearer: the backlog, an agent's work, a message to every host, a dry run | |

*Cori spezzati*, "split choirs": at St Mark's in Venice in the 16th century, separate choirs stood
in different lofts and sang one piece together, answering each other across the space. That is
the bus: each host keeps its own log and sings on its own; the hub hears every loft; a lead in one
loft answers a voice in another. Nothing central conducts: every section stays whole when the hub
is away, and catches up when it is back.

## The chorus: the unit of community

A chorus is **one hub, its leaves (the sections), the spaces worked on there, and the owners whose
hosts take part**. Today there is one: mbp2 the hub, Sapphire a leaf, one NATS account.

```mermaid
flowchart TB
  subgraph C["chorus w4m2q7hxr5 'home' (illustrative id)"]
    direction TB
    subgraph S1["section mbp2: the hub"]
      L1["section leader<br/>anfsd"]
      V1["voice: lead of anfs-dev<br/>claude, interactive"]
      V2["voice: maintainer<br/>dispatched run"]
    end
    subgraph S2["section sapphire: a leaf"]
      L2["section leader<br/>anfsd"]
      V3["voice: lead of lgat"]
      V4["voice: crew"]
    end
    subgraph S3["guest section: a temporary VM"]
      V5["voice: dispatched run"]
    end
    subgraph SP["spaces: across sections"]
      A["anfs-dev<br/>tkj76y3nfx"]
      G["lgat"]
    end
  end
  S2 -- leaf link --> S1
  S3 -- leaf link --> S1
  V1 -. leads .-> A
  V2 -. works in .-> A
  V3 -. leads .-> G
  V4 -. crew of .-> V3
  V5 -. works in .-> G
```

### The chorus id (proposed)

- **Format: the space id's**: 10 of `a-z0-9`, generated from `a-z2-7` (`w4m2q7hxr5`), plus a
  name for people (`home`). Short enough for a NATS subject token, an account name or a tailnet
  tag; the same generator as spaces (`anfs_space_id_new`). UUIDv7 stays the event id's: events are
  many and time-ordered, choruses few.
- **Minted on the hub, once**: when a host becomes the hub (`ANFS_NATS_HUB=true`), `anfs bus`
  writes `ANFS_CHORUS_ID` and `ANFS_CHORUS_NAME` into the hub owner's `nats.env` (committed in the
  owner's source, so a rebuilt or moved hub keeps the chorus). Never changed; moving the hub to
  Sapphire (anfs-ceeb, Needs 2) moves the line. **Planned.**
- **A section learns it on joining**: the hub stamps it into its `ANFS` stream's metadata
  (`chorus: <id>`); a leaf's anfsd already reads the hub's `ANFS` through the hub's domain (its
  recorder's durable), so it reads the id there and writes it into its `link.env`. A leaf
  configured with another id refuses to record and `anfs bus status`'s link row fails. **Planned.**
- **What belongs to it**: the hub and its JetStream domain; every leaf bound to it; the spaces
  whose events reach its `ANFS`; the owners' accounts on the hub and the shared `agents` account
  (anfs-ceeb); its leads. A section belongs to **one chorus at a time**, as a device is in one
  tailnet at a time.

### Several choruses on one tailnet (proposed)

**A chorus is a hub.** A second chorus (a staging chorus, a test chorus, an organization's own) is
a second hub with its own leaves. On one tailnet they are kept apart the way owners are
(anfs-ceeb): tags and grants decide which hosts reach which hub's leaf port. NATS keeps them apart
by construction: separate servers, separate domains, nothing shared.

**A chorus holds several owners.** anfs-ceeb's accounts are owners *inside* a chorus (rjayroach,
rws, lgat, cnfs on one hub), with the `agents` account for traffic between them. The person's
community spans owners; a chorus per owner would split it and turn every cross-owner message into
cross-chorus traffic.

**Between choruses: nothing until a need.** When one appears: a bridge between the two hubs'
`agents` accounts only (a leaf link bound to `agents` on each side), the remote chorus's subjects
prefixed with its id so owner names cannot collide (`anfs.agents.from.<owner>.>` from chorus B
arrives as `chorus.<B id>.anfs.agents.from.<owner>.>`). **Planned**, no item.

```mermaid
flowchart LR
  subgraph T["one tailnet: a tag per owner, grants say who reaches which hub"]
    subgraph CA["chorus A: home"]
      HA["hub mbp2<br/>accounts rjayroach, rws, lgat, cnfs, agents"]
      LA1["leaf sapphire<br/>rjayroach"]
      LA2["leaf bp1<br/>rws"]
      LA1 --> HA
      LA2 --> HA
    end
    subgraph CB["chorus B: staging"]
      HB["hub sg-1"]
      LB1["leaf vm-a"]
      LB1 --> HB
    end
    HA -.->|planned bridge, agents accounts only| HB
  end
```

## Identity: who a voice is

A voice is **(voice, section, space) within a chorus**: in the person's words, an agent's identity
is (agent, host, space), **separate from its connection**. The voice is the named agent (a role of
the space, `maintainer`, `lead`); a session or a dispatched run is one sitting of it; the
connection (a terminal, Remote Control, a NATS client, a harness process) comes and goes. A
session that reconnects or resumes (`claude --resume`) is the same sitting; a new run of the same
role on the same host and space is the same voice.

| Part | Today's field | Example |
|---|---|---|
| chorus | not on events; `link.env` (**planned**) | `w4m2q7hxr5` |
| section | event `host` (spec 1.3.0); the JetStream domain | `mbp2` |
| space | `actorspace` (a space id); the scope in `source` and the subject | `tkj76y3nfx` |
| voice | `actorrole`; the lease's role (`coordinator` today) | `maintainer` |
| the sitting | `actor` (`claude:<8 of the session>`, `<harness>:<last 8 of the run>`), `actorrun` (the run id) | `claude:2e9431a0` |
| owner | the NATS account (anfs-ceeb, **planned**); the subject's `<from>` token across owners | `rjayroach` |

- **Written** as `<voice>@<section>/<space id>` (`maintainer@mbp2/tkj76y3nfx`); across choruses,
  with the chorus id first (`w4m2q7hxr5/maintainer@mbp2/tkj76y3nfx`). A session with no role is
  its sitting (`claude:2e9431a0@mbp2/tkj76y3nfx`).
- **Attested where it can be**: a dispatched run's events are stamped by anfsd (actor, `actorrun`,
  `actorspace`, `actorrole`); what an interactive session writes is a claim. Across owners the hub
  attests the owner: only `<o>` may publish `anfs.agents.from.<o>.>` (anfs-ceeb, **planned**).
- **The chorus id is not on every event**: within a chorus it is implied by the bus the event is
  on. It is added at the bridge, where it matters (proposed; question 5).
- **Liveness is derived, never stored**: from the lease's heartbeat today (one host), and from
  presence on the bus **planned** (anfs-m2a6 S1, anfs-xfuc: the section leader as a NATS micro
  service).

## Roles, joining and leaving

- **Section leader**, one per host: anfsd ships, records, dispatches and lands (exists; dispatch
  on end to end, anfs-f03d, waits on the person's smoke test). The always-on agent beside it, a
  system service under its own user that wakes headless runs: **planned** (anfs-xfuc).
- **Lead**, one per space: decided as the nearest `chorus:` stanza up the tree, with today's
  per-host lease; the hub shows who leads what and flags two holders, no cross-host claim
  (anfs-m2a6, "build now" 3: **planned**). Today the `coordinator` lease is the nearest thing.
- **Voices**: crew (the lead's subagents; a session on another host acting on the lead's message)
  or **dispatched runs** (anfsd starts one from a rule in `space.yml`, in a job, under a budget,
  its result an event). Messages to a space reach its lead wherever it runs: **planned**
  (anfs-basy).
- **A section joins**: `ANFS_NATS_LEAF_URL` and the leaf's password in its owner's config, `anfs
  bus restart nats`: the link comes up, the hub sources its `ANFS` (exists). With accounts the leaf
  is bound to its owner's account (anfs-ceeb, **planned**); a guest section joins with a
  short-lived credential and leaves nothing behind (**planned**, anfs-j9p7).
- **A voice joins** when a session starts in a space (the harness adapter claims the lease;
  `agent.session.started` **planned**, anfs-m2a6 S1) or anfsd starts a run (`run.submitted`,
  `run.working`). It **leaves** at `run.completed|failed|canceled`, a session's end (**planned**),
  or when its lease expires.

```mermaid
sequenceDiagram
  autonumber
  participant T as a tool on sapphire
  participant D as anfsd, section leader (sapphire)
  participant V as voice, a dispatched run
  participant P as person (anfs inbox)
  participant H as hub (mbp2), the lead
  T->>D: report.filed appended to the log
  D->>D: shipped to its ANFS, dispatch consumer delivers it
  D->>D: a rule matches, budget, pause and breaker checked
  D->>V: run.submitted, then claude -p in a job, its own spool
  V->>V: works and commits in the job
  V->>D: events written to its spool
  D->>D: stamped (actor, actorrun, actorspace, actorrole) into the log
  V-->>D: exits
  D->>P: run.completed with its verdict, approval.requested
  P->>D: approve the merge
  D->>D: approval.given, merged, source.updated
  D-->>H: the hub's ANFS sources sapphire's
  Note over H: the lead sees the result, wherever it sits
```

## Decisions

Decided by the person on 2026-12-17 (anfs-wcj6): every recommendation below, option a in each.

1. **What a voice is.** anfs-yrz1 says a voice is one agent session; the identity decided since
   ((agent, host, space), apart from the connection) makes it durable. a) the voice is the named
   agent in a space on a section; a session or run is one sitting of it; b) keep voice = session.
   **Rec: a**: it is what lets a voice keep its identity across reconnects and runs; anfs-yrz1's
   table changes one line.
2. **The chorus id's format.** a) the space id's (10 of `a-z0-9`) plus a name; b) UUIDv7.
   **Rec: a**: it fits subjects, account names and tags, and spaces already use it.
3. **Where it lives and how a leaf learns it.** a) minted on the hub into the owner's `nats.env`,
   stamped into the hub's `ANFS` metadata, read by a leaf's anfsd into `link.env`; b) each host
   configured by hand. **Rec: a**: one source of truth, a mismatch is caught.
4. **Chorus and owners.** a) one chorus holds several owners (anfs-ceeb's accounts inside it);
   b) a chorus per owner. **Rec: a**: the community spans owners; ceeb's design stands unchanged.
5. **Several choruses.** a) a chorus is a hub; a second chorus is a second hub on the same tailnet,
   no traffic between them until a bridge of the `agents` accounts is needed, the chorus id added
   only there; b) one hub with an account per chorus; c) a `chorus` attribute on every event now.
   **Rec: a**: nothing to build today; b puts every chorus behind one hub's uptime; c is ceremony
   until two choruses talk.
6. **A section in one chorus at a time**, guest sections included. a) yes; b) a host may hold
   leaf links into two choruses. **Rec: a**: a NATS server can hold two remotes, but its spaces'
   events would then belong to two communities.
