---
type: item
id: hkjq6thhli
title: "anfs/experts: an expert review any organisation can run, from cnfs's kit"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: thimble
created_at: "2027-01-02T16:39:30+08:00"
generated: {by: claude, at: "2027-01-02T16:39:31+08:00"}
---

# anfs/experts: an expert review any organisation can run, from cnfs's kit

## What

The person, 2027-01-02: cnfs's experts kit (cnfs's docs store: experts/, unit u72015ve3m with D1-D6 and PD1-PD9, items cnfs-oryu, ngy4, gbrg, 020l, 3tsh, h38q; the person's idea, built by cnfs's agent on Sapphire 2026-12-19) becomes an anfs capability: an expert review any organisation can run. Melissa (e1, "Melisa") has the brief and templates and is writing to them; the demo onboarding brings her into cnfs properly. anfs takes the kit over; cnfs becomes its first consumer.

## Spec

From a read-only review of cnfs's kit (2027-01-02): cnfs's docs store at 4108d14, `experts/`,
the unit u72015ve3m (D1-D6, PD1-PD9) and its design note, the items cnfs-oryu, cnfs-ngy4, cnfs-gbrg,
cnfs-020l, cnfs-3tsh and cnfs-h38q, and the commits cdf418d, adaa86a and a5642b4. Nothing in cnfs
changes before stage 5.

### Why the kit can't stay as it is

The kit was written for format 3 (chorus). Under format 5 it breaks in two places. A typed file
outside `records/` is a [lint: doc-type] error, so PD1's `experts/<e>/received/` cannot hold her
documents once they are typed. And the design's `intake:` map is a [lint: field] error. A kind
only exists once a schema declares it. So her documents need a schema and `records/`, and that
is all they need: her front matter and her body stay as they are.

### The words (a proposal: Q2, settled through domain-modeling)

- **expert**: a person (hrm) who knows a domain and writes no code. She describes the problem and
  never the solution. She holds the `expert` seat in the space that runs the engagement. She is
  not a **specialist**, which is an agent (basin 99da0b2c6m).
- **engagement**: one expert on one defined request: its brief, her documents, the questions
  rounds and the feedback. It is a record.
- **intake**: the skill's run over one batch of her documents: receive, check, convert.
- "Expert review" is not used: **review** is already the kind for an assessment of ours (the
  developers' glossary, anfs-v19zc), and this is the reverse, her knowledge coming in.
- The consumers' glossary still says "document type" and lists "schema" under Avoid. That entry
  predates the no-Quire rule and should be corrected in its own commit (beret's).

### What anfs ships (extensions, anfs-io/anfs-extensions, address anfs/...)

| Resource | Where | What |
|---|---|---|
| schema `anfs/expert` | `schemas/expert/schema.yml`, `schema.json` | the ten kinds below |
| skill `anfs/expert-intake` | `skills/expert-intake/` (SKILL.md, skill.yml, `kit/`) | brief, receive, check, convert, questions, feedback |
| package `anfs/experts` | `packages/experts/` (package.yml, `home/.local/lib/anfs/tools/experts/views.sql`, README, tests) | the register as a dsm view (`meta.dsm.view`) |
| routine `anfs/expert-feedback` | `routines/expert-feedback/routine.yml` | the feedback draft, on a schedule |

- Extensions has no `schemas/` or `routines/` yet. Its AGENTS.md "Structure" gains both, and
  nothing in it names another organisation's resources.
- `kit/` is the kit cnfs sent her, byte-identical to cnfs's `experts/templates/` at 4108d14: the
  seven templates, `examples/` and `claude-project-instructions.md`. A test holds them equal to a
  fixture copy. It changes only through a new schema version (below).
- skill.yml leaves out `audience: user`. Otherwise `anfs/ --audience user` would install the skill
  in every space, and with it `schemas: [anfs/expert]` in every store (cnfs's included, before
  its onboarding). A space opts in by naming `anfs/expert-intake` in its `psm.skills`.

### The schema `anfs/expert` (depends `[anfs/document]`)

One schema, because the kinds travel together (as anfs/unit's unit, feature and decision do).
Her six kinds keep her words, unprefixed, so her `kind:` line imports unchanged. The cost: no
other schema in the same store can declare those words.

| Kind | Whose | Lifecycle (`status`) | From |
|---|---|---|---|
| `engagement` | ours | draft, active, paused, closed | `brief.internal.md` |
| `brief` | ours, sent to her | draft, sent | `brief.md` |
| `overview`, `workflow`, `capabilities`, `rules`, `metrics`, `landscape` | hers | draft, ready | the six templates |
| `questions` | ours, answered by her | sent, answered | `templates/questions.md` |
| `feedback` | ours, sent to her | draft, sent | design step 7 |

**Her fields**, on the six kinds and `questions`, as the templates write them today:

| Field | Type | Rule |
|---|---|---|
| `kind`, `title`, `status` | the record's and the document's | title at most 100 characters (the record's rule). A longer one is a question to her, never a silent cut |
| `domain` | string | required. Its values are the store's own (`anfs/document: {validates: {domain: {inclusion: [...]}}}`), because the templates' list is cnfs's |
| `author` | string | may be empty (`""`, as the template ships) |
| `updated` | date | her date. It breaks the naming standard (`_on`) on purpose: her key, kept |
| `example` | boolean | only the kit's examples carry it. The skill refuses to import one |

**Our fields**, added at import and never by her:

| Field | On | What |
|---|---|---|
| `type: document`, `id`, `created_at` | every kind | the store's. `created_at` is her first receipt |
| `engagement_id` | all but `engagement` | the engagement, by id (a link) |
| `item_ids` | her six, `questions` | the intake items that received each version |
| `received_via` | her six, `questions` | claude-project, google-docs, editor, email |
| `result` | her six, `questions` | accepted, questioned, returned (the design's section 8) |
| `unit_id` | `engagement` | the unit it serves (cnfs's experts unit) |
| `person` | `engagement` | the expert's hrm handle, a plain value (as a seat's `person:`) |
| `credit` | `engagement` | `name` or `handle` (D2): how rows credit her. A name is read from hrm, never copied |
| `ownership` | `engagement` | who owns what she contributes (D5: `project`), stated in the engagement's terms |
| `areas` | `engagement` | a list of `{domain, unit_id}` in priority order (D4): where each domain's input lands |

- A version is derived, never written: a record's version is the number of its import commits
  (`Dsm-Item:` of an intake item, from the index). "Received" is the date of the first and of the
  last. The design's `intake.id`, `version`, `received` and `via` become `id`, the derived version,
  `created_at` and `received_via`.
- The index tables are dsm's, generated from the schema (index/schema.sh):
  - `documents` gains `domain`, `author`, `updated`, `example`, `engagement_id`, `received_via`
    and `result` (fields of several kinds).
  - `engagements` holds `person`, `credit`, `ownership` and `areas_count`, with the areas'
    list-of-maps table beside it.
  - `engagement_id` goes to `record_links`, `item_ids` to `document_items`.
- `ui:` is `{label: Expert documents, columns: [title, kind, domain, status, result, created_at],
  facets: [kind, domain, status, result, engagement_id]}`.
- Her body is never edited by us. The skill and its test hold that rule; no lint does.
- A change to a template is a new schema version (`dsm schema create --on anfs/expert`) with the
  kit's templates changed alongside it. The schema is the migration.

### What her documents need to import: nothing

She keeps writing to the templates she has. The skill imports each file with `dsm create --type
document --from <file>`, after merging our fields into her front matter. The file lands at
`records/<id>-<kind>-<slug>.md`. Her keys, in her order and her values, and her body are kept
byte-for-byte, and a test proves it.

- A resend (the same kind and title, in the same engagement) replaces the same record's body and
  her keys, keeps ours, and adds its intake item to `item_ids`. Git keeps every version.
- A lost front matter (a Google Docs export) is rebuilt from the template's first heading
  (`# Capabilities: ...`). It becomes a question only when that fails.
- A domain not in the store's list, or a title over 100 characters, is a question to her. The
  document is filed with `result: questioned`.
- Her Claude Project writes the Sources list as **Her experience** (claude-project-instructions.md).
  The templates write **From my experience**. The check accepts both headings.

### The register: a view, not a file

`packages/experts/package.yml` declares `meta.dsm.view: {sql: ..., rows: experts_register_json,
kinds: {rounds: experts_rounds_json, feedback: experts_feedback_json}}`. The SQL reads only dsm's
index, with every table TEMP (as wim's views.sql does). `dsm list --view experts --where
engagement_id=<id> --json` gives one row per document: id, title, kind, domain, status, version,
received first and last, result, and fed into. "Fed into" is the index's `links` rows whose
target is the document's id: the units, catalog rows (by their line) and items that cite it.
`--view experts.rounds` gives each `questions` record's sent and answered dates; `experts.feedback`
gives each `feedback` record with its sent date. A ui page over the view comes after the CLI and
calls it through RPC (this space's rule).

- When the store declares `anfs/expert`, its expert records shall be in the index (records,
  documents, engagements), and `dsm doc list --kind capabilities` and the view shall read them
  from the index alone. A record of these kinds in a store that doesn't declare the schema is
  [lint: doc-type]'s warning.

### The skill `anfs/expert-intake`: its steps

skill.yml: `requires: [anfs, dsm, wim, domain-modeling, grilling]`, `schemas: [anfs/expert]`,
`settings:` below.

1. **Brief.** With the person, write the engagement record (its areas, credit, ownership and
   person) and the brief record from `kit/`. The brief is generic (D6): the domain in general,
   with no repository, tool or consumer names. The engagement's body holds what the brief leaves
   out. The person reviews the brief and sets it to `sent`, and sends her the brief, `kit/`'s
   templates and examples, and the Project instructions (tier 2: sent outside).
2. **Receive.** The person says a batch has come. The skill takes the files from the folder the
   person names, or from the paths register's activity `expert-inbox` (added by stage 3), never
   from a directory the skill chooses. It makes the batch's intake item (`wim create --kind task
   --unit <engagement's unit> "Intake: <engagement name> batch <n>"`), then imports each file as
   received, in one commit with `Dsm-Item:` of the intake item, before anything else.
3. **Check.** Run `dsm validate` (the schema's fields and values), then the body checks the
   design's section 8 lists: the template's headings in order; a priority and a name on every
   capability and metric row; an example on every rule; a source beside facts about laws,
   products and prices; real people's details replaced by roles (noted on the item). Refuse
   `example: true`. File a `draft` but don't convert it. Set `result` on each document, with a
   line each in the intake item.
4. **Convert** `ready` documents by the design's section 4 mapping, rewritten for anfs:
   - capabilities rows become feature catalog rows of the area's unit (must P1, should P2,
     later P3, no a "Not planned" decision proposal);
   - rules' examples become an item's `## Spec` criteria ("When ..., the engine shall ...");
   - a workflow's steps become the backbone, the P1 slice and event candidates;
   - an overview's Words become the unit's glossary terms, through domain-modeling;
   - metrics become reporting rows, and a landscape becomes surveyed and adapter rows.
   Every row and item cites the document's id, the Ref cell or the item's `refs:`, which is what
   "fed into" counts. D3 holds: her priority sets a new row's P only and never moves an existing
   row. Agreement adds her reference, something new adds rows or items, and a difference from a
   survey or a decision is a `dsm ask` on the intake item for the person. Decisions are only
   proposals. One commit per target unit carries `Dsm-Item:` of the intake item, then `dsm
   validate` and `wim render`. Nothing from her documents goes to an outside service.
5. **Questions to her.** A `questions` record from `kit/templates/questions.md`: at most
   `questions_per_round`, each naming its document and giving our guess, in the brief's words
   only. The person sends it. Her answered copy comes back through step 2 as the same record,
   `status: answered`.
6. **Feedback.** A `feedback` record drafted from the view: what was taken, what was changed or
   left out and why, and what has been built (the rows done and items that cite her). The person
   edits it, sends it and sets it to `sent`. The routine `anfs/expert-feedback`
   (`schedule: every 21d`, a step `dsm list --view experts --json`, then the skill) drafts it on
   a schedule. The person still sends it.

### D1-D6 and the PDs

| | Becomes |
|---|---|
| D1 her own Claude account | the kit's default way to write (`kit/claude-project-instructions.md`). Per engagement, `received_via` records how each document came |
| D2 credited by name | the engagement's `credit` (package default `handle`, e1 `name`) |
| D3 adds, never overrides | a fixed rule of the skill's step 4 |
| D4 areas in order | the engagement's `areas`, ordered |
| D5 the project owns contributions | the engagement's `ownership` (e1 `project`); a later expert's engagement states its own |
| D6 generic, not any consumer's | a fixed rule of step 1 (the brief) |

Settings (`skill.yml settings:`, which the routine passes again): `questions_per_round: 10`
(PD7), `batch_item: true` (PD6), `feedback_every: 21d` (PD8), `minimum: [overview, capabilities]`
(PD2), `priorities: {must: 1, should: 2, later: 3, no: not-planned}` (PD5, D3).

- Still open: PD6, PD7 and PD8, which are settings until e1's first batch has tried them, as
  cnfs's unit said. PD2 is settled by the schema.
- No longer applies: PD1, replaced by `records/` and the schema. The unit's open question
  "whose kit" is answered by this item: extensions.

### cnfs at the onboarding (stage 5: the person with cnfs's coordinator; tier 3, cnfs-io/docs)

- **hrm**: Melissa's person record (level `consultant`) in cnfs's root source, a private one
  (hrm keeps real names in private sources only). Then `hrm seat create cnfs/technical expert
  <handle> --commit`. Both are the person's: her identities.
- **What cnfs's store declares**: the person adds `anfs/expert-intake` to cnfs/technical's
  `psm.skills` (in .anfs), and `wsm install` adds `anfs/expert` to the store. The store also
  declares its domains, `anfs/document: {validates: {domain: {inclusion: [marketing, sales,
  social, bookings, business-development, go-to-market]}}}`.
- **experts/**:
  - `e1-marketing/brief.internal.md` becomes e1's engagement record (person, credit `name`,
    ownership `project`, the areas table as `areas`, unit_id u72015ve3m). Its body is the
    appendix, with paths made ids.
  - `brief.md` becomes e1's brief record. `for: Melisa` goes, since the engagement's `person`
    replaces it, and its status is `sent`, because she has it.
  - `register.md` goes (replaced by the view).
  - `templates/`, `examples/` and `README.md` go: the kit is `anfs/expert-intake`'s `kit/`, and
    cnfs's README points to it.
  - Her documents arrive as records, with no `received/`.
- **The unit u72015ve3m** stays cnfs's. It keeps D1-D6 (now e1's values), its proposals give way
  to one line naming anfs/experts and thimble, and its design note goes to `status: deprecated`
  with a `refs:` to thimble.
- **The six items**:
  - cnfs-gbrg (intake skill), cnfs-020l (checker), cnfs-3tsh (generated feedback) and cnfs-h38q
    (lift out) are dropped, each with `refs:` to thimble.
  - cnfs-oryu (accept, send) and cnfs-ngy4 (her Project) are done once the person confirms that
    the brief went and her Project works. The store still says `draft` for both, and for the brief.

### Stages and their tests (extensions; a fixture store in a temp HOME; never cnfs's store)

1. **The schema.** `dsm schema validate anfs/expert`. A fixture store with `dsm schema add`:
   - every example, with its `example: true` dropped, and a document shaped like hers (empty
     author, an unquoted `updated` date) import, and `dsm validate` is clean;
   - their body and her keys are byte-identical to the input;
   - the index has them in `records`, `documents` and `engagements`, and `dsm doc list --kind
     capabilities` finds them from the index alone;
   - the domain `validates` fails an unknown domain, and a 101-character title fails;
   - removing the schema is refused while records of its kinds remain.
2. **The view.** `packages/experts`. bats over the fixture: a resend makes version 2 with the
   same id; a row and an item that cite a document show in its "fed into"; rounds and feedback
   rows come back. `ppm validate` passes.
3. **The skill**, with `kit/` and the paths register's `expert-inbox`. `psm validate`; the kit
   equals cnfs's at 4108d14 (a fixture copy); `anfs/ --audience user` does not select it.
   cnfs-gbrg's dry run: the examples as an engagement `e0` in a scratch store give an intake
   item, results, a questions record, catalog rows citing their documents and a feedback draft,
   and none of her bytes change. The scratch store is thrown away.
4. **The routine.** `agm routine validate expert-feedback`; `agm routine run expert-feedback -n`
   shows the plan on the fixture.
5. **cnfs's onboarding** (above), with the person: `dsm validate` clean in cnfs's store after it,
   and the view gives e1's rows.
6. **Later**, when basin and two engagements have landed:
   - an agent definition `anfs/expert-intake` (a specialist per batch, in a worktree);
   - `dsm ask` addressed to an expert's seat once she has the ui, in place of the questions
     document;
   - the templates and body checks generated from the schema (a sections capability and a
     lint), which is a kernel change and cnfs-020l's intent.

## Log

### 2027-01-02

- deferred until hrm and fleet devices
  - The person, 2027-01-02: thimble deferred until hrm and the fleet's devices are settled; Q2-Q9 kept in view.
