---
type: document
kind: research
title: "The document families: an inventory, their conventions, the test, the platform"
description: "Decisions and terminology earn tools of their own beside wim, rsm, vrm and cxm, the register at its next change; every other family stays a plain document type under dsm; states alone are a document type's data"
created_at: "2026-12-28T11:34:41+08:00"
generated: {by: claude-code, at: "2026-12-28T11:33:02+08:00"}
---

# The document families: an inventory, their conventions, the test, the platform

The research behind cream (anfs-d9ylx), the person's question of 2026-12-28 in lamb's log: which families of
documents earn a tool of their own, as items have wim and reports have rsm, and which stay plain
document types under dsm. Read only; nothing changed in code. Counted 2026-12-28 with `dsm doc list
--all --json`, `wim list --json`, `wim unit list --json`, `wim decision list --json` and `find`.

**Baseline**: chorus documents (anfs-v19zc, format 2.1: one typed class of documents beside the
work, the types, their lifecycles); venture (anfs-pfjaa: a part of the store per kind of document,
each written by one tool; Q27's wim extraction; Q28-40, document type, child store); concert
(anfs-860hm: one tool keeps each kind, Q9's package.yml declares a type and store.yml holds its
values); silver (anfs-t11yo, kernel `docs/architecture/own-wrap-plug.md`: own, wrap, plug, the
five tests, Q15's "the documents' format is never plugged"); lamb (anfs-gbdqc: wim's contract,
task backends); magic (anfs-xhvlj: changelog and release-notes practice). The changelog.md eval is
anfs-h88yz (another agent's): changelogs are placed here, their tool is its question.

## 1. The inventory

### 1.1 anfs's document store (anfs/technical's; the only store in its tree)

Nothing above it has a store: `dsm store show --space anfs` and `--space anfs/marketing` find
none, so the tree has no register (`dsm notice list`: "its tree's top has no document store").

| Family | Document type (FORMAT 2.9) | Count | Kept by | Lifecycle today |
|---|---|---|---|---|
| work | item (plan 406, bug 176, idea 184, task 211) | 977 | wim | draft, ready, done, dropped; progress from git; Q29's categories proposed |
| work | unit | 47 | wim | idea, active, done (derived) |
| work | unit decision (`### D<n>.` in a unit) | 94 | wim (`wim decision list`) | none: written once, superseded by a later `D<n>` |
| work | log (`.log.md`, `## Log`) | 124 | wim (`wim log create`) | appended, newest first |
| work | roadmap, deliverable | 2, 1 | by hand (FORMAT 5) | living; the deliverable folds into epics (crag, anfs-e1zqi) |
| decisions | adr (`adr/`) | 2 | dsm (`dsm doc create --type adr`, `dsm decision list`) | proposed, accepted, rejected, deprecated, superseded; body frozen once accepted |
| terminology | glossary (`GLOSSARY.md`, developers') | 1 (50 terms) | dsm's lint; domain-modeling by hand | living, a term a commit |
| terminology | old names (`records/ux1njp9s30-old-names.md`, a note) | 1 | by hand | living |
| norms | standard (`standards/`) | 2 | dsm | draft, stable, deprecated |
| guides | guide | 4 | dsm | draft, stable, deprecated |
| snapshots | research (65 attached, the rest `notes/*-eval.md` and others) | 74 | dsm `--attach` | none: its item's state |
| snapshots | review | 12 | dsm `--attach` | none |
| snapshots | findings | 7 | dsm `--attach` | none |
| reports | report (`reports/`) | 7 | rsm (written through `dsm doc create --from`) | generated, never edited |
| releases | release (`releases/`) | 1 | vrm (the same) | generated, never edited |
| context | context (`context/`) | 0 | cxm (the same) | generated; none written in this store |
| questions | `.qa.yml` beside a record | 9 | dsm (`dsm ask`, `answer`, `wait`) | asked, answered, discuss |
| notes | note | 11 | dsm | free |
| evidence | transcript, attachment directories | a few | dsm | none |

The root still holds 11 files (two roadmaps, the deliverable, the glossary, guides and notes,
`BACKLOG.md`, `MIGRATION.md`): venture's kitchen sink, unchanged.

### 1.2 The other stores, for comparison

| Store | Records | Documents |
|---|---|---|
| cnfs | 167 items, 21 units | 5 ADRs (`adrs/`, `docs.adr`), 10 reviews (unit attachments), 11 notes, 24 logs, a roadmap; `glossaries/partitia.md` typed `note`; `experts/` 18 untyped files (a marketing expert's brief, templates) |
| rws | 14 items, 6 units | 3 ADRs, made with dsm's skeleton (MADR 4's headings) |

### 1.3 Outside every store

| Family | Where | Count | Kept by |
|---|---|---|---|
| consumers' docs | kernel `docs/`: architecture 5, concepts 8, guides 15, reference 1, releases 2 | 31 | by hand, in the product's repo (venture Q5's intent) |
| terminology | kernel `docs/concepts/glossary.md` (consumers') | 1 (80 terms) | domain-modeling by hand, on a job's branch |
| reference | packages' READMEs (kernel, extensions) | 64 | by hand |
| changelogs | runtime and events `CHANGELOG.md`; kernel `docs/releases/0-5x.md` ("What's new", vrm's `notes.publish`); rsm's release notes report | 2 + 2 + 1 | by hand; vrm; rsm |
| marketing | anfs/marketing: `ans` (12 Markdown files: architecture, implementation), `website` (Astro, 6 pages); cnfs's `experts/` | 18 + 18 | by hand; no store, no type |
| agents' own | AGENTS.md files, 21 skills | | wsm, psm |

## 2. What each family does today: the behaviour the test asks about

| Family | Its actions (beyond the standard methods) | What it derives across documents | Its own rules |
|---|---|---|---|
| work (wim) | promote, verify, log create, graph show, next, count; feature, decision | progress from trailers, blocked, the ready queue, depth, unblocks, aliases | kinds, states, `after:`, markers, needs |
| reports (rsm) | run, fact, activity, entry; reconcile, narrative, checks | facts of a window, scores, findings | generated, never edited |
| releases (vrm) | cut, gate, freeze, record, perf, part | the gate's results, perf history | generated, never edited |
| context (cxm) | gather, render, summary | the digest, CONTEXT.md | generated |
| decisions (in dsm) | numbering (`<prefix>-NNN`, `docs.adr.pattern`), the decision list | `superseded_by`, the standards each justifies (`justifies`) | frozen body once accepted (`[lint: frozen]`), `[lint: superseded]` |
| terminology (in dsm, and by hand) | none yet: venture listed `dsm glossary create`, `dsm glossary term add|set`, which the person refused in dsm (2026-12-26: "too much knowledge of content") | `[lint: vocabulary]`: every avoided word in every open item, unit, standard, guide and consumers' page | `[lint: glossary]`: a term once, in one glossary, two sentences, Decided and See resolve |
| register (in dsm) | post, respond, in force | in force, responses by space (RACI's Consulted, Responsible) | a notice outranks what is older below it |
| questions (dsm) | ask, answer, wait | what waits on the person (`dsm count`) | typed: bool, select, multi, text |
| guides, standards, notes | none | relations only (`unit`, `items`, `decisions`, `supersedes`: dsm's generic refs and backlinks) | status by type |
| research, review, findings | `--attach` (placement) | none | written once, dated |
| marketing | none | none | none |

dsm's code carries two families' content today: `format/docs.sh` (1,161 lines) numbers ADRs, lists
them, derives supersession and holds the frozen check; `format/glossary.sh` (283 lines) is the
glossary's shape and the vocabulary check; `format/notice.sh` (745 lines) is the register. These
are what venture's 2026-12-26 discussion called dsm knowing content.

## 3. The conventions, family by family

Read 2026-12-28 from the primary pages where they are open (the links in 8); *unsure* marks what
rests on a search result or memory.

### Work: Backlog.md, Linear, Jira

- **Backlog.md** (lamb's research, clone 4c98c50): a task a Markdown file `<id> - <Title>.md`,
  counter ids `<prefix>-<n>`, folders `tasks/`, `drafts/`, `completed/`, `archive/`, `docs/`,
  `decisions/`, `milestones/`; status by its configured list; `dependencies`, `labels`,
  `milestone`. It keeps docs and decisions too, as plain folders with no lifecycle of their own.
- **Linear**: every status has a type, a fixed set (triage, backlog, unstarted, started,
  completed, canceled; duplicate in the API) under which a team adds its own statuses (*unsure*:
  its docs page moved; read from search results of its docs and API reference).
- **Jira**: three fixed status categories (To Do, In Progress, Done), custom statuses each mapped
  to one; Atlassian refuses more categories because epics' and versions' progress is built on them.
- **Ours**: closest to Linear and Jira in the model that matters: venture Q29's categories (open,
  active, done, dropped) are their status types, and the store names its own states under them.
  Ours alone: progress from git, `needs: person`, typed questions, aliases, units beside epics.

### Decisions: MADR, Nygard

- **MADR 4.0.0** (2024-09-17): the title, Context and Problem Statement, Considered Options and
  Decision Outcome; optional Decision Drivers, Consequences, Confirmation, Pros and Cons of the
  Options, More Information; optional front matter `status`, `date`, `decision-makers`,
  `consulted`, `informed`; statuses given as an open example list (proposed, rejected, accepted,
  deprecated, superseded by ...); default directory `docs/decisions`; no lifecycle rules.
- **Nygard** (2011): Title, Context, Decision ("We will ..."), Status, Consequences; numbered
  sequentially, never reused; a reversed decision is kept and marked superseded.
- **Ours**: the front matter is MADR's (`status`, `date`, `decision-makers`); dsm's skeleton writes
  MADR 4's required headings and Consequences; rws's three follow it. anfs's two and cnfs's five
  are Nygard's body (Context, Decision, Consequences, a Status line in the text) under MADR's front
  matter. Ours is stricter than both: the body is frozen once accepted, a correction a new ADR.
  The units' `### D<n>.` are a decision log of our own (one line of who and when, then the
  decision), nearer Nygard's brevity than MADR's options.
- **Outside systems**: Confluence's Decisions blueprint (page properties, an index page as the
  decision log); log4brains (Apache-2.0, MADR by default) reads ADR Markdown and publishes a site:
  a reader of the open format, needing no adapter.

### Documentation: Diátaxis

- **Diátaxis** (Daniele Procida): four kinds by two axes (action or cognition, acquiring or
  applying skill): tutorials, how-to guides, reference, explanation; no layout or lifecycle
  prescribed. Used by Canonical and several hundred projects.
- **Ours**: kernel's consumers' docs fit it without saying so: `concepts/` and `architecture/` are
  explanation, `guides/` how-to, `reference/` plus the READMEs reference; tutorials are the missing
  kind (the `tutorial` unit's "one story, in chapters" is one). The store's `guide` type ("how
  something works inside, how the project is developed") is explanation and how-to in one.
- **Outside systems**: Confluence's page status (Rough draft, In progress, Ready for review, and
  Verified, up to five a space); Notion's verified pages (an owner, verified until a date or
  indefinitely, owners reminded when it lapses). Our `status` (draft, stable, deprecated, OKF's)
  and `verified:` field are the same ideas without the expiry.

### Terminology: ISO 704, SKOS, TBX

- **ISO 704:2022** (fourth edition): the principles and methods of terminology work: the links
  between objects, concepts, definitions and designations, how terms are formed and definitions
  written (the text is paywalled: its scope read from ISO's page through search, *unsure* beyond it).
- **SKOS** (W3C Recommendation, 2009-08-18): a concept with one `prefLabel` per language,
  `altLabel`, `hiddenLabel`; notes `definition`, `scopeNote`, `historyNote`, `changeNote`;
  `broader`, `narrower`, `related`; concept schemes and collections.
- **TBX** (ISO 30042:2019): the exchange format for terminology, in XML, with dialects.
- **Ours** maps onto SKOS nearly whole: a term's heading is its `prefLabel` (one word per concept
  is SKOS's one preferred label); `Avoid` is ISO's deprecated term (a `hiddenLabel` for search);
  `Old names` a `historyNote`; `Decided` a `changeNote` with its source; `See` a `seeAlso`; a
  glossary's `##` groups are collections, a glossary (or venture's domains) a concept scheme. We
  lack `broader` and `narrower` and other languages. DDD's ubiquitous language and bounded
  context (Evans) are the convention our two glossaries and venture's domains come from.

### Research: IMRaD, and a radar

- **IMRaD**: Introduction, Methods, Results, Discussion; from the empirical sciences, general in
  journals from the 1970s (*unsure*: secondary sources).
- **Ours** (project-eval): Spec, the verdict first, a table, ideas to lift, risks, numbered
  recommendations, sources. Its parts are IMRaD's (Spec is the Introduction, Sources the Methods,
  the table the Results, the verdict and recommendations the Discussion) in decision order: the
  verdict first, because the person decides from it. Our verdicts (adopt, integrate, lift, watch,
  ignore) are a cousin of Thoughtworks' Technology Radar rings (adopt, trial, assess, hold).
  Reviews and findings follow no outside convention.

### Reports, releases, changelogs

- **Keep a Changelog 1.1.0**: `CHANGELOG.md`, newest first, an `Unreleased` part, six change
  types (Added, Changed, Deprecated, Removed, Fixed, Security), ISO 8601 dates, linkable
  versions, `[YANKED]`.
- **Conventional Commits 1.0.0**: `<type>[(scope)][!]: <description>`, `feat` and `fix` required
  types, footers in git's trailer form, `BREAKING CHANGE`; mapped onto SemVer.
- **Ours**: runtime's and events' changelogs keep Unreleased and newest first, versions without
  dates and without the six types, each line naming its item. Commit subjects are `<scope>:
  <what>` without types; our footers are trailers in the same form (`Dsm-Item:`); versions are
  lockstep (anfs-lje1i), not derived from commit types. magic (anfs-xhvlj) weighed these and
  kept the claim, evidence and reconcile spine. Their tool: anfs-h88yz.
- **Reports**: no outside convention found for a status report; rsm's own.

### Marketing, notes

None that is a convention in this item's sense: editorial workflows (idea, draft, review,
scheduled, published) are each team's (*unsure*: not surveyed). Notes are free by definition.

## 4. The test, tested

**The coordinator's test**: a family earns its own tool when it has states or a lifecycle, verbs
beyond create and edit, or its own derived data.

**Where it fails**:

1. **States alone over-select.** Guides and standards have a lifecycle (draft, stable,
   deprecated), so by the test each would earn a tool, for a status field and no behaviour. And
   since venture Q29 and Q32, a workflow is data: a document type's states and moves are declared
   in its `store.yml` and checked by dsm (venture's validation, 2026-12-27). A lifecycle is
   therefore not a reason for code of its own.
2. **Generic relations are not derived data of a family.** Standards derive `justified by`, every
   document `linked from`: dsm's refs and backlinks do that for every type.
3. **A service every family uses passes the test and is still the platform.** Questions have
   actions (ask, answer, wait) and derived data (what waits), but they hang off any record; so do
   refs, attachments and search. A domain tool for them would be called by every other.
4. **An outside system forces a tool.** Under silver's rule 5 a plug needs one tool fronting its
   contract; a family with a real second implementation earns a tool for that alone (items, for
   Backlog.md and Linear).

**The test, adjusted**: a family earns a tool of its own when it has behaviour a document type
cannot declare: (a) actions of its own, beyond the standard methods and its workflow's moves, or
rules over its own content beyond its fields; (b) data it derives across documents; or (c) a real
outside system to front. Workflow states and fields alone are a document type's, checked by dsm;
a service every family uses is the platform's.

| Family | (a) actions, rules | (b) derived | (c) outside system | Result |
|---|---|---|---|---|
| work | yes | yes | yes (Backlog.md, Linear; Jira, Asana) | wim, plugging task backends |
| reports | yes | yes | no | rsm, own |
| releases | yes | yes | no (the forge's releases are silo's) | vrm, own |
| context | yes | yes | no | cxm, own |
| decisions | yes (number, accept, supersede, frozen) | yes (supersession, justifies, the log) | not yet (Confluence's blueprint) | a tool, own |
| terminology | yes (term add, rename with its old name, the shape) | yes (vocabulary over every document) | no (SKOS, TBX are protocols) | a tool, own |
| register | yes (post, respond) | yes (in force) | no | a tool, at its next change |
| questions | yes | yes | no | the platform (every record's) |
| guides, standards, notes | no | no (generic refs) | Confluence, Notion as publish targets | types under dsm |
| research, review, findings | no | no | no | types under dsm |
| marketing | no (today) | no | none real | types, when in a store |
| roadmap, deliverable | | | | wim's epics (FORMAT 5) |
| changelogs | | | changelog.md | anfs-h88yz |

**Why not decisions and terminology as one tool** (venture's 2026-12-26 diagram drew "glossary,
decisions (domain-modeling)" as one): both are what the person settled, and domain-modeling
writes both; but their records, conventions and rules share nothing (an ADR is frozen, a glossary
is living; numbering against uniqueness; MADR against SKOS), and a term's `Decided` points at a
decision, which is a reference between tools, not one tool's insides. Two tools, small.

**The units' decisions**: 94 of them inside wim's units against 2 ADRs. Moving them out would
split the unit record wim keeps; listing them through wim's contract gives the one decision log
without it.

**The register**: venture Q27 kept notices in dsm "for now" during wim's extraction. It passes
the test; nothing in the tree uses it today (no register), so the move costs nothing now and is
done when the register is next changed, as silver's rule 9 does a seam at the next touch.

## 5. Outside systems, under silver's rule

- **Rule 2**: plug only when a second implementation is real (a project, an organisation, a
  partner or a stated strategy) and differs in code.
- **Q15, answered yes**: never plugged on purpose, "the documents' format (Quire's documents stay
  git and Markdown, lamb plugs items only)". Making Confluence or Notion an adapter for any
  family reverses it.

| Family | Candidates | Real today? | Relation |
|---|---|---|---|
| work | Quire native, Backlog.md, Linear, Jira, Asana | yes: the stated strategy (lamb; moon, anfs-1edxb) | plug: task backends |
| decisions | Confluence's Decisions, Notion databases | no organisation has asked | own; MADR Markdown is the open format (log4brains reads it as it is) |
| terminology | Confluence and Notion glossary pages, TBX tools | no | own; export SKOS or TBX by protocol when asked |
| guides, docs | Confluence, Notion, GitBook, a docs site | adoption is the person's aim, no organisation named | a bridge: publish out, import once in; never an adapter (Q15) |
| reports, releases, context | none | no | own |
| marketing | a headless CMS, social channels | no | none until marketing enters a store |

The bridge is silver's own word: where something outside runs its own copy of what anfs has, anfs
keeps its own and a bridge package carries across. Confluence for documents is that shape: an
organisation keeps Confluence, anfs publishes its documents there and reads none back as truth.

## 6. dsm's remit, restated as the platform

What every family shares, and what dsm keeps when the families' content leaves it:

1. **Layout and placement**: the store's parts and their names, the agent naming a type and dsm
   placing it (venture's rule); the front doors.
2. **The tree of stores**: parent and child stores, reading up, references `{store, id}` across them.
3. **Document types**: declared in each tool's meta (concert Q9), their values and workflows in a
   store's `store.yml` (venture Q32), validated generically: fields, closed values, moves allowed.
4. **Ids, aliases' placement, attachments, git** (a commit per write, trailers, history).
5. **The index and search** across every family, fed by each owner (items through wim's contract,
   lamb).
6. **References and backlinks**, both directions, for every type.
7. **Typed questions** beside any record.
8. **Validate and lint**: the store's own rules and the generic type checks, composing each
   owner's validate; migrate.
9. **The one interface**: `dsm show`, `list`, `search`, `ask`, `validate` over any record, for
   agents and the ui, handing a family's own actions to its tool.
10. **The plain types' owner**: guides, standards, research, reviews, findings, notes, transcripts.

Not dsm's: any family's content rules (ADRs' numbering and freezing, the glossary's shape and
vocabulary, notices), which go to their tools.

## 7. "convention" as a term

The person (2026-12-28): "are there standards around these things, the way there are standards
around tickets, epics, and so forth? Conventions, let's say, rather than maybe standards, and we
should probably also define that term ... This is not a W3C or an RFC."

Three things this item had to tell apart: a rule of a formal standards body (ISO 704, SKOS, ISO
30042); a published practice followed widely without one (MADR, Nygard's ADRs, Diátaxis, Keep a
Changelog, Conventional Commits, IMRaD, Backlog.md's layout); and our own (FORMAT.md, the
project-eval shape). The collisions: the developers' glossary's **standard** is "a living rule
developers follow, in `standards/`" (FORMAT 2.9.1: "a convention, a contract, a style"), which by
these words is ours alone; venture's principle "convention, not configuration" uses the word for a
default by agreement; and **domain**, which venture Q7 proposed for DDD's bounded context, would
meet this item's working word "domain tool". Put as a domain-modeling question on the item; nothing
settled here.

## 8. Sources (read 2026-12-28)

- MADR: https://adr.github.io/madr/
- Nygard, "Documenting Architecture Decisions" (2011): https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions
- Diátaxis: https://diataxis.fr/ ; Canonical's adoption: https://canonical.com/blog/diataxis-a-new-foundation-for-canonical-documentation
- Keep a Changelog 1.1.0: https://keepachangelog.com/en/1.1.0/
- Conventional Commits 1.0.0: https://www.conventionalcommits.org/en/v1.0.0/
- SKOS Reference (W3C Recommendation): https://www.w3.org/TR/skos-reference/
- ISO 704:2022: https://www.iso.org/standard/79077.html (scope through search; the page refused a fetch)
- TBX, ISO 30042:2019: https://www.iso.org/standard/62510.html (through search)
- IMRaD: https://en.wikipedia.org/wiki/IMRAD (through search, secondary)
- Linear's statuses: https://linear.app/docs/configuring-workflows (through search; the page did not fetch)
- Jira's status categories: https://confluence.atlassian.com/display/ADMINJIRASERVER/Defining+status+field+values (through search)
- Confluence page status: https://support.atlassian.com/confluence-cloud/docs/add-a-status-to-your-page-or-blog/ ; Decisions blueprint: https://confluence.atlassian.com/display/DOC/Decisions+Blueprint (through search)
- Notion verified pages: https://www.notion.com/help/wikis-and-verified-pages (through search)
- log4brains: https://github.com/thomvaill/log4brains (through search)
- Thoughtworks Radar FAQ: https://www.thoughtworks.com/radar/faq (through search)
- Backlog.md 2.1: lamb's research (anfs-gbdqc), its clone and the GitHub API, 2026-12-28
- Ours: FORMAT.md (2.9, 2.13, 3, 5), `dsm help documents`, the five tools' `--help` and `package.yml`
  meta, dsm's `format/docs.sh`, `glossary.sh`, `notice.sh`; the stores named in 1.
