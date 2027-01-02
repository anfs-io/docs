---
type: item
id: anfs-v19zc
title: "Chorus documents: one typed class beside work (ADRs, standards, reviews, research), a format 2.1"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-18T12:23:12+08:00"
closed_at: "2026-12-18T14:01:17+08:00"
generated: {by: claude-code, at: "2026-12-18T12:20:04+08:00"}
---

# Chorus documents: one typed class beside work (ADRs, standards, reviews, research), a format 2.1

Decided: the person accepted every recommendation below and answered Q1-Q6 as recommended
(2026-12-18, "Accepted" at the end).

## Spec

The person, 2026-12-18 (summarized): format 2 models work well. Units contain items, each with
front matter, an id, a log and attachments. But a source also collects documents that are not
work: evaluations, reviews, proposals, working notes, ADRs, and now standards and conventions
(the living rules builders follow, like [records/026wmf03oc-roda-apps.md](026wmf03oc-roda-apps.md)). Today they
sit in ad-hoc directories, and FORMAT.md §1 lists `notes/ adr/ reviews/ reports/` "as they are".
The person suspects one class, **documents**, typed by front matter and related to units and items
the way an item belongs to a unit. Then the ui could show "all reviews, when they happened, what
they concluded" and click through to what they are about. The design must be robust: cnfs uses
format 2, and RWS and others will, so consumers must be able to learn it. A second question: where
is the format documented today, and is that the right place for consumers?

Acceptance for this plan: a proposal the person can decide line by line. It must say which
document types exist, which attach to work and which stand alone, the front matter, the layout,
the lifecycle per type, what lint checks, what the ui shows, how consumers learn it, the version
and migration, and where every existing document goes. The survey and the inventory behind it are
the attachment [research](anfs-v19zc-chorus-documents-one-typed-class-beside.research.md).

## What was found (short)

- **Inventory** (research §2). anfs-dev holds 14 notes, 17 dev-speed files, 2 ADRs, 1 review, 5
  reports, 4 dev-process files, 7 loose root documents, and 44 item attachments: 20
  `.research.md`, 5 reviews, critiques and audits, 4 findings and inventories, 13 named logs. It
  also holds 111 item logs. cnfs holds 5 ADRs and 4 archived ones, 12 archived plans, **7 reviews
  as unit attachments** (`<unit>.review-<topic>-<date>.md`), 23 unit logs, progress files and
  patrols, and 1 note. LGAT (not chorus yet) is an Obsidian vault with directory = kind of truth,
  `status` = how settled, and a Bases view. Almost nothing outside units and items carries a
  `type`.
- **The practice has already split in two.** Since format 2, every evaluation or review in both
  projects is written **beside the work it serves**: as an item's attachment (anfs-dev, the
  project-eval skill) or a unit's (cnfs). It is a dated snapshot whose recommendations wait on the
  person in the item. What is still homeless is the **normative, living** kind (ADRs, standards,
  builders' guides) and the **legacy** snapshots from before format 2.
- **Practice** (research §3). Type is metadata (OKF, PEPs, Backstage, Dublin Core). Per-type
  directories survive for the normative kinds (ADRs everywhere). There are two lifecycles: decision
  records freeze, living documents deprecate. One side of a relation is written and the inverse is
  derived. Indexes come from a front matter scan and are never committed.
- **OKF** is Google's Open Knowledge Format, now independent at v0.3. Format 2 already borrows its
  `type`, `generated`, `verified`, `tags` and `status`. OKF requires only `type`, accepts unknown
  types, defers typed relations, and offers `description`, one sentence, which is exactly "what it
  concluded".

## Proposal: format 2.1, "documents"

### 1. The principle

Everything in a source is either **work** (a unit or an item: it has a state and progress) or a
**document** (it has a type and, where it matters, a status, a date and relations). The type is
always in the front matter, as OKF says, so one scan finds every document wherever it lives. The
directory is the type's **home**, enforced only for the types where a person browsing GitHub needs
one place: units, items, ADRs and standards. A snapshot lives **with what it is about**.

What is genuinely new is small: a closed list of document `type` values, three relation fields
(`items`, `decisions`, `supersedes`), `description` and `date` on documents, one new home
(`standards/`), `chorus.yml`'s `docs:` (a generalization of `adr:`), the lint rules below, `chorus
docs`, and the ui's Documents pages. Everything else is a format 2 mechanism reused: attachments,
`unit`, `tags`, `generated`/`verified`, OKF's `status`, `[lint: link]`, and the derived
reverse-relation pattern of `after`/`blocks`.

### 2. The types

| Class | `type` | What | Where | Attached or standalone |
|---|---|---|---|---|
| work | `unit`, `item` | as format 2 | `units/`, `items/` | |
| decision | `adr` | a decision that crosses units, layers or projects (MADR 4) | `adr/` (or chorus.yml's `docs.adr.dir`) | standalone; a unit's own decisions stay `### D<n>.` (§3 of FORMAT.md) |
| norm | `standard` | a living rule builders follow: a convention, a contract, a style | `standards/` | standalone, owned by a unit |
| norm | `guide` | a builders' explanation: how something works inside, how the project is developed, a concept | anywhere outside units/ and items/; `guides/` suggested | standalone |
| snapshot | `research` | an evaluation, survey, comparison or inventory: outside things, options | an item's attachment `<id>-<slug>.research.md`; a unit's `<unit>.research-<topic>.md` | **attached** (legacy ones stay standalone) |
| snapshot | `review` | an assessment of something of ours: a review, audit, critique, usability test | `<id>-<slug>.review.md`, `<unit>.review-<topic>-<date>.md` (cnfs's shape) | **attached** |
| snapshot | `findings` | what a piece of work turned up: residue, a bug hunt's results | `<id>-<slug>.findings.md` | attached |
| snapshot | `report` | `chorus report`'s output | `reports/` | standalone, generated |
| record | `log` | what happened, newest first (FORMAT.md 2.5) | `.log.md`, `-log.md` | attached; **no front matter** (OKF) |
| record | `transcript` | raw evidence (sessions, interviews) | an attachment directory | attached; untyped files inside |
| loose | `note` | a working note, a legacy proposal or plan, anything not yet one of the above | `notes/` | standalone |
| project | `roadmap`, `deliverable` | FORMAT.md 5 | root | |

**Proposals are not a type.** A proposal is a plan item with `needs: person`. Its long form is the
item's `.research.md`, and its decisions land in the item's log, then in a unit's `D<n>` or an ADR.
That is what this item is. The legacy standalone proposals become `type: note` with `tags:
[proposal]`.

**Evaluations are `research`.** "Evaluate X", "survey Y" and "compare Z" are all research about
things outside. A review is about our own thing. This is the line the existing files already draw
(20 `.research.md` against 5 reviews and audits).

A type not in the list is a warning, not an error (OKF says consumers accept unknown types). A
project adds its own in `chorus.yml` (`docs: {types: [canon]}`), so LGAT keeps its `canon`.

### 3. Front matter (documents)

| Field | On | Rule |
|---|---|---|
| `type` | every document | required; one of 2's (or the project's). The attachment's part name is the fallback when it has no front matter: `.research.md` → research, `.review.md`/`.critique.md`/`.audit-*.md` → review, `.findings.md`/`.inventory.md` → findings, `*log.md` → log |
| `title` | standalone | SHOULD; else the H1 (OKF: else the file name) |
| `description` | every typed document | SHOULD: one sentence. For research, a review or findings, **what it concluded**: the line the ui lists |
| `date` | adr, research, review, findings, report | required on these: when it was decided or written. A living document's "updated" is derived from git, never written |
| `status` | adr: MADR's `proposed\|accepted\|rejected\|deprecated\|superseded`; standard, guide, note: OKF's `draft\|stable\|deprecated` (absent = stable) | snapshots have none: the item's `state` is their lifecycle |
| `unit` | any | the unit it belongs to; for a standard, **its owner**. An attachment's unit is its item's or unit's (derived) |
| `items` | standalone | the items it concerns or came from (ids; an old name resolves) |
| `decisions` | standard (and guide) | what justifies it: ADR paths (`adr/anfs-001-...md`) and unit decisions (`records/mwuwe6que9-chorus.md#d20`) |
| `supersedes` | adr, standard | the documents it replaces (paths). `superseded_by` on the old one is **derived**, never required (an accepted ADR stays untouched), and kept when written (OKF, MADR) |
| `decision-makers` | adr | MADR's, actors |
| `generated`, `verified`, `tags` | any | format 2.1 as now; `chorus verify` takes a document path too |

Relations are **written on one side and derived on the other**, like `after` and `blocks`. A
document writes `unit`, `items`, `decisions` and `supersedes`. chorus derives for every unit and
item its **documents** (those naming it, its attachments, and its attached items' documents), for
an ADR or decision **the standards it justifies**, for a superseded document **its successor**, and
for any document **what links to it** (backlinks from `[lint: link]`'s own scan of relative links).
Items get no new field: an item that wants to point at a standard links it in prose, and the
backlink makes the relation visible both ways.

Documents get no random id. Their path is their identity (OKF). They are linked by path, and the
relations that must survive a rename point at work ids, which never change. Moving a document is
`git mv`, and lint finds every link it broke (Q2).

### 4. Layout

```
<source>/
  units/ items/          work, with attachments typed by part (2)
  adr/                   type: adr only        (docs.adr.dir; cnfs: adrs/)
  standards/             type: standard only   (docs.standard.dir)
  reports/               type: report, generated
  notes/                 loose documents: note, and legacy research and reviews
  guides/                type: guide (suggested, not enforced)
  anything else          the project's own; a .md with `type:` is a document wherever it is
```

**One `docs/` directory with `type:`, or a directory per type?** Both were weighed.

- **One directory** is what OKF and the survey's synthesis lean to, and it makes retyping free. But
  on GitHub it is a heap. The source already *is* the docs repo, so a `docs/` inside `docs/` is
  noise. Format 2 also already keys `unit` and `item` to their directories.
- **A directory per type** is what a person browsing GitHub, lint ("is every standard a standard?")
  and every ADR tool want. It costs a move when a document changes type.

The choice: **directories only for the types that are normative and looked up by kind** (adr,
standard: "what are the rules", "what was decided"). The other types live with their work or
wherever the project puts them, and the type in front matter is what the ui and lint read. This is
the LGAT and Backstage compromise: a closed kind with a home, open placement for the rest. A
snapshot that changes type almost never moves, because it is attached to an item that keeps its
id.

`chorus.yml` generalizes `adr:` into `docs:`, so a project keeps its published names and adds its
own types. `adr:` stays as its alias.

```yaml
docs:
  adr: {dir: adrs, pattern: "[0-9][0-9][0-9][0-9]-*.md"}   # cnfs
  standard: {dir: standards}
  types: [canon]                                          # a project's own types (LGAT)
  status: {canon: [ground-truth, decided, draft, proposed, superseded]}   # its own words, per type
```

### 5. Lifecycle per type

| Type | Lifecycle | Edits |
|---|---|---|
| adr | proposed → accepted or rejected; accepted → deprecated or superseded (a newer ADR's `supersedes`) | **body frozen once accepted**: a later commit that changes it below the front matter is a lint warning (from git, like `renamed`); only `status` may change. A correction is a new ADR |
| standard | draft → stable → deprecated (`supersedes` on its replacement) | **living**: edited in place, each change a commit with the trailer of the item that changed it, so `git log` is its history and the ui shows "changed by anfs-xxxx". Owned by its `unit`; a change of substance is a unit decision `D<n>` or an ADR, named in `decisions` |
| guide | draft → stable → deprecated | living, no ceremony |
| research, review, findings | none of their own: written once, dated, then **read-only**; the owning item's `state` and log carry what happened next | a correction is a log entry on the item, or a second dated review |
| report | generated, never edited | |
| log | append, newest first | |
| note | free | |

### 6. Standards and the decisions behind them

A standard says **what** to do; its `decisions` say **why**, pointing at ADRs or units' `D<n>`. A
decision says what it **conforms to** only by being named: the ui shows on an ADR "justifies:
records/026wmf03oc-roda-apps.md", derived. A standard SHOULD open with one line naming who it is for
("builders of anfs's web apps"). It is checked the same way as any document, and agents find
standards by `chorus docs --type standard`. The chorus brief can name the standards whose `unit`
is the session's (Q5).

### 7. What `chorus lint` checks (2.1)

New rules, all opt-in by declaring `chorus-format: 2.1` in the README. A 2.0 source lints exactly as
today.

- **[lint: doc-type]** a document's `type` is one of 2's or the project's (warning); `adr/` holds
  only `adr` and `standards/` only `standard` (error); an attachment's front matter type agrees
  with its part name when both are known (warning).
- **[lint: doc-required]** `date` on adr, research, review, findings and report; `title` or an H1
  on a standalone document (warnings).
- **[lint: enum]** `status` by type (2's table, or the project's `docs.status`).
- **[lint: ref]** `unit`, `items`, `decisions` and `supersedes` resolve (errors, like an item's).
- **[lint: frozen]** an accepted ADR's body changed in a later commit (warning).
- **[lint: superseded]** an ADR with `status: superseded` is named by some document's `supersedes`
  (warning); a superseded standard is `deprecated` (warning).
- **[lint: untyped]** a `.md` under `notes/`, `adr/`, `standards/`, `guides/` or `reports/` without
  front matter (warning). README, AGENTS, CLAUDE and root files are exempt.
- **[lint: field]** extends to documents: a key outside 3's table (and the project's `x-*` keys,
  OKF's extension prefix) is a warning.

### 8. The command line and the ui

- **`chorus docs [--type t] [--unit u] [--status s] [--tags ...]`**, a toolkit list: `PATH TYPE
  DATE STATUS UNIT TITLE`. `--json` adds `description`, `items`, `attached_to` (the item or unit
  id), `decisions`, `supersedes`, `superseded_by`, `justifies`, `linked_from`, `updated` (git),
  `generated`, `verified` and `tags`. It is added to the plugin's `meta.rpc` reads.
- **`chorus show <path>`** for a document: its fields and both directions of every relation.
  `chorus show <item|unit>` gains `documents`.
- **`chorus new doc --type adr|standard|guide|note "<title>"`** writes the front matter at the
  type's home. For an ADR it allocates the next `<prefix>-NNN` and sets `status: proposed`.
  `chorus new item --attach research|review <id>` writes a typed attachment of an item. This is how
  agents and consumers learn the format without reading it: the tool writes it right.
- **The ui** (the chorus plugin, beside Items):
  - **Documents**, `/docs`: one table of every document, with Type, Title, Date (else Updated),
    Status, Unit, About (the item or unit it is attached to, as a link) and the description as a
    second line. It reuses the Items filter bar (`filters.rb`): type, status, unit, tags and a date
    range, Group by type, the URL is the view. **"All reviews, when, what they concluded"** is
    `/docs?type=review&sort=date`. **"Decisions"**, `/docs/decisions`, is every ADR and every unit's
    `D<n>` as one log, newest first (lint already parses both).
  - **A document's page**: the body on the left, properties on the right, and **Relations**: about
    (items, unit), justified by, justifies, supersedes, superseded by, linked from, links to. An
    accepted ADR is marked frozen, a superseded one shows its successor first.
  - **An item's page**: its typed attachments listed with type, date and description (today
    `files` shows names only).
  - **A unit's page**: a Documents section (its standards, the ADRs and documents that name it, its
    and its items' research and reviews).

### 9. How consumers learn it

Format 2 is documented in four places, each for a different reader. That is right, but the
consumer's entry point says nothing about documents. The proposal:

- **FORMAT.md stays the one normative spec.** §1 and §2 gain documents (2.9 Documents), §3 points
  ADRs at it, §10 lists the rules, §11 notes 2.1. It is the reference for builders of tools and
  adapters, and for agents, through the skill.
- **core/docs/guides/chorus.md**, the consumer's guide, gains a short section, "What else goes in
  the source": the types table, the layout, `chorus new doc`, and the Documents page. It links
  FORMAT.md §2.9 and never restates its rules.
- **The package README** gets the commands and the `--json` keys (`chorus docs`, `new doc`), as
  today.
- **CONVERTING.md** gets "documents": a project's ADRs, notes and reviews, and `docs:` in
  chorus.yml (cnfs's `adrs/`, LGAT's directories and status words).
- **Not CHORUS.md.** anfs-wcj6's CHORUS.md is the chorus as a community of agents (voices,
  sections, the chorus id). The format does not belong there. The word "chorus" now names both, so
  the guide should say "chorus, the tool and format" once.
- **The skill** (`chorus`, and `project-eval`): "a review or an evaluation is an attachment of its
  item, `type: research|review`, with a `description` that is its conclusion".

### 10. Version and migration

**2.1, not 3.** It is additive: no file moves, no field changes meaning, and a 2.0 source lints as
before. A source opts in by writing `chorus-format: 2.1` in its README. **`chorus migrate --to 2.1
[-n] [--commit]`** writes front matter in place:

- `type` from the directory or the part name;
- `title` from the H1;
- `date` from a date in the H1 or first lines ("(2026-12-15)", "Written 2026-12-11", "**Date:**"),
  else the file's first commit;
- an ADR's `status`, `date` and `decision-makers` (Deciders) and `supersedes` from MADR or Nygard
  body bullets, left in the body too;
- legacy `status` values (`proposed`, `in progress`) mapped to `draft`;
- `description` left empty: an agent or the person writes it, and lint does not require it.

It moves nothing unless asked, and `--move` takes the types with a home there, rewriting links
(migrate's v1 code already rewrites links). The cost is one scripted commit per source plus
descriptions written over time. In anfs-dev that is about 40 standalone files and 30 attachments
that lack front matter (logs excepted); in cnfs, 9 ADRs and 7 reviews.

### 11. Where every existing document goes

anfs-dev (front matter added in place unless "move"):

| Document | type | Notes |
|---|---|---|
| records/kwby7lxkjb-cim-eval.md, herdr-eval.md, once-eval.md, orchestrators-eval.md, push-credentials.md | research | stay (11, 5, 0, 10 and 1 inbound links); once-eval and orchestrators-eval `status` dropped (snapshot); `items:` where an item took it up |
| records/irwp9fu1w4-cnfs-review.md, doc-structure-review.md | review | doc-structure-review is cited by FORMAT.md as the source of format 2 |
| records/eht6ns87ii-decision-dialogues.md, dev-debug.md, shell-sort.md | note, `tags: [proposal]` | shell-sort `status: deprecated`: adr/anfs-001 adopted its bands |
| records/2u8zc245ib-multi-machine.md, dev-speed.md, old-names.md | note | |
| records/roi3zadogj-dev-speed/ (17) | note (dev-speed.md's directory; the files inside untyped, as an attachment directory's) | pre-format-2 work never itemized; no conversion |
| **notes/roda-apps.md** | **standard**, move to records/026wmf03oc-roda-apps.md | `unit: ui` (or the unit that owns core/ui), `decisions:` the ones it cites; 3 inbound links rewritten |
| records/dxz8veoeds-anfs-001-shell-bands-and-events.md, records/fnes4st9ev-op-001-remote-credential-forwarding.md | adr, accepted | front matter from their `**Status:**` and `**Date:**` |
| records/lxl1qgjydf-claude-settings.md | review | stays (3 inbound), or moves to notes/ |
| reports/*.md (5) | report | the generator writes front matter from now on |
| records/faf5g68iqu-readme.md | guide | |
| records/g6mundki3q-implode-eval.md, tool-dev-efficiency.md | research | |
| records/hrm27yxj8v-tool-compliance-review.md | note, `tags: [proposal]` | a project brief: an item if it is ever taken up |
| AGENT-NATIVE.md | note, `tags: [proposal]` | 19 inbound; stays |
| AGENT-NATIVE-REVIEW.md | review | |
| AGENT-NATIVE-OVERVIEW.md, CHORUS.md, COMMANDS.md | guide | |
| ROADMAP.md, ROADMAP-apps.md / DELIVERABLE.md | roadmap / deliverable | |
| BACKLOG.md, MIGRATION.md, README.md | exempt (MIGRATION keeps `type: note`) | |
| items: 20 `.research.md`, 2 `.inventory.md`, `.flows.md` | research | the part name types them; front matter (date, description) added by migrate where missing |
| items: 2 `.review.md`, `.critique.md`, 2 `.audit-*.md` | review | |
| items: 2 `.findings.md`, `.residue.md` | findings | `.residue-remove.sh` stays untyped |
| items: 111 `.log.md` + 13 named logs; units' 2 `-log.md` | log | unchanged |
| items: `.ux-review.transcripts/` | transcript | |
| units: machine-images.readme.md | guide | |

cnfs (read only here; its own conversion is its own item):

| Document | type |
|---|---|
| adrs/0002-0008 (5) | adr, accepted; `docs.adr` already set; 0008's "Supersedes" → `supersedes` |
| archive/adrs (4) | adr, superseded or deprecated; `docs.adr` could also take `archive/adrs` |
| archive/plans (12) | note, `tags: [archived-plan]`, or left untyped (archive) |
| units/*.review-*-date.md (7) | review (support.review-model-extension and support.review-skills are evaluations: research) |
| units/*.progress.md, .patrol.md, .log.md, .orig-progress.md | log |
| units/chatter.plan-vanilla-chat.md | note (or an item) |
| units/*.features.md | as now (`type: note`, 2.7) |
| notes/2026-10-24-decision-dialogues-feedback.md | review |

lgat (when it adopts chorus): decisions/ → adr (`docs.adr: {dir: decisions, pattern:
"[0-9][0-9][0-9][0-9]_*.md"}`); canon/ → its own type `canon`, or standard; reference/ → guide;
origin/ → note; `_gtd/` stays untyped (its inbox); its status words declared in `docs.status`.

## Recommendations

1. **One class, documents, typed by `type:` in front matter** (OKF), beside work. Use 2's closed
   list: adr, standard, guide, research, review, findings, report, log, transcript, note, roadmap
   and deliverable, plus a project's own in `docs.types`. Unknown types warn.
2. **Snapshots attach to their work.** Research (evaluations, surveys), reviews and findings are
   attachments of the item (or unit) they serve, typed by part name or front matter. A proposal is
   a plan item with `needs: person`, not a document type.
3. **Normative documents get a home that lint enforces**: `adr/` (as now) and a new `standards/`.
   Guides and notes are typed but placed freely. No single `docs/` directory.
4. **Front matter for documents**: `type`, `title`, `description` (the conclusion, the ui's line),
   `date` on decisions and snapshots, `status` by type (MADR's for ADRs, OKF's for living
   documents, none for snapshots), and relations `unit`, `items`, `decisions` and `supersedes`. The
   inverses are derived (documents of a unit or item, justifies, superseded by, linked from). Items
   get no new field.
5. **Lifecycles**: an ADR's body frozen once accepted (`[lint: frozen]`); a standard living, owned
   by its `unit`, changed by trailered commits, its `decisions` the why; snapshots dated and
   read-only, their item carrying what happened next.
6. **`chorus.yml`'s `adr:` becomes `docs:`** (per-type `dir`, `pattern`, `types`, `status`), with
   `adr:` kept as its alias, so cnfs keeps `adrs/` and LGAT its directories and words.
7. **Lint 2.1**: `doc-type`, `doc-required`, `frozen`, `superseded` and `untyped`, plus `enum`,
   `ref` and `field` extended to documents, all opt-in by `chorus-format: 2.1`.
8. **Commands**: `chorus docs` (a toolkit list, `--json`, an rpc read), `chorus show <path>` with
   both directions of every relation, `chorus new doc --type ...` (ADR numbering included), and
   typed attachments from `chorus new item --attach`.
9. **ui**: a Documents page (filters type, status, unit, tags and date; group by type; the
   description as the second line), a Decisions log (ADRs and units' `D<n>`), a document page with
   its relations both ways, typed attachments on an item's page, and a Documents section on a
   unit's.
10. **Learning it**: FORMAT.md §2.9 is the rules; core/docs/guides/chorus.md gets "What else goes
    in the source"; README gets the commands; CONVERTING.md gets documents; the chorus and
    project-eval skills write typed attachments. Format documentation does not go in CHORUS.md.
11. **Format 2.1, additive**, with `chorus migrate --to 2.1` writing front matter in place (moves
    only with `--move`). anfs-dev first, roda-apps.md moved to standards/; cnfs and LGAT by their
    own items.

## Open questions

- **Q1. Standards: their own directory, or `type: standard` anywhere?** Rec: `standards/`. Builders
  look them up by kind on GitHub, and lint can then say "every rule is here". The cost is moving
  roda-apps.md.
- **Q2. Ids for documents?** Rec: no. The path is the id (OKF). The relations that must survive
  point at work ids, and lint catches broken links. The alternative is random ids for standalone
  documents (Zettelkasten, Backlog.md's `doc-N`), so a note can become a standard without breaking
  `decisions:` references.
- **Q3. Is "guide" chorus's business at all?** anfs-6uzof put consumers' guides in core/docs
  (outside any source) and builders' internals and conventions in anfs-dev/docs. Rec: yes, as a
  type for builders' explanations in a source (CHORUS.md, COMMANDS.md, dev-process/README). The
  ui lists them, but no rules beyond the type.
- **Q4. `proposal` as a type?** Rec: no; an open proposal is an item, and old ones are notes tagged
  `proposal`. Say yes if you want "all proposals" to include the five legacy ones as first-class
  documents.
- **Q5. Should the brief name the standards that apply?** For example: "standards for this unit:
  records/026wmf03oc-roda-apps.md". Rec: yes, later, once standards carry `unit`. It is the step that makes
  agents follow them without being told.
- **Q6. Migrate anfs-dev's root documents** (AGENT-NATIVE*, COMMANDS, CHORUS) into notes/ and
  guides/? Rec: no; type them in place. They have 19, 7 and more inbound links, and the type, not
  the place, is what the ui reads.

## Plan

If decided: FORMAT.md 2.9 and §1, §3, §10, §11; then lint's rules (`format/lint`), then `chorus
docs` and `show <path>`, `new doc`, `migrate --to 2.1`; then the ui's Documents pages (after
anfs-n5llj's routes); then guides/chorus.md, README and CONVERTING.md; then anfs-dev's migration.
Each is an item under unit chorus, made when this is decided.

## Log

### 2026-12-18

- (claude-code) Read FORMAT.md, README, CONVERTING, the ui plugin, anfs-wcj6, anfs-6uzof,
  anfs-krnm and records/2wtwf4lucb-doc-structure-review.md. Inventoried anfs-dev/docs, cnfs-io/docs (a shallow
  read-only clone; the space's clone is not installed here) and lgat/next/docs. Surveyed OKF,
  Diátaxis, ADRs (Nygard, MADR 4, adr-tools, Log4brains), PEPs, Rust RFCs, KEPs, Backstage, arc42,
  Obsidian, Dublin Core, schema.org and Backlog.md. Wrote this proposal and its research
  attachment. Nothing in chorus changed.
- (claude-code) Built, as accepted. stack 53dc234 (chorus 0.19.0: FORMAT.md 2.9, docs.sh, `chorus
  docs`, `decisions`, `show <path>`, `new doc`, `new item --attach`, `migrate --to 2.1 [--move]`,
  the 2.1 lint rules, chorus.yml `docs:`, README, CONVERTING; tests/docs.bats), d133b4b (the ui:
  /docs, /docs/decisions, /docs/<path>, an item's documents, /units/<unit>), 8f9d709 (the chorus
  and project-eval skills); core b14ea86 (ui 0.15: `Anfs::Plugin#branch`, a plugin's other
  top-level resources), 499ba82 (docs/guides/chorus.md §7, "What else goes in the source"); this
  repo f254c6d (the migration: 55 documents given front matter in place, the rest typed by hand per
  §11, roda-apps.md moved to standards/ with its links). `chorus lint` clean at 2.1 (68 documents);
  the pages answer 200 at 127.0.0.1:9292 after `ppm upgrade stack/chorus` and `pcm up ui`.

## Accepted (the person, 2026-12-18)

Adopted in full, all eleven recommendations, and every open question (Q1-Q6) answered as the item
recommends. Build it in anfs first (chorus, its ui plugin, anfs-dev's migration); the person reviews
through the anfs ui; cnfs aligns after, by its own item.
