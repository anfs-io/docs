---
type: document
kind: research
created_at: "2026-12-18T12:23:12+08:00"
description: "Every source here already writes documents beside its work; practice types them by front matter, keeps per-type directories only for the normative kinds (ADRs), and derives the inverse relations."
generated: {by: claude-code, at: "2026-12-18T12:40:00+08:00"}
---

# Documents in chorus sources: inventory and survey

The research behind [anfs-v19zc](anfs-v19zc-chorus-documents-one-typed-class-beside.md). It has
three parts: what format 2 says today (1), what exists on this host (2), and established practice
(3). Everything here was read-only. cnfs's source was read from a shallow clone in a scratchpad,
because its space repo `cnfs/cnfs-dev/docs` is not installed here and the old clone in
`~/spaces/cnfs/partitia/doc` stops at 2026-10-24.

## 1. Format 2 today (stack/packages/chorus/FORMAT.md, chorus 0.18.1)

- **§1 Files.** `units/` and `items/` are modelled. `items/<id>-<slug>.<part>[.<ext>]` is an item's
  attachment ("a review, findings, a directory of transcripts"), and `units/<unit>.<part>.<ext>` is a
  unit's. `notes/ adr/ reviews/ reports/` are listed "as they are". Files elsewhere are "the
  project's own": chorus reads them only for `[lint: link]`.
- **§2.1 "borrowed from OKF".** OKF is Google's **Open Knowledge Format**, now independent
  (`open-knowledge-format`, v0.3, Apache-2.0); anfs-dev's `records/2wtwf4lucb-doc-structure-review.md` §4.1
  identified it. Format 2 took `type`, `generated`, `verified`, `tags` and `status` with OKF's
  meaning (draft, stable, deprecated: how settled a document is, never work state). The `type`
  values `note`, `adr`, `roadmap`, `deliverable` and `report` are listed "where used", but no rule
  reads them, and only `MIGRATION.md` and the feature catalogs carry them.
- **§2.8 Tags.** `area/`, `ref/` and `deferred` have a meaning; other tags are free.
- **§3 Decisions.** In a unit, decisions are `### D<n>.` headings. A cross-cutting decision is an
  ADR, `adr/<prefix>-NNN-<slug>.md`, in MADR 4 form (`type: adr`, `status:
  proposed|accepted|rejected|deprecated|superseded`, `superseded_by`). chorus.yml's `adr: {dir,
  pattern}` keeps published names (cnfs: `adrs/NNNN-*.md`), and `[lint: adr]` checks only the
  directory and the file names.
- **§8 Links.** Every relative link in every document resolves, except in `reports/` and
  `MIGRATION.md`. This is the one place chorus already reads every document, so a backlink index
  costs almost nothing.
- **Unused so far.** The doc-structure review's R6 ("`type:` on every unit, plan, note, ADR")
  landed only for units and items. No note, ADR or review carries a `type`.

**Where consumers learn it today.**

| Doc | Reader | What it gives |
|---|---|---|
| `stack/packages/chorus/FORMAT.md` | a builder of a tool or adapter; an agent writing items | the normative rules, with lint rule names |
| `stack/packages/chorus/README.md` | a user of the commands | commands, `--json` keys, the ui pages |
| `stack/packages/chorus/CONVERTING.md` | a project that plans in FEATURES.md or ROADMAP.md | how to convert |
| `core/docs/guides/chorus.md` (new, anfs-6uzof) | a consumer setting chorus up | install, source, chorus.yml, work, the agent's view, the dashboard. It says nothing about documents other than items |
| `~/.claude/skills/chorus` | an agent | how to work, pointing to FORMAT.md |

`CHORUS.md` (anfs-wcj6) is **not** about the format. It covers the chorus as a community of agents
over the bus: the chorus id, voices, sections and roles. The word now means two things: the tool
and format, and the community. Format documentation should not go there.

## 2. Inventory: non-work documents on this host

### 2.1 anfs-dev/docs (the anfs project; 44 units, 539 items, lint clean)

| Where | Count | What they are | Front matter | Linked to work |
|---|---|---|---|---|
| `notes/*.md` | 14 | 5 evaluations (cim-eval, herdr-eval, once-eval, orchestrators-eval, push-credentials as options); 2 reviews (cnfs-review, doc-structure-review); 3 proposals (decision-dialogues, shell-sort, dev-debug ideas); 2 working notes (multi-machine, dev-speed); **1 standard (roda-apps)**; 1 reference table (old-names) | 3 of 14 (once-eval, orchestrators-eval, shell-sort), with only `objective` and `status` set to `proposed` or `in progress`. None has `type` | by prose links only. Inbound: cim-eval 11, orchestrators-eval 10, herdr-eval 5, multi-machine 5, roda-apps 3, others 0-1. Notes rarely name item ids |
| `records/roi3zadogj-dev-speed/` | 17 | a mini-project's phase plans and their logs (bang, bumps, phase1, phase2, post-merge, ...): pre-format-2 work, never itemised | none | none |
| `adr/` | 2 | `anfs-001-shell-bands-and-events.md` (Accepted, 2026-12-11), `op-001-remote-credential-forwarding.md` (Accepted, 2026-02-09) | none: `**Status:**` and `**Date:**` written in the body | anfs-001 links shell-sort (which it implements); 2 and 1 inbound |
| `reviews/` | 1 | claude-settings (a review) | none | 3 inbound |
| `reports/` | 5 | `chorus report` output (summary, tech, direction), timestamped names | none | excluded from link lint |
| `dev-process/` | 4 | README (a builders' guide: how anfs gets developed), implode-eval (an evaluation), tool-compliance-review (a project brief, i.e. a plan), tool-dev-efficiency (a proposal) | none | via prose |
| root `*.md` | 12 | AGENT-NATIVE (a proposal, "draft for discussion", 19 inbound), AGENT-NATIVE-REVIEW (a review, 7), AGENT-NATIVE-OVERVIEW (a map), CHORUS (a concept guide), COMMANDS (a builders' guide), ROADMAP, ROADMAP-apps, DELIVERABLE, BACKLOG (a 6-line pointer), MIGRATION (`type: note`), README | MIGRATION only | via prose |
| item attachments | 44 files, 1 dir | 20 `.research.md` (evaluations and surveys; every post-format-2 evaluation went here, e.g. anfs-a36l base44, anfs-avta openbao, anfs-mwz3 orca); reviews: 2 `.review.md`, 1 `.critique.md`, 2 `.audit-*.md`; 2 `.findings.md`; 2 `.inventory.md`; 1 `.flows.md`; 1 `.residue.md` and a `.sh`; 1 `.ux-review.transcripts/` dir; 13 named logs (`.06a-log.md`, `.polish-log.md`, ...) | 2 of them (`anfs-3yf4 ... .inventory.md` and one log) | **implicitly, by file name**. The owning items are 25 plans (11 draft, 7 ready, 6 done, 1 dropped), 2 ideas and 2 tasks. 14 item titles start with Evaluate, Review, Survey, Research or Audit |
| item logs | 111 | `.log.md` (mostly migrated from format 1, with front matter) | most | by name |
| unit attachments | 3 | `container-images.readmes-log.md`, `website.foundation-log.md` (logs), `machine-images.readme.md` (a README) | none | by name |

**Reading.** The evaluation and review practice has already moved. Before format 2 it wrote a
dated standalone note. After format 2 it writes an item whose decision waits on the person, plus a
`.research.md` or `.review.md` attachment (the project-eval skill does exactly this). What is left
unmodelled is (a) the **normative, living** documents (one standard, the two ADRs, the builders'
guides), and (b) the **legacy snapshots** in notes/, reviews/, dev-process/ and the root.

### 2.2 cnfs (cnfs-io/docs at fbf3b9e, 2026-12-17; 113 items)

| Where | Count | What | Front matter |
|---|---|---|---|
| `adrs/NNNN-*.md` | 5 | ADRs (0002-0004, 0007, 0008), `adr: {dir: adrs, pattern: ...}` in chorus.yml | none: `- **Status:** Accepted`, `**Date:**`, `**Deciders:**`, `**Supersedes:**` as bullets |
| `archive/adrs/` | 4 | superseded and withdrawn ADRs (two numbered 0001) | none |
| `archive/plans/` | 12 | pre-chorus plans NNN-*.md | none |
| `units/<unit>.review-<topic>-<date>.md` | 7 | **reviews as unit attachments**: cli usefulness, remaining engines, appwork engines design, model extension (an evaluation), partitia gems, ponytail audit, skills evaluation | none; date in the name and the H1 |
| `units/<unit>.progress.md`, `.patrol.md`, `.log.md`, `.orig-progress.md` | 8 + 2 + 12 + 1 | logs: progress, a coherence-patrol log (append-only) | none |
| `chatter.plan-vanilla-chat.md` (under units/) | 1 | a plan attached to a unit | none |
| `units/<unit>.features.md` | 4 | feature catalogs | `type: note` |
| `notes/` | 1 | feedback on anfs's decision-dialogues proposal (a review) | none |

**Reading.** cnfs reached the same shape independently: reviews and evaluations attach to **the
unit they are about**, and they are dated. It has no item attachments. Its ADRs use the classic
Nygard/MADR body bullets with no front matter, and supersession is recorded by moving the file to
`archive/`. cnfs also has an engine, the unit `okf` (appwork-okf: "OKF-style Markdown projected
into a queryable index"), which is the same idea as a documents index on the product side.

### 2.3 lgat (lgat/next/docs, 2026-10-16; not a chorus source yet)

An Obsidian vault whose AGENTS.md says it outright: *"A document's directory tells you what kind of
truth it is. A document's `status` frontmatter tells you how settled it is."* The directories are
`canon/` (binding: glossary, lifecycles), `reference/` (narrative ground truth), `decisions/` (ADRs
`NNNN_title.md`, "superseded, never edited"), `spec/`, `origin/` (audience-facing), `_gtd/`
("never truth") and `_meta/`. The status vocabulary is `ground-truth | decided | draft | proposed |
superseded`, with `superseded_by` and `date`. A truth hierarchy (canon > reference > decisions >
spec > origin) settles conflicts. `_meta/docs.base` is an Obsidian Bases view: a table by folder and
status, and a "Needs review" view of draft, planning and mixed documents. 9 processed files carry
front matter; 12 inbox files carry none. LGAT is the strongest case for directories as type, and
for a project with its own status words. A chorus extension has to let LGAT keep both.

### 2.4 Categories across all three

| Class | anfs-dev | cnfs | lgat | Shape |
|---|---|---|---|---|
| decision record (ADR) | 2 | 5 + 4 archived | 0 (dir ready) | immutable after acceptance; superseded |
| standard / convention (normative, living) | 1 (roda-apps) | 0 (in code repos' AGENTS.md) | canon/ (glossary) | living, owned, cites its decisions |
| guide (builders' how-to, internals, concept) | 4 (CHORUS, COMMANDS, dev-process/README, AGENT-NATIVE-OVERVIEW) | 0 | reference/ | living |
| evaluation / research / survey | 20 attached + 6 standalone | 2 (as unit reviews) | 0 | dated snapshot, has recommendations |
| review / audit / critique | 5 attached + 4 standalone | 6 (unit attachments) + 1 note | 0 | dated snapshot |
| findings / inventory | 4 attached | 0 | 0 | snapshot |
| proposal | 4 standalone (legacy) | 0 | 0 | now written as a plan item with `needs: person` |
| working note | 3 + dev-speed/ | 0 | _gtd/ | loose |
| log / progress / patrol | 124 attached | 23 unit attachments | 0 | append, newest first |
| report (generated) | 5 | 0 | 0 | generated, never edited |
| transcript | 1 dir | 0 | 0 | raw evidence |

## 3. Survey of established practice

Primary sources were read on 2026-12-18.

| Source | Typing | Lifecycle | Immutability | Relations | Index |
|---|---|---|---|---|---|
| **OKF v0.3** ([SPEC](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md)) | **`type` is the only required key**, a free string; unknown types MUST be accepted. Directories are the producer's grouping, not typing. `.md` without `type` is skipped | `status: draft \| stable \| deprecated`, absent = stable; `stale_after` | none; retire = deprecate in place; a move leaves a stub with `superseded_by` | untyped Markdown links; path fields (`superseded_by`, `sources[].resource`) are edges; typed relations **deferred** (§12.2); backlinks left to consumers; extensions SHOULD be `x-<producer>-<name>` | `index.md` per directory (may be generated); `description` feeds it; `log.md` frontmatter-less |
| **Diátaxis** ([diataxis.fr](https://diataxis.fr/)) | tutorial, how-to, reference, explanation; **warns against empty per-type directories** | none | none | none | by user need |
| **Nygard ADRs** ([post](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions)) | its own directory, `adr-NNN`, numbers never reused | proposed, accepted, deprecated, superseded | body frozen; only status changes | superseded → its replacement | the directory |
| **MADR 4** ([adr.github.io/madr](https://adr.github.io/madr/)) | `docs/decisions/NNNN-*.md`; category subdirs allowed | `status`, `date`, `decision-makers`, `consulted`, `informed` (all optional) | as Nygard | "superseded by ADR-0123" in the status string | |
| **adr-tools** ([npryce](https://github.com/npryce/adr-tools)) | `doc/adr` | | | `adr new -s N` edits the old one's status; `adr link` writes both directions with custom verbs | `adr generate toc` |
| **Log4brains** ([thomvaill](https://github.com/thomvaill/log4brains)) | `docs/adr`, date-prefixed names (no numbers: avoids merge clashes); per-package `docs/adr` | MADR's | frozen but status | | a static site with timeline and search; metadata guessed from text and git |
| **PEP 1** ([peps](https://peps.python.org/pep-0001/)) | **one flat directory, `Type:` header** (Standards Track, Informational, Process) | Draft → Accepted/Provisional → Final; Rejected, Withdrawn, Deferred, Superseded; **Active** for living Informational/Process PEPs | accepted = "a historical document" | `Requires`, `Replaces` ↔ `Superseded-By` (both stored) | PEP 0, generated |
| **Rust RFCs** ([rfcs](https://github.com/rust-lang/rfcs)) | `text/NNNN-*.md`, number = PR | PR → FCP → active, or closed, postponed | minor amendments only after merge | **header links the tracking issue (the work)** | the repo |
| **KEPs** ([enhancements](https://github.com/kubernetes/enhancements)) | dir per KEP under owning SIG; `kep.yaml` sidecar | provisional, implementable, implemented, deferred, rejected, withdrawn, replaced; `stage`, milestones | living until implemented | `see-also`, `replaces` (forward only); number = tracking issue | |
| **Backstage** ([catalog](https://backstage.io/docs/features/software-catalog/descriptor-format)) | closed `kind` + open `spec.type` | `spec.lifecycle` | | authors write one side (`owner`, `system`, `dependsOn`); **the catalog derives the inverse pairs** (ownedBy/ownerOf, partOf/hasPart) | catalog; TechDocs attach docs **to an entity**, not a doc kind of their own |
| **arc42 §9** ([docs](https://docs.arc42.org/section-9/)) | decisions as ADRs or a table | Nygard's | | link, don't duplicate | §9 |
| **Obsidian Properties, Bases, Dataview** ([bases](https://obsidian.md/help/bases/syntax)) | properties, one type per name vault-wide; folders and properties are equal query sources | | | links, backlinks (computed) | `.base` views filtered by property, folder, tag or link; `this` = the embedding note ("docs linked to this item") |
| **Zettelkasten / PARA / Johnny.Decimal** | stable id per note, hubs not folders / folders by actionability (folder = lifecycle) / one numbered home per item | maturity (fleeting → permanent) | | links state why | structure notes / the four folders / the index |
| **Dublin Core, schema.org CreativeWork** | `type` from a coarse vocabulary; schema.org subtypes Review, HowTo, Guide, Report | `creativeWorkStatus` (Draft, Published, Obsolete); `created`, `modified`, `dateAccepted` | | **inverse pairs**: isPartOf/hasPart, replaces/isReplacedBy, references/isReferencedBy, `about`/subjectOf, `conformsTo` | |
| **Backlog.md** ([CLI](https://github.com/MrLesk/Backlog.md/blob/main/CLI-INSTRUCTIONS.md)) | **per-type directories** `backlog/docs/`, `backlog/decisions/`, ids `doc-N`, `decision-N` from front matter | decisions: proposed, accepted, rejected, superseded; docs none (archive) | | **tasks link outward** (`documentation`, `decisions`, `references`); its JSON resolves them | web UI |
| **Google design docs** ([post](https://www.industrialempathy.com/posts/design-docs-at-google/)) | | draft, review, implementation, maintenance | after shipping, amendments are new docs linked from the original | | |
| **RFC 7322** | | | never edited; errata | `Updates`, `Obsoletes` forward; the index shows the inverse | the RFC index |

**What converges.**

1. **Type is metadata**: OKF, PEPs, Backstage, DC and schema.org. Where per-type directories exist,
   they serve one dominant or **normative** kind (ADRs in nearly every tool, Backlog.md's
   decisions) or an owner (KEPs by SIG). Diátaxis and OKF advise against directories as the type
   system.
2. **A small closed set of types, open subtypes, unknown types tolerated**: Backstage's kind/type,
   PEP's three types, OKF's "must accept".
3. **Two lifecycles.** Decision documents (ADR, PEP, RFC) go proposed → accepted or rejected →
   deprecated or superseded, and their body freezes on acceptance. Living documents (OKF, PEP
   Active, standards) go draft → stable → deprecated, with a freshness date.
4. **One side written, the inverse derived** (Backstage, KEP, RFC 7322, OKF, Obsidian), except
   supersession, where PEPs and adr-tools write both.
5. **Work points to documents by id, and documents to work** (Rust's tracking issue, KEP number =
   issue, Backlog.md's `documentation`/`decisions`).
6. **Indexes come from a front matter scan.** A committed index is a merge hot spot (Log4brains
   dropped numbers for the same reason; format 2 dropped OKF's `index.md` for it). Views by type,
   status and linked work are the common UI (Bases, Log4brains, Backstage).
7. **Minimal required metadata**: OKF requires only `type`. Title, description (the one-line
   conclusion), status, date and the people where it matters. Unknown keys are preserved.
