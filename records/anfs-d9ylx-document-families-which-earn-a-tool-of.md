---
type: item
id: anfs-d9ylx
title: "Document families: which earn a tool of their own, as items have wim; the rest stay types under dsm"
kind: plan
state: draft
unit_id: 1y234rcrkc
needs: person
tags: [kiv]
name: cream
created_at: "2026-12-28T11:34:41+08:00"
generated: {by: claude-code, at: "2026-12-28T11:32:54+08:00"}
---

# Document families: which earn a tool of their own, as items have wim; the rest stay types under dsm

## Spec

The person, 2026-12-28 (lamb's log, then to the coordinator): "even in the Choir, the Document
Store section, it shows DSM talking to all these different kinds of documents and then also talking
to WIM. I'm not sure if that's exactly the way it should be. DSM does provide the interface to agents
and the ANFS UI. That part seems good. What seems incongruent ... is that we have a specialized tool
specifically for items and tasks ... what is the equivalent to WIM in the rest of our documents? Do
we need one? ... glossaries, guides, ADRs, that feels to me like a tool ... We already have WRM for
reports ... are there standards around these things ... Conventions, let's say, rather than maybe
standards, and we should probably also define that term." Then: "yes, start the document families
eval." Confluence and Notion are the documents' side as Jira is the tickets'. The changelog.md eval
is anfs-h88yz's: changelogs are only placed here.

The coordinator's test, to be tested: a family earns its own tool when it has states or a
lifecycle, verbs beyond create and edit, or its own derived data.

## Plan

The inventory, each family's conventions, the test tested, the outside systems and dsm's remit:
[the research](anfs-d9ylx-document-families-which-earn-a-tool-of.research.md).

**Verdict.** The person's instinct holds, and two families beyond items qualify: **decisions**
and **terminology** have actions, rules and derived data of their own, and dsm carries their code
today (ADR numbering, supersession and the frozen body in `docs.sh`; the glossary's shape and the
vocabulary check in `glossary.sh`), which is what venture's 2026-12-26 talk called dsm knowing
content. The **register** passes too and leaves dsm at its next change. Reports (rsm), releases
(vrm) and context (cxm) already are such tools. Everything else (guides, standards, research,
reviews, findings, notes, marketing) stays a plain document type under dsm. The test needed one
correction: since venture Q29 and Q32 a workflow is data in a document type, so states alone earn
nothing (guides would have qualified for a status field). Only items have a real second
implementation; silver Q15 keeps the documents in git and Markdown, so Confluence and Notion are a
bridge, not an adapter.

| Family | Count (anfs) | Tool now | Lifecycle | Conventions, and how close | Verdict |
|---|---|---|---|---|---|
| work: items, units, logs | 977, 47, 124 | wim | draft, ready, done, dropped (Q29's categories) | Linear's status types, Jira's categories: close; Backlog.md: mapped (lamb) | wim; task backends plug |
| decisions: ADRs, units' `D<n>` | 2 (+5 cnfs, 3 rws), 94 | dsm; wim | proposed, accepted (frozen), superseded | MADR 4 skeleton (rws's); anfs's, cnfs's Nygard-shaped | a tool of its own |
| terminology: two glossaries | 50 + 80 terms | dsm's lint; by hand | living | SKOS maps nearly whole (no broader, narrower); ISO 704; DDD | a tool of its own |
| register: notices | 0 (no register in the tree) | dsm | posted, in force | RACI's roles (Consulted, Responsible) | a tool, at its next change |
| reports | 7 | rsm | generated | none outside; claim, evidence, reconcile (magic) | rsm |
| releases | 1 | vrm | generated | lockstep, not SemVer-by-commit | vrm |
| context | 0 here | cxm | generated | none | cxm |
| questions | 9 | dsm | asked, answered | none | the platform |
| guides, consumers' docs | 4; 31 in kernel | dsm; by hand | draft, stable, deprecated | Diátaxis fits unnamed; tutorials missing | type |
| standards | 2 | dsm | draft, stable, deprecated | ours alone (see Q13) | type |
| research, reviews, findings | 74, 12, 7 | dsm `--attach` | none (the item's) | IMRaD's parts, verdict first; a radar's rings | type |
| notes, transcripts | 11 | dsm | free | none | type |
| marketing | 0 in a store (36 outside) | none | none | none found | type, once in a store |
| roadmap, deliverable | 2, 1 | by hand | living | none | wim's epics (FORMAT 5) |
| changelogs | 2 + 2 + 1 | by hand; vrm; rsm | released | Keep a Changelog: partly; Conventional Commits: trailers only | anfs-h88yz |

**Where it sits** (to replace lamb's, Q12): dsm is two things, the one interface over every family
and the store layer under them; each family with behaviour has its tool between the two.

Superseded by pasture's diagram of the document layers ([anfs-s38n0, section 4](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md#4-the-diagram); kernel `docs/architecture/document-layers.md`), pasture Q19: kept below for the record.

**Layered view, v1** (the person's shape, 2026-12-28, for review; dsm left out on purpose, placed
next). Three layers, each calling only the one below; a tool's backends are ours (`Quire <family>`,
placeholders) and an outside offering where one exists.

```mermaid
flowchart TB
  classDef ours fill:#dfe9f7,stroke:#3b6db3,color:#111
  classDef other fill:#f2f2f2,stroke:#888,color:#111,stroke-dasharray:4 3
  subgraph L1["Clients"]
    direction LR
    c1["agm, anfsd"]
    c2["agents, the person: the CLI"]
    c3["anfs ui"]
  end
  subgraph L2["Family tools"]
    direction LR
    wim["wim: work"]
    dec["decisions"]
    term["terminology"]
    reg["register"]
    rsm["rsm: reports"]
    vrm["vrm: releases"]
    cxm["cxm: context"]
  end
  subgraph L3["Backends: ours, and an outside offering where one exists"]
    direction LR
    qw["Quire WIM"]
    ow["Backlog.md, Linear,<br/>Jira, Asana"]
    qd["Quire Decisions"]
    od["log4brains, adr-tools"]
    qt["Quire Terms"]
    qr["Quire Register"]
    qrs["Quire Reports"]
    qv["Quire Releases"]
    ov["the forge's releases:<br/>GitHub, GitLab"]
    qc["Quire Context"]
  end
  L1 --> L2
  wim --> qw
  wim --> ow
  dec --> qd
  dec --> od
  term --> qt
  reg --> qr
  rsm --> qrs
  vrm --> qv
  vrm --> ov
  cxm --> qc
  class qw,qd,qt,qr,qrs,qv,qc ours
  class ow,od,ov other
```

The outside offerings are the ones known today (decisions' from a first look, not evaluated);
terminology, the register, reports and context have none named yet.

Superseded by pasture's diagram of the document layers ([anfs-s38n0, section 4](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md#4-the-diagram); kernel `docs/architecture/document-layers.md`), pasture Q19: kept below for the record.

**Layered view, v2: dsm placed** (the coordinator's proposal, 2026-12-28, for review). dsm
becomes three parts: **dsm** across the families (above the family tools), **dsm docs** for the
plain document types (a family tool like the others), and the **store layer** under the Quire
backends. Solid arrows go one layer down; the two dashed ones skip a layer (clients may call a
family tool directly; dsm keeps its own data, the typed questions and refs on any record, in
the store layer even when a record lives in Backlog.md, lamb Q3).

```mermaid
flowchart TB
  classDef ours fill:#dfe9f7,stroke:#3b6db3,color:#111
  classDef other fill:#f2f2f2,stroke:#888,color:#111,stroke-dasharray:4 3
  classDef dsm fill:#fbeccf,stroke:#b07a1c,color:#111
  subgraph L1["1. Clients"]
    direction LR
    c1["agm, anfsd"]
    c2["agents, the person: the CLI"]
    c3["anfs ui"]
  end
  subgraph L2["2. Across the families"]
    across["dsm: any record by id, search,<br/>typed questions, refs, validate the whole store"]
  end
  subgraph L3["3. Family tools"]
    direction LR
    wim["wim: work"]
    dec["decisions"]
    term["terminology"]
    reg["register"]
    rsm["rsm: reports"]
    vrm["vrm: releases"]
    cxm["cxm: context"]
    docs["dsm docs: guides, standards,<br/>research, reviews, notes"]
  end
  subgraph L4["4. Backends: ours, and an outside offering where one exists"]
    direction LR
    qw["Quire WIM"]
    ow["Backlog.md, Linear,<br/>Jira, Asana"]
    qd["Quire Decisions"]
    od["log4brains, adr-tools"]
    qt["Quire Terms"]
    qr["Quire Register"]
    qrs["Quire Reports"]
    qv["Quire Releases"]
    ov["the forge's releases"]
    qc["Quire Context"]
    qdoc["Quire Docs"]
  end
  subgraph L5["5. The store layer: dsm store, under the Quire backends"]
    store["layout, the tree of stores, ids, document types,<br/>attachments, the index, git, migrate"]
  end
  files[("git and Markdown")]
  L1 --> L2
  L1 -. "or directly" .-> L3
  L2 -- "each family's records through its tool" --> L3
  wim --> qw
  wim --> ow
  dec --> qd
  dec --> od
  term --> qt
  reg --> qr
  rsm --> qrs
  vrm --> qv
  vrm --> ov
  cxm --> qc
  docs --> qdoc
  qw --> store
  qd --> store
  qt --> store
  qr --> store
  qrs --> store
  qv --> store
  qc --> store
  qdoc --> store
  L2 -. "its own data: questions, refs, the index" .-> L5
  store --> files
  class qw,qd,qt,qr,qrs,qv,qc,qdoc ours
  class ow,od,ov other
  class across,docs,store dsm
```

Points to settle from it: whether **dsm docs** is part of dsm or a tool of its own name; whether
the store layer is a tool (`dsm store ...`) or a library the Quire backends share; and whether
Confluence and Notion, a bridge today (Q8), would become dsm docs' outside offering.

The eval's first diagram, kept for comparison:

```mermaid
flowchart TB
  classDef own fill:#dfe9f7,stroke:#3b6db3,color:#111
  classDef plug fill:#e3f3e1,stroke:#3d8b3d,color:#111
  classDef ext fill:#f2f2f2,stroke:#888,color:#111,stroke-dasharray:4 3
  subgraph clients["Clients: commands and RPC, never files"]
    ui["anfs ui: each tool's plugin"]
    agents["agents, the person: the CLI"]
    agm["agm, anfsd"]
  end
  subgraph store["The document store"]
    dsmi["dsm, the one interface<br/>show, list, search, ask, validate, over every family"]
    subgraph tools["Family tools: each its own actions and rules"]
      wim["wim: work<br/>items, units, epics, logs"]
      dec["decisions (new)<br/>ADRs; units' decisions through wim"]
      term["terminology (new)<br/>both glossaries, vocabulary"]
      reg["register (at its next change)<br/>notices"]
      rsm["rsm: reports"]
      vrm["vrm: releases"]
      cxm["cxm: context"]
    end
    plain["plain document types, dsm's own<br/>guides, standards, research, reviews, findings, notes"]
    dsms["dsm, the store layer<br/>layout, placement, document types, ids, refs,<br/>attachments, typed questions, git, the index, migrate"]
    files[("git and Markdown: the store, its child stores")]
  end
  subgraph tb["Task backends: an adapter package each"]
    native["Quire (placeholder), native"]
    blmd["Backlog.md"]
    linear["Linear (later)"]
    jira["Jira, Asana, others (later)"]
  end
  conf["Confluence, Notion: publish targets<br/>a bridge, none yet"]
  skos["SKOS, TBX: exports by protocol, when asked"]
  chg["changelogs: anfs-h88yz"]
  ui --> dsmi
  agents --> dsmi
  ui --> tools
  agents --> tools
  agm --> wim
  dsmi -- "a family's records: its tool's contract" --> tools
  dsmi --> plain
  tools -- "native records: through the store layer" --> dsms
  plain --> dsms
  dsms --> files
  wim --> native
  wim --> blmd
  wim --> linear
  wim --> jira
  native --> dsms
  term -. "vocabulary: every document, through dsm's search" .-> dsmi
  dsmi -. "publish" .-> conf
  term -. "export" .-> skos
  vrm -.-> chg
  class dsmi,dsms,wim,dec,term,reg,rsm,vrm,cxm,plain own
  class native,blmd,linear,jira plug
  class conf,skos,chg ext
```

**dsm, the platform** (research 6): layout and placement, the tree of stores, document types
(declared in meta, valued in `store.yml`, checked generically), ids, attachments, git and
trailers, the index and search fed by each owner, refs and backlinks, typed questions, validate
composing each owner's, migrate, and the one interface; and the owner of the plain types. No
family's content rules.

**Risks.** More tools (each a package, help, RPC, a ui plugin) for few files (2 ADRs, one
glossary a store): the case is behaviour, and the code exists, so it moves, as wim's did; the
vocabulary check reads every family through dsm's search, never files; the consumers' glossary is
in a product's repo, so the terminology tool writes it on a job's branch; ISO 704's text is
paywalled and Linear's types came through search (*unsure*).

**Needs the person:**

The test

1. A family earns a tool of its own by behaviour a document type cannot declare: actions of its
   own beyond the standard methods and its workflow's moves (its own content rules included), data
   it derives across documents, or a real outside system to front (silver rule 5). States and
   fields alone are a document type's, checked by dsm; a service every family uses (questions,
   refs, attachments, search) is the platform's. Rec: yes.

The families

2. Work, reports, releases and context keep their tools (wim, rsm, vrm, cxm); roadmap and
   deliverable fold into wim's epics, as FORMAT 5 says. Rec: yes.
3. Decisions earn a tool: ADRs' numbering, acceptance, supersession and frozen body move out of
   dsm into it, as wim's extraction did, changing nothing else; its name to domain-modeling.
   Rec: yes.
4. Its reach: a) ADRs only, the units' `D<n>` staying in wim's units and listed through wim's
   contract, one decision log; b) the units' decisions moved out of the units into its records.
   Rec: a.
5. Terminology earns a tool: both glossaries (the store's developers', the product's consumers'),
   terms written by its actions (add; a rename carrying the old word into Old names and Avoid), the
   vocabulary check reading other documents through dsm's search, the domains when pasture's
   (anfs-s38n0) glossary round settles them; dsm's glossary code moves to it and domain-modeling writes through
   it; its name to domain-modeling. Rec: yes.
6. The register passes the test and leaves dsm for a tool of its own at its next change (silver
   rule 9's "at the next touch"), not as a job of its own; venture Q27's "for now" ends then.
   Rec: yes.
7. Guides, standards, research, reviews, findings, notes and transcripts stay plain document types
   owned by dsm, each type's workflow declared as data; marketing documents join them when they
   enter a store, and earn a tool only when publishing or a calendar is asked for. Rec: yes.

Outside systems

8. Silver Q15 stands: documents stay git and Markdown; Confluence and Notion are met by a bridge
   (publish out, a one-time import in), never as an adapter of a family, until a named
   organisation asks for one (silver rule 2). Reverses nothing. Rec: yes.
9. Per family: wim plugs task backends (lamb; Jira and Asana as moon, anfs-1edxb); decisions and
   terminology own their format and export by protocol when asked (MADR Markdown already; SKOS or
   TBX); rsm, vrm and cxm own. Rec: yes.

The conventions

10. Each family's tool (and, for dsm's plain types, the type's standard) names the outside
    conventions it follows, how closely and where it differs, as this item's table does: MADR 4
    for new ADRs (the accepted Nygard-shaped ones stay, frozen), Diátaxis's four kinds named in the
    consumers' docs (tutorials the missing kind, the tutorial unit's), the glossary's fields mapped
    to SKOS's; where a convention costs nothing, we follow it. Rec: yes.

dsm

11. dsm's remit is the platform as listed above, the one interface over every family and the store
    layer under them, and the owner of the plain types; no family's content rules stay in it.
    Rec: yes.
12. This item's diagram replaces lamb's "Where it sits" once these are answered. Rec: yes.

The words (to domain-modeling; nothing settled here)

13. **convention** [developers']: a published practice followed widely without a formal standards
    body (MADR, Diátaxis, Keep a Changelog, Conventional Commits, IMRaD), between a **standard** (a
    formal body's: ISO, W3C, IETF) and a **house style** (ours alone: FORMAT.md, project-eval's
    shape). The collision to settle with it: the document type `standard` ("a living rule
    developers follow") is a house style by these words. Rec: yes, to the session, as proposed.
14. This item's working words, **family** (a group of document types one tool keeps) and **family
    tool**, to the same session, beside venture Q7's **domain** (DDD's bounded context), which "domain
    tool" would meet. Rec: yes.

**Follow-ups proposed** (filed after the answers):

- plan, dsm: the decisions tool extracted from dsm, ADRs and the decision log (Q3, Q4).
- plan, dsm: the terminology tool extracted from dsm, both glossaries and vocabulary (Q5).
- a line on the register's work in unit dsm: the move at its next change (Q6).
- idea, dsm: a Confluence and Notion bridge, publish and import (Q8).
- task, dsm: the conventions lines in each tool's README and the plain types' standard (Q10).
- task, dsm: lamb's diagram replaced by this one (Q12); the words to domain-modeling (Q13, Q14).

**Sources**: the research, part 8 (read 2026-12-28).

## Log

### 2026-12-28

- Layered views v1 and v2 marked superseded by pasture's (anfs-s38n0) diagram of the document layers (its Q19), a line above each; the families table stays, on hold.
- The person's shape (2026-12-28), replacing the coordinator's v2 for now: Quire is the product (how the documents relate, what they mean), our offering per document family against Jira, Backlog.md and the others (Quire for tickets; a Quire offering for decisions, its placeholder name to come). dsm, a tool or a service (dsmd, pros and cons open), manages the reads and writes to the git repo under every Quire offering, and only under them: a family on an outside offering (Backlog.md for tickets) does not use dsm, except what lamb Q3 keeps in the native store for a backend that lacks it.
- The person's idea (2026-12-28), not settled: dsm becomes the generic API for consumers (the ui, other tools: search across every child store of a store and the like), and dsmd a daemon that manages access to the underlying stores, whichever tool's they are (wim, rsm, ...). Kept with this item's kiv; to test against the ticketing vertical first (river, anfs-wlhl8).
- Kept in view (the person, 2026-12-28): the horizontal spread across document families waits; work goes down one vertical first, the ticketing system with several task backends (lamb, anfs-gbdqc). Its questions wait.
- Evaluated the document families (read only, nothing changed in code): an inventory of every document type in anfs's store (the only one in its tree) with cnfs's and rws's beside it, each family's conventions verified, the test adjusted (states alone are data), decisions and terminology earning tools, the register at its next change, a corrected diagram of dsm, the family tools and their backends; Q1-14 for the person
