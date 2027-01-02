---
type: item
id: anfs-pfjaa
title: "The docs store's layout: a section per kind of document, each written by one tool (format 3)"
kind: plan
state: dropped
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-rp3dk]
name: venture
created_at: "2026-12-25T20:31:43+08:00"
closed_at: "2026-12-28T17:34:35+08:00"
generated: {by: claude-code, at: "2026-12-25T20:31:24+08:00"}
---

# The document store's layout: a section per kind of document, each written by one tool (format 3)

The standard layout of every document store, decided here in anfs: anfs's, cnfs's and rws's stores follow it,
then every organisation's. It supersedes [fern (anfs-534os)](anfs-534os-dsm-several-builders-glossaries-a-store.md)'s
glossaries and gives [jungle (anfs-vpn5h)](anfs-vpn5h-dsm-store-path-cd-a-docs-store-s.md)'s
`dsm store cd|path` its second argument. A design and no code: the work is filed as child items once Q1-Q16 are answered.

## Superseded by pasture

Dropped (the person, 2026-12-28): superseded by
[pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the one item for
Quire, the document types and the document layers. Where each part went:

| Here | In pasture |
|---|---|
| Q29 (tools bind to a state's category), its workflow spike | Q7 |
| Q36 (workflow, category) | Q8 |
| Q34 (overtaken by Q40) | Q9, Rec: drop |
| Q19 (a store is its own context), open | section 7, the document store's own round |
| Q1-Q16, retired by Q31: Q7-Q9; Q11; Q12, Q15-Q16 | section 7: the glossary round; reports and releases; the document store's own round |
| the items round (tag vocabulary, epics) and its Blocked by line | section 7, the next round, after pasture's answers and optic |
| the rounds' order (the store, items, units, ... attachments) | section 7 |
| the decided rules (Q21, Q22, Q27, Q28, Q30-Q33, Q35, Q37-Q40) | section 6 |
| validation and linting (the person's direction) | section 6, the checks |
| the glossary job's leftovers (the ui's strings, Q38's page) | section 6 |

## The problem: a kitchen sink

The store began as `units/` and `items/`; every kind since was dropped wherever its writer put it.
Counted 2026-12-25 (`find`, files by kind):

- **anfs's root holds 10 files beside README.md, of 6 types and none**: two roadmaps, a deliverable, the glossary, two guides
  (`AGENT-NATIVE-OVERVIEW.md`, `COMMANDS.md`), a note, a review (`AGENT-NATIVE-REVIEW.md`), format 1's
  `MIGRATION.md`, an untyped `BACKLOG.md` stub that says it moved, and a `.DS_Store`.
- **Directories no rule names**: anfs's `dev-process/` (guides and notes), `reviews/` (one standalone review),
  `notes/` holding six evaluations that are research (`cim-eval.md`, `herdr-eval.md`, ...); cnfs's
  `glossaries/partitia.md` (a glossary typed `note` so lint skips it), `experts/` (17 files for outside
  experts), `notes/archive/adrs` and `plans`.
- **The same thing named three ways**: decisions are `adr/` in anfs and rws, `adrs/` in cnfs; a unit's log is
  `.log.md`, `.progress-log.md` and `.patrol-log.md` in one cnfs unit (9 units have two or three).
- **Attachment parts invented per writer**: anfs's items have 14 part names beyond FORMAT's (`.04a-log`,
  `.polish-log`, `.time-log`, `.statusline-log`, `.fleet`, `.flows`, `.critique`, `.audit-core`, `.inventory`,
  `.residue`, a `.residue-remove.sh`); 1,124 Markdown files in `items/`: 928 items, 196 attachments.
- **A release in three places**: vrm's record in the store (`records/lhk2mal9p6-anfs-0-51-0.md`), rsm's release notes
  as a report (`records/anfs-86cxh-release-notes-2026-12-23.md`), consumers' "What's new" in kernel
  (`docs/releases/0-51.md`). Reports are one flat directory of every entry's runs.
- **One glossary a store**, so cnfs cannot say IAM Account and CRM Account; agents' documents (store
  AGENTS.md in cnfs only, the space's AGENTS.md in its source, skills) follow no rule.
- **Agents choose paths.** `dsm doc create` places what it covers, but a unit, a unit's attachment, a
  decision, a glossary term, a roadmap line and a moved document have no command, so the writer picks
  a path (below, "What dsm places today").

## What makes wsm's design clean, applied here

1. **Few nouns, each one thing, named for what it is** (organisation, space, source, repository): a
   store's top-level directory is a **section** named by the noun a reader looks for, never by a tool.
2. **Every key has one owner** (space.yml's blocks by package, anfs-98gdy): every section has one tool
   that writes it, and `.anfs/store.yml` is keyed by tool the same way.
3. **Convention, not configuration**: the sections and their names are the format's, the same in every
   store; a store declares only what is its own (an extra section, its products).
4. **Named, never pathed** (`wsm cd <space>`, ids not paths): `dsm store cd|path <store> [section]`, and
   the agent names a document's type, never its path.
5. **One copy, linked** (a source linked into a space): users' docs stay in the product they describe;
   the store names them as a linked section and reads them.
6. **The tree reads up** (a child space's store holds what differs): unchanged.
7. **Checked against a schema** (`wsm validate`): `dsm validate` fails a file outside its section.

**The organising rule: a section per kind of document, named by its noun, written by one tool, under
that tool's key in store.yml.** By tool alone was weighed seriously and rejected for paths: dsm owns
nine of the twelve kinds, so `dsm/` would be the kitchen sink renamed; tool names leak into what people
browse (GitHub, the ui) and break on a rename (`records/mwuwe6que9-chorus.md` outlived chorus). It is right for
*configuration and ownership*, which is where it is used. By audience fails because the work is read by
everyone and a release has two audiences; by lifecycle splits one reader's search over three directories.
Audience and lifecycle are each section's attributes, shown by `dsm store show`, not directories.

## The tree

```
<store>/                    OWNER   AUDIENCE                 HOLDS                                LIFECYCLE
├── README.md               dsm     people: the front door   what the project is; sections table  living; table generated
├── AGENTS.md               dsm     agents: the front door   the map, the rules; sections table   living; table generated
├── .anfs/                  dsm     dsm                      id, store.yml, commits-map, migration.md  dsm's own
├── roadmap/                dsm     the person, developers   roadmap*.md, deliverable.md          living
├── units/                  dsm     developers, agents       <unit>.md, its catalog, attachments  idea → active → done (derived)
├── items/                  dsm     developers, agents       <id>-<slug>.md, attachments, qa.yml  draft → ready → done|dropped
├── decisions/              dsm     developers, agents       ADRs (MADR 4)                        proposed → accepted (frozen)
├── glossary/               dsm     developers, agents       shared.md, <domain>.md               living, a term a commit
├── standards/              dsm     developers, agents       standards                            draft → stable → deprecated
├── guides/                 dsm     developers, agents       developers' guides                   draft → stable → deprecated
├── notes/                  dsm     anyone                   working notes, notes/archive/        free; promoted or archived
├── reports/<entry>/        rsm     the person               <YYYY-MM-DDTHHMM>.md                 generated, never edited
├── releases/               vrm     the person, developers   <release>-<version>.md, .notes.md    generated, never edited
├── context/                cxm     agents                   a space's context documents          generated
└── (linked) consumers/<product> → <product repo>/docs/    users: concepts, guides, glossary, "What's new"   versioned with the code
```

- **The root holds the two front doors only.** Their sections tables are generated between markers
  (`dsm store render`, as a unit's item list is: the one kind of generated text committed).
- **A store's own section** (cnfs's `experts/`) is declared in `dsm.sections` with its audience and the
  types it holds; an undeclared top-level directory is a fail.
- **Items and units keep their paths**: 1,124 files and every `Dsm-Item:` stay put; ids, not paths, find them.

## Audiences, and agents' documents

- **Users (consumers)** read the product's docs: its repo's `docs/` (kernel's concepts, guides, reference,
  releases, its glossary), versioned and installed with the code, so the ui's Help reads the copy that
  matches the installed version. The store names each product in `dsm.products` and lints its words.
- **Developers** read the store: everything above but `consumers/`.
- **Agents read the same documents as people: no variants, no generated copies.** What is the agents'
  alone lives in three fixed places: the store's AGENTS.md (the map), the repos' and spaces' AGENTS.md
  (wsm's files, where harnesses look), and skills (psm's, in sources: procedures that link a standard or
  guide, never restate it). A guide may end with an `## Agents` heading for what only an agent needs;
  no `audience:` front matter, since the section says it.

## Glossaries: a domain each, DDD's bounded contexts

- **A domain** (DDD's bounded context; "context" is taken by cxm's documents, Q7) is a part of the store's
  work with words of its own: `glossary/<domain>.md`, `type: glossary`, `units: [...]` in its front matter.
  A unit is in one domain at most; `glossary/shared.md` holds the words every domain uses.
- **A term is unique within its domain**, so IAM's Account and CRM's Account are both terms; a shared
  term is never redefined by a domain; outside its domain a term is said qualified ("IAM Account").
- **Avoided words are scoped**: a domain's in its units' items and documents, the shared glossary's everywhere.
- **The consumers' glossary is a product's**, in its user docs (`docs/concepts/glossary.md`), terms unique
  per product; a developers' glossary links a consumers' term, never defines it.
- **Everything else stays in the store** (the person, against Pocock's layout): no `GLOSSARY.md`,
  `CONTEXT.md` or `docs/adr/` beside the code; the store's tree (space.yml) ties the words to the repos.
- anfs's domains, from its glossary's groups: shared, fleets, bus, agents, docs. cnfs's: shared (URN,
  partition, tenant, engine, host app) and each engine or gem with words of its own (iam, crm, books,
  bookings, tenanted, ...), the person's 2026-12-25 view. rws: shared only, until it needs more.

## Releases, reports, items, units, logs, attachments

- **A release is written once in each audience's place**: vrm's record `releases/<release>-<version>.md`,
  its notes as its attachment `releases/<release>-<version>.notes.md` (rsm's release-notes output, no
  longer in `reports/`), and consumers' "What's new" in the product's `docs/releases/` (vrm's `notes.publish`).
- **Reports by entry**: `reports/<entry>/<YYYY-MM-DDTHHMM>.md`, so a report's history is one directory.
- **Attachment parts are a closed set**, for items and units alike: `log`, `research`, `review`,
  `findings`, each with an optional `-<topic>` (`.log-progress.md`, `.review-workos-2026-12-18.md`), plus
  `.qa.yml` and one directory `.<part>/` for raw evidence (transcripts, scripts, screenshots).
- **A document attaches to its work** when it serves one item or unit (an evaluation is research of the
  item that asked for it); only what serves none is a note.

## How tools find their part: store.yml by tool

```yaml
# dsm: the store, its sections, its work and its documents
dsm:
  prefix: cnfs
  format: "3"
  priorities: {1: a small team would miss it in the first week of daily use}
  planned: [marketing, social]
  products: {partitia: cnfs/partitia, appwork: cnfs/appwork}   # linked sections: consumers/<product>
  sections: {experts: {audience: domain experts, types: [note, guide]}}   # the store's own
  glossary: {vocabulary: warning}
# rsm: its settings for this store's reports (a block only when a tool has one)
rsm: {}
```

dsm's keys move under `dsm:` (as anfs-98gdy moved space.yml's); each tool reads only its block, and
each block is checked by its package's `store.schema.yml` (as `section.schema.yml` checks space.yml's).
Tools still write through dsm (`dsm doc create --from`, anfs-860hm), so the section's path is dsm's alone.

## The agent names the type, dsm places it

The person's model holds for most kinds today and becomes a rule: **an agent says what a document is;
dsm chooses its path, its front matter and its name** (`--name` at most a file name).

- **What dsm places today**: items (`dsm create`), an item's research, review and findings (`--attach`),
  adr, standard, guide, the one glossary and note (`dsm doc create --type`), a tool's report, release and
  context (`--from`), log lines (`dsm log create`), questions (`dsm ask`), notices (`dsm notice post`).
- **What agents write by hand, so the path is theirs**: units, a unit's attachments (cnfs's 10 reviews),
  a unit's decision `### D<n>.`, glossary terms, catalog rows, roadmap lines, attachment directories and
  other parts, and any move or retype (the anfs root's guides, `reviews/`, `notes/*-eval.md` came so).
- **Missing commands**: `dsm unit create`; `dsm create --attach <part> <unit|item>` for every part and
  `--attach files`; `dsm decision create --unit`; `dsm glossary create <domain> --units` and `dsm glossary
  term add|set <domain|product> <term>`; `dsm feature create <unit>`; `dsm roadmap add <id> --now|next|later`;
  `dsm doc move <path> --type` (re-homed, links rewritten); `dsm store init` and `dsm store render`.

## Skills, and how DDD and grilling become dsm material

The **dsm skill owns the store's design**: a Layout section (the rule, the sections, "name the type"),
and `references/setup.md` for a new store, which an agent setting up a space follows: `wsm create -i`
asks dsm's block (own store or the parent's), then `dsm store init -i` asks the store's questions (its
prefix, its products and their repos, its first domains, grilled with the person). No new skill:
orient reads a store, domain-modeling writes words, both through the dsm skill's commands.

| Output of a grilling session | Written by | As | Command |
|---|---|---|---|
| a design to decide | the session talking with the person | a plan item, its questions | `dsm create --kind plan --needs person`, `dsm ask` |
| an evaluation behind it | a subagent | the item's research | `dsm create --attach research` |
| a word settled (the person's answer) | that session, domain-modeling | a term in its domain's or product's glossary | `dsm glossary term add` |
| a domain found | that session | `glossary/<domain>.md` | `dsm glossary create` |
| a decision in one unit / across units | that session | a unit's `D<n>` / an ADR | `dsm decision create --unit` / `dsm doc create --type adr` |
| what happened | any | the item's log | `dsm log create` |

A subagent never settles a word or a decision: it proposes them as the item's questions. Upstream
`grill-with-docs` calls `domain-modeling` by name and so gets ours, which writes only through dsm.

## Sections and `dsm store cd|path`

`dsm store path [store] [section] [product|domain]`, and `cd` the same through dsm's shell function
(jungle): `dsm store cd anfs items`, `dsm store path cnfs glossary iam` (the file), `dsm store cd cnfs
consumers partitia` (partitia's `docs/`). A first argument that is a section's name and no store's is the
current store's section (`dsm store cd decisions`); a prefix may not be a section's name. `dsm store show`
lists `SECTION OWNER AUDIENCE TYPES FILES PATH`; completion offers stores, then sections, then products or domains.

## What `dsm validate` checks

- **[layout]** (fail): a root file other than the front doors; a top-level directory that is no section;
  a typed document outside the section that holds its type (fix: `dsm doc move`).
- **[attachment]**: a part outside the closed set (fail); **[front-door]**: a sections table out of date (warn).
- **[glossary]** per domain and product: a term once in its domain (fail), a shared term redefined
  (fail), a unit in two domains (fail), `units:` resolve (fail); **[vocabulary]** scoped to the domain.
- **[store]**: each block of store.yml against its tool's schema; an unknown block (warn).
- **[consumers]**: each product's repo is in the tree and has its `docs/` (fail); a `GLOSSARY.md`,
  `CONTEXT.md` or `docs/adr/` in a repo of the tree (warn: it belongs in the store).

## The migration: format 3, one `dsm migrate --to 3`

Paths move, so this is format 3, one step per store and no compatibility (nothing is in production): it
includes 2.6's steps (rws is at 2.1), writes the moves with `git mv`, rewrites links (`--move`'s code),
and records old → new in `.anfs/migration.md`. The person runs it on each store, the end-to-end test,
when no job has the store open (`agm job list`).

- **anfs**: the two guides → `guides/`; `AGENT-NATIVE.md` → `notes/`; `AGENT-NATIVE-REVIEW.md` and
  `records/lxl1qgjydf-claude-settings.md` → their item's review, else `notes/`; `ROADMAP*.md`, `DELIVERABLE.md` →
  `roadmap/`; `MIGRATION.md` → `.anfs/`; `BACKLOG.md` and `.DS_Store` deleted; `adr/` → `decisions/`;
  `dev-process/` → `guides/` and `notes/` by type; `notes/*-eval.md` → research of the item its
  `items:` names (else stays); the odd parts renamed to the set; reports into `reports/<entry>/`, the
  release notes beside their release; `GLOSSARY.md` split into `glossary/` (the split proposed as questions).
- **cnfs**: `adrs/` → `decisions/` (names kept, `docs.adr` gone); `glossaries/partitia.md` → `glossary/`
  domains; units' logs to `.log-<topic>.md`; `experts/` declared a section; AGENTS.md given the table.
- **rws**: `adr/` → `decisions/`; `products: {infra: rws/infra}`; 2.1 → 3.

## Size

Large, six child items in order: (1) FORMAT.md 3, store.yml by tool, sections, `[layout]`, `dsm store
show|render|init`; (2) domains (fern's work, reshaped); (3) the placement commands; (4) `dsm migrate --to
3`, then the person runs it on the three stores; (5) rsm's reports by entry and vrm's notes beside the
release; (6) the ui's Documents and Glossary pages by section and domain, the dsm and domain-modeling skills.

## Risks

- **Links outside the store** (code READMEs, AGENTS.md, skills naming `docs/adr/...`) are not rewritten:
  the migration lists every hit it finds in the tree's repos (`rg -L`) for a follow-up commit there.
- **A flag day**: an older dsm misreads a format 3 store, so every host updates dsm before the store's pull.
- **The glossary split needs judgement**: which domain a term and a unit belong to is the person's, asked once.
- **Open branches** that touch moved files conflict: migrate when no job has the store open.
- **Upstream skills** that write files beside code are caught only by `[consumers]`'s warning.

## The discussion of 2026-12-26: dsm as the store layer

The person, before answering Q1-16 (in the coordinator's session): dsm should manage the store and
nothing of its content. Items and units are one tool's content, as reports (rsm), context (cxm) and
releases (vrm) are others'; a `dsm glossary` command gives dsm too much knowledge of content. dsm
is the lowest layer of the document stack; each tool above it declares its document types and asks
dsm to store them, as tools contribute blocks to space.yml; items and units move to a tool of
their own. With no leaks between layers, a document's content can be rendered per audience (after
a release: a changelog for developers, a manual for users, marketing for the website, notes for
agents). The coordinator's diagram:

```mermaid
flowchart TB
  subgraph R["Renditions: one source, an output per audience"]
    direction LR
    rel["vrm: changelog (developers)"]
    rep["rsm: reports (the person)"]
    help["ui Help, manual (users)"]
    web["website (marketing)"]
    agt["agents' notes (agents)"]
  end
  subgraph C["Content tools: each declares and owns its types"]
    direction LR
    work["work tool: items, units, logs, catalog"]
    words["glossary, decisions (domain-modeling)"]
    ctx["cxm: context"]
    regi["register: notices"]
    rs["rsm, vrm: reports, releases"]
  end
  subgraph S["dsm: the store"]
    dsm["types from declarations · placement, ids, aliases · schema check · search · git history and trailers · questions · validate · migrate · store ls/cd"]
  end
  pkg["package.yml meta: documents (each tool's types)"] -.->|declares| dsm
  R -->|"read via the owner's commands or dsm's query"| C
  C -->|"create, read, update by type"| S
  S --> repo[("the space's docs repo: store.yml, a block per tool")]
```

Asked (answered below):

17. Rework this proposal on the layered design: dsm the store layer only (types declared in each
    package's `package.yml`, a block per tool in `store.yml`), items, units and logs moved to a new
    tool, reads across layers only through the owner's commands or dsm's query, renditions per
    audience; Q1-16 asked again against it, the new tool's name, who owns glossaries and ADRs and
    where questions to the person live as questions. Rec: yes.
18. One store per space now (`role:` declared by every type, default `docs`), or a store per role.
    Rec: one; replaced by Q19.
19. The principle: a store is its own context and a space only one of its consumers. (1) The rule
    "no store here: the nearest above" is the consumer's (wsm's), not dsm's. (2) dsm's core works
    on a store path and needs no wsm. (3) The repositories whose commits a store's items count are
    the store's to declare, not its space's. (4) Settings split by subject: about the documents,
    the owning tool's block in `store.yml`; about how a consumer uses the store, the consumer's
    binding. (5) Q18 follows from it: several stores by role are several bindings on the consumer's
    side. Rec: yes.
20. A store found by walking up the directories, `docs/` a fixed path, no binding in space.yml.
    Rec: yes; dropped by Q22.
21. The store's marker: `store.yml` at the store's root (`id:` a key of it, `.anfs/` gone, the
    commits map the work tool's data), or `.anfs/store.yml` in any repo. Rec: the root.
22. How a space names its store: (a) dsm's block, singular, `dsm: {store: <repo name>}`, a store
    per role later `dsm: {stores: {<role>: <repo>}}`; (b) `role:` on `repositories` entries (the old
    shape anfs-98gdy removed); (c) Q20's walk. Rec: a.

**Decided:** (the person, 2026-12-26) Kept as they are (the coordinator explained what exists):
a space with no store reads the nearest store above it; a space's writes go to its one store only;
`register:` is no store of its own, the register tool's settings are its block (point 3 of the
discussion). Q22 a: dsm's block names the store, singular, `dsm: {store: <repo name>}`, the repo
named and cloned anything; a store per role later in dsm's block; Q20 dropped; Q21's root
`store.yml` kept as the marker. Q18 replaced by Q19. Q17 and Q19 are open.

**Decided:** (the person, 2026-12-26) Q27 yes: step 1 is extracting wim (work item manager) from
dsm, changing nothing else (items, aliases, logs, the after graph, units, their decisions and the
catalog, the ui's records pages move; the store, docs, search, index, git, questions, validate,
migrate and config stay; notices stay for now); a plan first, an inventory and the contract
reviewed before any code; then a review of the layering; then this item's remaining questions
(Q1-26) are taken again. Q17 is replaced by this; Q19 and Q21-26's contract and selection points
wait for the review. Discussed and kept for then: Q23 (contract in package.yml, configuration in
store.yml), Q24 (no new file: space.yml and store.yml only), Q25 (a setting in the context it is
about), Q26 (selection by query, audiences on the content).

## The sub-store design (2026-12-27): one kind of document at a time

The person, after wim's extraction (step 1, landed): resume the store's design from the glossary up,
one sub-store at a time. A store holds **sub-stores**, one per document type; each sub-store has
its own `store.yml` saying what its documents are: the valid front matter, and for a field with a
closed set, its valid values. Today that knowledge is in three places: FORMAT.md's tables (prose),
each tool's code (wim's `WM_KINDS="plan bug idea task"`, `WM_STATES` in `wim.sh`, enforced by
`lint.sh`), and `package.yml`'s `meta.kinds` (files, place, id, alias, field *names*, no values);
the store's own `.anfs/store.yml` holds only prefix, format and the glossary's level.

An items sub-store's `store.yml`, for illustration only:

```yaml
type: item          # the type its documents are
owner: wim          # the one tool that writes them
place: "{id}-{slug}.md"
id: prefix
fields:
  kind:     {required: true, enum: [plan, bug, idea, task]}
  state:    {required: true, enum: [draft, ready, done, dropped]}
  unit:     {ref: units}
  after:    {list: true, ref: items}
  priority: {integer: [0, 4]}
```

The order proposed: the store itself (what every sub-store shares, its `store.yml`'s shape), then
items, units, decisions, glossary, standards and guides, notes, reports, releases, context,
attachments.

Asked (answered below):

28. The word: the store's top-level part is a **sub-store** (the person's word), not venture's
    "section": it has a `store.yml` of its own, so it describes itself and could live elsewhere
    (a product's users' docs, linked in), and "section" stays free of space.yml's sections (Q10
    withdrawn). Rec: yes.

**Decided:** (the person, 2026-12-27) Q28 yes: a store's top-level part is a sub-store, each with
its own `store.yml`; Q10 withdrawn. And the person's direction: an organisation's valid values
(its states, its kinds) are the store's, in the sub-store's `store.yml`, since the store describes
itself; the tools become pluggable, wim shipping its standard set (state transitions, before and
after a change such as done), so one store's workflow can differ from another's (marketing with
three states, product with five).

Asked:

29. Tools bind to a state's **category**, never its name: each state a sub-store's `store.yml`
    lists declares one of a closed set the tool defines (wim's: `open`, `active`, `done`,
    `dropped`), and wim's behaviour (the ready queue, blocked, a unit's derived progress, `closed:`,
    an alias released) keys off the category; the store names, orders and adds its own states and
    their allowed transitions. Rec: yes.

**For the items round** (the person, 2026-12-27): a tag the person uses for a body of work
(`fleet`: every item about a machine's state, keys, the tailnet) and an epic (fleet's three use
cases: personal, package manager only; a single user on anfs; a fleet on anfs) should be things
the store supports deterministically: a tag vocabulary the store declares (its valid values in the
sub-store's `store.yml`, so validate catches a misspelt tag), and an epic, either a kind the
store adds (Q29's store-defined values) or a parent of items; settled with the items sub-store.

Blocked by (moved to pasture, section 7): the items round waits for Quire and the layers from client to store, [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md),
and dsm's readers on wim's commands, [optic (anfs-akuyt)](anfs-akuyt-dsm-s-readers-as-consumers-of-wim-s.md): river (anfs-wlhl8),
the task contract it waited for before, was dropped 2026-12-28 with the Backlog.md and Jira task
backends; the round is then held on Quire's item model.

**Units and epics** (the person's question, 2026-12-27): with epics (fleet), units would still be
needed as collections of related items, belonging to the epic? The coordinator: the consumers'
glossary defines a unit as "a group of items that share one objective, with the decisions made along
the way", but the 50 units are used as parts of the project (agm, ui, dsm, pcm, setup), long-lived,
each holding its decisions (`D<n>`) and feature catalog; that is a component, not an objective. An
epic (fleet) crosses several of them (pmm, tsm, agm, ui, setup), so units under an epic would
scatter each part's decisions over epics; two axes instead, and the groups inside an epic (fleet's
three use cases) are child epics.

Asked:

30. Two axes, not a hierarchy: a **unit** is a part of the project (long-lived: its decisions, its
    feature catalog; the glossary's definition changed to say so), an **epic** an outcome that
    crosses units, ordered against other epics, done when its items are (derived); an item has one
    unit and at most one epic; the groups inside an epic are child epics. "Epic" enters both
    glossaries (Avoid: milestone, initiative; DELIVERABLE's `M<n>` milestones fold into epics).
    Rec: yes.

Q30 kiv (the person, 2026-12-27, on the phone): a yes in principle, not decided; the person reviews
it again at the keyboard before anything is implemented or the glossaries change.

**Decided:** (the person, 2026-12-27, at the keyboard) Q30 yes, with one change: the groups inside
an epic are **sub-epics** (not child epics), as subspace and sub-store are.

Asked (retired by Q31):

1. The organising rule: a section per kind of document, named by its noun, written by one tool, under that
   tool's key in store.yml; not directories named by tool, audience or lifecycle. Rec: yes.
2. The sections and their names are the format's, the same in every store (cnfs's `adrs/` goes); a store's
   own section only by `dsm.sections`. Rec: yes.
3. `adr/` becomes `decisions/` (MADR's own default, `dsm decision`'s noun), ADR file names kept. Rec: yes.
4. The root holds README.md and AGENTS.md only, their sections tables generated; the roadmaps and the
   deliverable go to `roadmap/`. Rec: yes.
5. Users' docs stay in each product's repo, versioned and installed with it (the ui's Help reads them), named
   by `dsm.products` as linked sections `consumers/<product>`; every developers' document is in the store. Rec: yes.
6. Agents read the people's documents, no variants; agents' own material only in AGENTS.md, skills (linking,
   never restating) and an optional closing `## Agents` heading. Rec: yes.
7. "Domain" names DDD's bounded context in the store (`glossary/<domain>.md`), since "context" is cxm's;
   Avoid: context, bounded context. Rec: yes.
8. Domains as proposed: `glossary/shared.md` and `glossary/<domain>.md` with `units:`, a unit in one domain,
   terms unique within a domain, avoided words scoped; fern (anfs-534os) dropped, superseded by this. Rec: yes.
9. The first domains: anfs's shared, fleets, bus, agents, docs; cnfs's shared plus each engine or gem with
   words of its own; rws's shared; the unit mapping proposed in child item 2. Rec: yes.
10. "Section" is a store's top-level part, and `dsm section` and `wsm section` (which print a space.yml block)
    become `dsm block` and `wsm block`, the glossary's word, so neither tool has two meanings. Rec: yes.
11. A release's notes beside its record (`releases/<release>-<version>.notes.md`), not in `reports/`; reports
    by entry, `reports/<entry>/<YYYY-MM-DDTHHMM>.md`. Rec: yes.
12. `.anfs/store.yml` by tool: dsm's keys under `dsm:`, a block per tool that has settings here, each checked
    by its package's `store.schema.yml`. Rec: yes.
13. "The agent names the type, dsm places it" as a rule, and the missing commands listed above built before
    the migration, so after it no agent writes a path. Rec: yes.
14. The dsm skill owns the store's design (a Layout section, `references/setup.md` for a new store with `dsm
    store init -i`); no new skill. Rec: yes.
15. Format 3 by one `dsm migrate --to 3` a store, no compatibility, run by you on anfs, cnfs and rws as the
    end-to-end test once child items 1-4 are merged. Rec: yes.
16. File the six child items in the order under Size, each `after` the one before, when these are answered. Rec: yes.

Asked:

31. Q1-16 retired: what survives is asked again in the sub-store round it belongs to (Q7-9's
    domains in the glossary round, Q11 in reports and releases, Q12 and Q15-16 in the store's own
    round), each dropped one a line why. Rec: yes.
32. Where a setting lives (the person's frame for Q23-26, 2026-12-27): **data** (what the documents
    are: kinds, states, transitions, tags, fields) is the sub-store's `store.yml`, true wherever the
    store is consumed; **tool settings** in three layers: the package's meta (`package.yml`, what the
    tool is: the document types it owns, its categories and standard set, its settings' schema,
    never edited), the person's (`~/.config/anfs/tools/<tool>`, preferences), and a space's or
    subspace's (its block in space.yml, how this space uses the tool, a subspace tightening what is
    above it). The test: true of the documents, the store; what the tool is, the package; how one
    person likes it, theirs; how one space uses it, the space. Replaces Q23-26. Rec: yes.

**Decided:** (the person, 2026-12-27) Q32 yes. And the word: a store is a **store**; it is a
substore only when spoken of relative to the store it is in, as a space is a space and a subspace
only relative to its parent. The glossary terms for Q28-32 to be defined (below).

Asked (the glossary for Q28-32; each term's audience in brackets, written once settled):

33. **store** [consumers']: documents kept in git and described by the `store.yml` at their root;
    a space's store holds a store for each type of document (items, units, decisions). "docs store"
    becomes its old name. Avoid: docs store, section. Rec: yes.
34. **substore** [consumers']: a store inside another store, said only relative to it. Spelled as
    subspace is (its Avoid: sub-space): substore, Avoid: sub-store; and sub-epic becomes **subepic**
    by the same rule (today's glossary, kernel 882e3c43, fixed). Rec: yes.
35. **document type** [consumers']: what a store's documents are, declared in its `store.yml`: their
    fields, the valid values (kinds, states, tags) and their workflow; Q32's "data". Avoid: schema
    (JSON Schema's word), data config. Rec: yes.
36. **workflow** [consumers']: a document type's states and the moves allowed between them, each
    state in one of its tool's categories. Settled with Q29 (and **category** with it). Rec: then.
37. **meta** [developers']: what a package's `package.yml` declares of its tool (the document types
    and kinds it keeps, its default document types, its settings' schemas), shipped and never
    edited by a person. Rec: yes.
38. The person's layer against **setting** (consumers': "a value a space inherits and may change
    freely"): a) a setting is a value stated at a level, the person's
    (`~/.config/anfs/tools/<tool>`, every space) or a space's block (it and below), the glossary's
    definition widened; b) a new word, **preference**, for the person's, "setting" a space's only.
    Rec: a: the tools already say settings and `config`, and the levels are the distinction.
39. Two collisions the document types expose: **kind** (consumers': a resource's folder, pcm's
    `containers/`) and **state** (developers': a machine's XDG working data) are also an item's
    `kind:` and `state:`. The glossary terms become **resource kind** and **machine state** (Old
    names: kind, state), freeing kind and state to be fields a document type defines. Rec: yes.

The person (2026-12-27): "substore" and "subepic" sound bogus, and perhaps "subspace" does too;
since "parent space" is already used, parent and child for every tree. Q34 is replaced by:

40. One pair of words for every tree (spaces, stores, epics): the thing is its noun alone (a space, a
    store, an epic); only for the relation it is the **parent** or the **child** (a child space, a
    child store, a child epic), and the top is the **root** (the root space, as today). "Below"
    and "above" for every level (a space inherits from the spaces above it; `--space` takes the
    spaces below). Renamed: subspace (Old names: subspace, sub-space; about 200 uses in code and
    docs, 123 in the store, dsm lint's vocabulary rule finding the rest), sub-epic (Q30's change
    reversed, kernel 882e3c43's glossary fixed), sub-store and substore never entering. Rec: yes.

**Decided:** (the person, 2026-12-27) Q40 yes: parent and child for every tree, root for the top,
above and below for any depth; subspace becomes child space and sub-epic child epic (old names);
Q34 replaced. The rename (the glossaries, wsm, the docs, the store) is one job after planet
(anfs-384f5) lands, which moves the same files.

**Decided:** (the person, 2026-12-27) Q31 yes: Q1-16 retired; what survives is asked again in the
store's round it belongs to, each dropped one a line why.

The person on Q33 (2026-12-27): never the naked "store": "<something> store" is common in anfs
(secret store, key-value store, iso store), so the term stays qualified, docs store or documents
store. Q33 replaced by: a) **docs store** kept (dsm's own name, 79 uses, nothing renamed); b)
**documents store**. Either way a docs store inside another is a child docs store (Q40), the file
stays `store.yml` and the commands `dsm store ...` (dsm's own namespace). Rec: a.

**Decided:** (the person, 2026-12-27) Q33: **document store**, by the common form "<singular
noun> store" (document store, key-value store, object store, secret store; anfs's own secret store,
key-value store and iso store alike), bitten now while it is early: docs store becomes its old
name (Avoid: docs store, documents store, the naked "store"), dsm the document store manager, a
store inside another a child document store; `store.yml`, `dsm store ...` and the `docs` repository
keep their names. The rename joins Q40's job.

**Decided:** (the person, 2026-12-27) Q35 yes: **document type**, what a document store's documents
are (fields, valid values, workflow), declared in its `store.yml`; Avoid: schema, data config.

**Decided:** (the person, 2026-12-27) Q37 yes: **meta** [developers'], the `meta:` part of a
package's manifest: what its tool is (kinds, block and its schema, RPC, ui, git records, layer,
document types and their defaults), never edited by a person; Avoid: metadata, manifest.

**Decided:** (the person, 2026-12-27) Q38 a: a **setting** is a value stated at a level, the
person's (`~/.config/anfs/tools/<tool>`, every space) or a space's block (it and the spaces below);
the glossary's definition widened, its page saying which wins (the order checked across the tools
first); policy stays the word for a value only tightened.

The person on Q39 (2026-12-27): kind and state are scoped as "document store" is, and the fields
stay naked as they are. Q39 replaced by: the glossaries hold only scoped terms: **resource kind**,
**state kind**, **record kind** (the kinds register's three classes; the register stays "the kinds
register"), **item kind** (plan, bug, idea, task); **workflow state** (a document's place in its
workflow, with Q36) and **XDG state** (a machine's working data; the developers' "state" its old
name); the front matter's `kind:` and `state:`, the register's `class:` values and the commands keep
their names. Rec: yes.

**Decided:** (the person, 2026-12-27) Q39 yes: resource kind, state kind, record kind, item kind,
workflow state and XDG state, scoped as document store is; the fields, `class:` values and commands
keep their names. The glossary of Q28-40 (Q33, Q35, Q37-40) is written in one job with Q40's
rename, after planet (anfs-384f5) lands; Q36 (workflow, category) waits on Q29.

## Validation and linting (the person's direction, 2026-12-27)

Every layer of Q32 is checked, and each store's round is done only when its checks are built and
tested:

- **A store's `store.yml`** against its tool's meta: the document type's shape, every state in one
  of the tool's categories (Q29), transitions naming real states, refs naming real stores
  (`dsm validate`, the store's own check).
- **Every document** against its store's document type: required fields, closed values (kinds,
  states, tags: a misspelt `fleet` caught), refs that resolve, and a state reached by an allowed
  move (the owning tool's `validate`, composed by `dsm validate`; on commit by the pre-commit hook).
- **A space's block** against its package's schema (wsm validate, as today), and **the person's
  settings** against the tool's settings schema (the tool's `config validate`).
- **The words:** `dsm lint`'s glossary and vocabulary rules over every store, an avoided word in
  open work reported (Q33-40's old names: `docs store`, `sub-store`, `subspace`, `sub-epic`, `section`).
- **The migration:** `dsm migrate` ends with validate and lint at zero fails, the end-to-end test.

## Log

### 2026-12-28

- superseded by pasture (anfs-s38n0), the person, 2026-12-28: dropped, needs unset; the map of each part to its place in pasture is the section Superseded by pasture (Q29 to Q7, Q36 to Q8, Q34 to Q9 to drop, Q19 and Q31's survivors and the items round to section 7, the decided rules, the checks and the glossary job's leftovers to section 6)
- state: draft → dropped (claude-code)
- Blocked by line (2026-12-28): river (anfs-wlhl8) dropped with the task backends; the items round now waits for pasture (anfs-s38n0, Quire and the layers) and optic (anfs-akuyt), held on Quire's item model.
- Name, corrected (the person, 2026-12-28): Quire (placeholder) is our native task backend, the equivalent of Backlog.md, Linear and Jira, not the document store as the earlier line had it; the document store keeps its own name. lamb's and cream's diagrams corrected.
- Name (the person, 2026-12-28): Quire is the placeholder brand name of our document store (the native backend in lamb, anfs-gbdqc's pluggable task backends), beside Backlog.md, Beads, Spec Kit, Linear. Unsettled: no trademark or package-name check yet; the final name goes through domain-modeling.
- Glossary of Q33, Q35, Q37-40 written (job venture-glossary; kernel f0176619 and e43152b6, extensions 3f13108, anfs/anfs 09dcb06, docs 7a7ead8 and 0dc1991). Consumers' (kernel docs/concepts/glossary.md): document store (Avoid: docs store, documents store, sub-store, substore, the bare store), document type (Avoid: schema, data config), resource kind (was kind), item kind, workflow state, child space (was subspace), child epic (was sub-epic: Q30's kernel 882e3c43 word fixed), setting widened to the person's level. Developers' (GLOSSARY.md): meta, record kind, state kind, XDG state (was state), dsm the document store manager; the consumers' old names in records/ux1njp9s30-old-names.md. Renamed in prose: kernel's docs, READMEs, FORMAT.md, AGENTS.md, skills and the tools' help and messages (dsm, wim, wsm, agm, cxm, rsm, vrm, anfs; schema titles; their tests), extensions' skills and READMEs, the space's AGENTS.md and space.yml comments, 63 open items, units and a standard; any-depth uses say the spaces below. dsm validate's vocabulary rows for the old words 277 to 46 (this record's own Q text 28, ix0ql's mentions 6, the units' lists from item titles 12), 0 fails. Left: the ui's strings (dsm and wim plugins, their tests) and the vendored SDK; the kind/state prose (too generic to lint); Q38's page saying which level wins (the order to be checked across the tools); Q36 waits on Q29. The venture-workflow spike's README fixed (agm sandbox show, the paths after planet, child document store) and its links, remotes and demo source moved to the new scratch path.

### 2026-12-27

- Q30 written (job venture-glossary, kernel 882e3c43): consumers' glossary unit a lasting part of the project, epic and sub-epic added (Avoid: milestone, initiative; child epic), the dsm guide alike; FORMAT.md 2.2 states the two axes, DELIVERABLE's milestones to fold into epics; wim and dsm READMEs. The developers' GLOSSARY.md names epic and sub-epic as consumers' words (a term lives in one glossary: dsm validate errors on both), the old name in records/ux1njp9s30-old-names.md. The epic's record, epic: on items, sub-epics, order, progress, commands, ui and the milestones' migration: plan [crag (anfs-e1zqi)](anfs-e1zqi-wim-epics-the-record-epic-on-items-sub.md), waiting on Q29 and the items round
- job workflow-spike renamed venture-workflow with agm job update (anfs-6koq4), item anfs-pfjaa recorded: ~/.local/share/anfs/jobs/venture-workflow/kernel (branch venture-workflow, 0e57b93e), scratch ~/.cache/anfs/jobs/venture-workflow/scratch (README.md and the demo's paths, links and clones' remotes changed to the new name)
- Q29 spike built: job workflow-spike, kernel 0e57b93e (branch, never merged); demo in ~/.cache/anfs/jobs/workflow-spike/scratch (README.md), tried by cd under dowel's sandbox. States by category, declared transitions and guards, hooks from installed packages' lib/wim.d; wim suite green, 6 new tests
- Q29: the person asked for a spike before deciding (2026-12-27): job workflow-spike, a branch never merged, wim with states by category, declared transitions and packaged hooks, tried by hand in a sandbox (two demo stores: marketing with 3 states, product with 5) that cannot reach the installed tools or the real HOME.
