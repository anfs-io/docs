---
type: item
id: anfs-s38n0
title: "Quire: anfs's document types, their package and overrides, and the document layers"
kind: plan
state: ready
unit_id: 1y234rcrkc
name: pasture
created_at: "2026-12-28T16:48:09+08:00"
generated: {by: claude-code, at: "2026-12-28T16:48:00+08:00"}
---

# Quire: anfs's document types, their package and overrides, and the document layers

The person, 2026-12-28: the task backends for Backlog.md and Jira are closed (river, anfs-wlhl8;
moon, anfs-1edxb; jasmine, anfs-z5jx6; spectrum, anfs-tm7x2: dropped after
[trowel (anfs-l6q2n)](anfs-l6q2n-evaluate-river-s-quire-contract-against.md)'s critical eval), but
the Quire idea stays, scoped to Quire and what it means for dsm and wim. The design overall is
informed by the investigation: the code we write assumes a layered architecture. The terms are
asked here as questions and the diagram redone to show the layers between the client, the tool,
Quire and the store engine. A design and no code: the work is filed once the questions are
answered.

**The one item for this** (the person, 2026-12-28): pasture is the single item for Quire, the
document types and the document layers. Venture's
([anfs-pfjaa](anfs-pfjaa-the-docs-store-s-layout-a-section-per.md)) design of the document
store's document types is merged into it and venture dropped: its decided rules are section 6, its
open questions Q7-Q9, its rounds section 7.

## Spec

### 1. What Quire is

Quire is anfs's standard set of **document types** (the consumers' term, venture Q35: what a
document store's documents are, their fields, the values each may take and their workflow).
"Quire" is its brand, a placeholder until domain-modeling settles it (Q20). It says what a record
means: what an item is (its fields, its relations to other items, its workflow states with their
categories, its aliases, its log, the questions asked on it, its attachments) and how records
relate to one another (references, attachments, questions on any record, the `after:` graph across
document stores). It is abstracted both from the tool that serves it (wim) and from the store
engine that keeps it (dsm, git and Markdown): it says what a record means, never where it is or how
its bytes are written.

**Its package** (Q3, the person in review): `quire`, a package of its own, with no dependencies
yet. It holds the specification, the JSON Schema and the standard document types: the item's
fields, its item kinds, its workflow states with their categories, and the default tag vocabulary.
wim is its own package and depends on dsm and on quire; dsm never depends on quire; the stack
ships both quire and wim.

**Its defaults and an organisation's overrides** (Q5): Quire defines the front matter (the field
names, their types, which are required, the valid values: kinds, states, tags) and the workflow.
Quire ships the defaults; an organisation overrides some of them per document store: its own state
names, each mapped to one of Quire's categories (Q7, venture Q29), its own tag vocabulary, perhaps
an item kind of its own. Which file holds the overrides is Q6.

Its starting text is river's definition, field by field
([river, Plan section 1](anfs-wlhl8-wim-s-task-contract-capabilities.md#1-quire-s-definition)):
the core (id, title, kind, state with its category, body, version), the optional fields (alias,
unit, epic, after, refs, tags, priority, assignee, needs, created and closed, repos, objective,
issue, report, generated and verified, log, questions, attachments), what is derived and never
stored (blocked, depth, unblocks, progress from the trailers, backlinks), what is the store
engine's and not Quire's (path, sections, url, files, links_to), and the related records (units
with their decisions and catalogs; epics). The one change from river: an id's grammar is the store
engine's (Q13); Quire says only that an id is unique in its document store, stable and never
reused.

**Worth writing down on its own**, whether or not any other backend ever comes. Trowel's point 8
([research, part 8](anfs-l6q2n-evaluate-river-s-quire-contract-against.research.md#8-the-alternative-attack-7-and-quire-alone-attack-8)):
"Quire as a definition holds up, but it is small": the item's shape already exists as the RPC
result of `wim.item.show` (`sdk/schema/anfs.openrpc.json`) and the sdk's generated types, and its
rules are FORMAT.md 2.3-2.5 and 2.10. Written apart from the files it "pays off for the sdk, a later
remote backend, and the split river draws (meaning in wim, files in dsm)"; its risk is a second
spec beside FORMAT.md that drifts, so the schema is the one source and FORMAT.md becomes its
encoding (trowel Q4). Trowel's other findings bound what this item claims: no id pattern per store,
no contract, capabilities or extension (trowel Q5: they wait for a remote with a named user), and
no conformance suite until a second backend is real.

**Today Quire has no home.** Its meaning is spread over five places that each hold part of it:
FORMAT.md (the rules), wim's `package.yml` (the kinds' declarations: place, id, the alias rule),
wim's library (fields, workflow, the graph, validation: `WM_KINDS`, `WM_STATES` in `wim.sh`,
enforced by `lint.sh`), dsm's loader (a second parse of every item's fields, the alias rule and
what "active" means: section 3), the sdk's schema, and the ui (the states and priorities as
constants). The quire package is the source; the others ask it.

### 2. The layers

Four layers, each calling only the one below it, never around it and never up:

1. **Clients** (Q21): the person and agents at the CLI, the anfs ui (its plugins, through the
   toolkit API), agm and anfsd. They know commands and their `--json`, nothing else: no file, no
   path, no field's meaning beyond what the command gives (a state's list comes from the command).
2. **Tools** (Q23): wim for items and units; dsm's own commands; rsm, vrm and cxm for their
   families; later the decisions' and terms' tools if cream's (anfs-d9ylx, kiv) answers make them.
   A tool parses a request, checks a grant, and applies Quire.
3. **Quire, the document types**: what records mean (section 1). Its rules (a state's category, an
   alias released on close, a cycle in `after:` refused, a question's type and states) run here,
   once, in the code that reads the quire package (wim's, for items: Q4).
4. **The store engine** (Q22): dsm's record layer (`dsm record create|update|commit|resolve`, the
   kinds' declarations it reads, ids allocated and resolved, front matter and body as text, the
   index and search over text, atomic writes, commits with their trailers, migrate) over git and
   Markdown. It knows that a record has an id, a kind, a place and fields; it never knows what a
   field means.

**The line between Quire and the store engine** is meaning against encoding (Q5): Quire says what
an item's `state` is, its valid values and which of them close it; the store engine keeps only the
encoding: YAML front matter in Markdown, the item's file under `items/` (named by its id and slug),
a Q&A sidecar beside its record (named by its id, `.qa.yml`), an attachment's name starting with
its record's id and a dot, the order of the keys. It may check a value against what is declared,
as a plain enum check, without knowing what the value means. A field's meaning never sits in the
store engine; a path, a file name or a key order never sits above it.

**Where dsm sits.** dsm is more than one thing today, and the layers say which:

- **dsm's commands**, in the tools layer: across the families (`dsm show`, `list`, `search`,
  `ask`, `validate` over the whole document store, the register's `dsm notice`) and the tool of the
  plain document types no family tool keeps (`dsm doc`: guides, standards, research, reviews,
  notes). Across the families, dsm is a client of the family tools: it reaches an item through
  wim's commands, never by its own parse of the item's file (optic, anfs-akuyt, is that move).
- **dsm's store engine**, in the store layer, under Quire: what `dsm record` already is to wim
  (`kernel/packages/dsm/README.md`: "The store layer a tool writes its records through"). wim calls
  it through its commands (`wim.sh:3-5`: "read with dsm record list and written with dsm record
  create, update and commit"), which is the layering working.
- Whether these stay one package or split (the commands one tool, the engine another, or a
  library) is Q11's follow-up, not settled here.
- **dsmd** stays an open idea (cream's log, 2026-12-28: dsm the generic API, dsmd a service
  managing access to the document stores whichever tool's they are). Nothing here designs it. The
  layers keep it possible: if the store engine sits behind one write boundary (river Q17, trowel
  Q8's own small task), a service can take that boundary over later without a tool above noticing
  (Q12).

**How this relates to the package layering.** kernel AGENTS.md's "Layering" is a different axis:
which package may depend on or name which (the layer marks `core`, `agents`, `common` and the
extensions' marks, checked by `ppm validate`; core never names stack or a harness, checked by
`tests/layering.sh`). That is a dependency rule between packages, fixed when a package is written.
These layers are a call rule inside the document store at run time: dsm and wim are both marked
`agents`, and the clients, tools, Quire and the store engine all sit inside that one mark. Neither
implies the other; both hold (Q17). The nearest existing rule is "One tool keeps each kind" (kernel
AGENTS.md): every other tool goes through a kind's tool, never its files. That rule stops a client
or a sibling tool reading wim's files; it cannot see the store engine interpreting them, because
dsm keeps those files by declaration (`store: dsm` in wim's `package.yml`) and so passes
`tests/ownership.sh`. These layers add what it lacks: the keeper of the bytes is not the keeper of
the meaning. And against own, wrap, plug (silver, anfs-t11yo; `kernel/docs/architecture/own-wrap-plug.md`):
Quire is owned; the store engine is owned and meets editors by protocol (git and Markdown); if a
task backend were ever reopened it would plug beneath Quire, a second store engine under the same
document types, which is why Quire sits above the store engine and not inside it.

### 3. The rule for code

**New code assumes the layers now** (Q10): a client calls a tool's command; a tool applies Quire;
Quire's rules call the store engine; nothing reaches past the layer below, and nothing below learns
what is above. What breaks it today, from the code (kernel f5fbac00; `rg -L` from the space's root
into `kernel/packages/dsm`, `wim` and the ui):

**The store engine holding Quire's meaning** (the biggest: it sits under every dsm command):

| Where | What it knows that is Quire's |
|---|---|
| `dsm/lib/dsm/format/format.sh:74-152` (`_fmt_load`) | globs `items/*.md` and `units/*.md` and parses every item's `kind`, `state`, `unit`, `after`, `needs`, `alias`, `priority`, `assignee`, `report` by name, a second parse beside wim's; run by validate's lint (`:935`), git history (`:240`, `:362`), the documents' commands (`docs.sh`, five calls) and migrate (`migrate.sh:237`), and behind the alias lookup `_fmt_find` (`:181`) |
| `format.sh:163` (`_fmt_alias_claim`), `:174` (`_fmt_active`) | the alias rule (unique among active items) and what "active" is (`done` and `dropped` close), though wim's `package.yml` declares both (`alias: {..., unless: {state: [done, dropped]}}`) |
| `format.sh:539-572` and `wim/lib/wim/items.sh:161` | wim's feature catalog parsed twice, in both packages, under the same comment |
| `format/notice.sh:91` | a notice's state from its items' `state == "done"` |

**dsm knowing a family's content** (cream's finding: what venture's talk of 2026-12-26 called dsm
knowing content):

| Where | The family |
|---|---|
| `format/docs.sh:25` (`FMT_ADR_STATUS`), `:472-473` (`_doc_frozen`), `:601-620` (`_doc_lint_frozen`), `:886-910` (the next ADR's number, MADR's sections) | decisions: an ADR's statuses, its frozen body, its numbering |
| `format/docs.sh:381-391` | decisions: every unit file read for its `### D` headings (the units are wim's) |
| `format/glossary.sh` (283 lines), `:200-211` (`_gl_lint_vocabulary`) | terminology: the glossary's shape, and the vocabulary check reading open items' files, choosing them by `I_STATE` (Quire's workflow) |

**Readers going to files instead of commands** (optic's cases: dsm's commands answer for items
from the engine's parse, not from wim):

| Where | The reader |
|---|---|
| `index/index.sh:491-505`, `:726-771` | the index: an item, its attachments and its Q&A sidecar told apart by the `items/` path, hard-coded rather than read from the kind's declared `place:` |
| `format/refs.sh:146-167`, `:284-292` | references and backlinks: an item found by globbing `items/` for its id, with or without a slug |
| `format/qa.sh:478-490` | the questions: sidecars only under `items/`, each checked against the loader's items |
| `format.sh:89-97` (through `dsm show`, `list`, `search`, `validate`) | records shown, listed, searched and validated from the loader above |
| `wim/ui/lib/wim_ui.rb:12-13`, `filters.rb:21`, `views/items.rb:262`, `:292`, `plugin.rb:193` | a client holding Quire's values: the states and priorities as constants, so a document store's own workflow (Q7) would not reach the ui |
| `wim_ui.rb:19` (`ITEM_FILE`) | a client holding the store engine's encoding: an item's file name |

**wim writing the encoding** (the other direction): `wim/lib/wim/write.sh:6-17` builds an item's
front matter and `## Log` as text, in its own key order, and hands the whole file to `dsm record
update --from -` (river: "the copy of dsm's front-matter writer in wim's `write.sh`"). Quire
deciding the value is right; wim deciding the bytes is the store engine's job done above it.

**The id grammar** (thought to be in two places: two definitions, and thirteen copies in three
shapes):

| Shape | Where |
|---|---|
| prefix of 1-12, a dash, 4-8 of base 36 | the two definitions, `dsm/lib/dsm/format/format.sh:21-22` (`FMT_ID_RE`, `FMT_ID_PAT`) and `wim/lib/wim/wim.sh:26-27` (`WM_ID_RE`, `WM_ID_PAT`); copies in `dsm/bin/dsm:612` (`CLI_GIT_RECORD_MATCH`), `dsm/lib/dsm/stores.sh:393` (the prefix), `wim/lib/wim/lint.sh:363`, `rsm/lib/rsm/report.sh:628`, `:630`, `rsm/lib/rsm/facts.sh:252`, `containers/ui/views/events.rb:502` (4-8, any prefix length) |
| any prefix, a dash, any length | `format/refs.sh:28`, `:61` |
| any prefix, a dash, 4 or more | `format/migrate.sh:160`, `wim/ui/lib/wim_ui.rb:15` (`ID_PATTERN`, the routes' matcher), `dsm/ui/lib/dsm_ui.rb:14`, `wim/ui/lib/paths.rb:47`, `dsm/ui/lib/docs.rb:48` |

The ui accepts ids the store engine would never allocate, and refs.sh resolves tokens the loader
would never read as ids. Under the layers the grammar is the store engine's (it allocates and
resolves ids for every record kind), given out once through its command, and every layer above
asks (Q13).

**What this does not do**: rename or move any code. Each break above is moved by its own item: the
readers by optic; the families' content by cream's decisions and terms tools if they are answered
(kiv now); the grammar, the loader's second parse and the ui's constants as follow-ups of Q13-Q16.

### 4. The diagram

The layers, replacing cream's layered views v1 and v2 for this purpose (cream keeps its families
table, on hold). Solid arrows are calls, each one layer down; the dashed ones are what the code does
today around them (section 3).

```mermaid
flowchart TB
  classDef client fill:#eef2f7,stroke:#5a6b85,color:#111
  classDef tool fill:#dfe9f7,stroke:#3b6db3,color:#111
  classDef quire fill:#e3f3e1,stroke:#3d8b3d,color:#111
  classDef store fill:#fbeccf,stroke:#b07a1c,color:#111
  classDef later fill:#f2f2f2,stroke:#888,color:#111,stroke-dasharray:4 3
  subgraph L1["1. Clients: they know commands and their JSON"]
    direction LR
    cli["the person, agents: the CLI"]
    ui["anfs ui: its plugins, through the toolkit API"]
    agm["agm, anfsd"]
  end
  subgraph L2["2. Tools: the commands"]
    direction LR
    dsmx["dsm across the families: show, list, search, ask, validate, notice"]
    wim["wim: items, units"]
    dsmdoc["dsm doc: the plain document types"]
    fam["rsm, vrm, cxm; decisions, terms (cream, kiv)"]
  end
  subgraph L3["3. Quire: the document types, what records mean"]
    direction LR
    qi["items: fields, workflow states and categories, aliases, after, log"]
    qr["how records relate: refs, attachments, questions on any record"]
    qo["other families' document types, later"]
  end
  subgraph L4["4. The store engine: dsm record, the index, git"]
    eng["records by their kinds' declarations: place, id and its grammar, front matter as text, a plain enum check, the index, atomic writes, commits with trailers, migrate"]
  end
  files[("git and Markdown")]
  L1 --> L2
  dsmx -- "a family's records, through its tool" --> wim
  dsmx -- "through its tool" --> fam
  wim --> qi
  wim --> qr
  dsmdoc --> qr
  fam --> qo
  L3 --> L4
  eng --> files
  dsmx -. "today: the engine's own parse of items" .-> eng
  eng -. "today: knows state, alias, active" .-> qi
  ui -. "today: states, priorities, the id grammar" .-> qi
  class cli,ui,agm client
  class dsmx,wim,dsmdoc,fam tool
  class qi,qr quire
  class qo later
  class eng store
```

### 5. The terms

Questions for a domain-modeling session (Q20-Q26), nothing written to a glossary. The words already
taken, which these must not meet:

- **product**: not a term in either glossary, but the person's word for the third layer of the
  whole stack (anfs, cnfs, then the products: RWS and LGAT), and the glossaries' prose uses it so
  ("your product's users", kernel `docs/concepts/glossary.md`; "a tenant is a product's customer",
  `docs/GLOSSARY.md`, bus participant). Quire as "the product" would give it two meanings.
- **layer**: a consumers' term already (one of several copies merged in order: a source's copy of
  a package, a level of settings), and the developers' `core`, `stack (the layer)` and `layer mark`
  are the package layering. Bare "layer" for these four would be a third meaning.
- **consumer**: the developers' `consumer (the bus's)`, and the glossaries' own audience ("the
  consumers' glossary"). The toolkit API's terms already say **client** ("a client calls a method").
- **format**: the developers' term for FORMAT.md's rules; river used it for an encoding (Backlog.md,
  Jira), which by Q5 is the store engine's side.
- **model**: unclaimed as a term, but the consumers' `agent` is "an AI model working in a harness":
  a bare "model" in anfs's docs reads as the AI's. Quire needs none: it is the document types (Q20).
- **schema**: avoided in the consumers' glossary (under `document type`: "JSON Schema's word").
- **store**: the bare word is avoided in the consumers' glossary (under `document store`, venture
  Q33); the person's words of 2026-12-28 are parent store, child store and plain store (Q26).
- **family**, **family tool**: cream Q14 already sends them to the session; not asked again here.

### 6. Carried from venture, decided

The rules venture (anfs-pfjaa) settled, cited by its questions; each holds here.

- **Each document store describes itself** (Q28, the person 2026-12-27): a document store holds a
  child document store per document type, each with a `store.yml` of its own saying what its
  documents are; an organisation's valid values (its kinds, its states) are the document store's,
  so one store's workflow can differ from another's (marketing with three states, product with
  five). The tools ship a standard set: wim's then, the
  quire package's since Q3.
- **Data against tool settings** (Q32): data (what the documents are: kinds, states, transitions,
  tags, fields) is the document store's, true wherever it is read; tool settings are at three
  levels: the package's meta (what the tool is), the person's (`~/.config/anfs/tools/`, their
  preferences) and a space's block in `space.yml` (how that space uses the tool, a child space
  tightening what is above it).
- **document store** (Q33): the term, never the bare "store"; one inside another a child document
  store; `store.yml`, `dsm store` and the `docs` repository keep their names.
- **document type** (Q35): what a document store's documents are (fields, valid values, workflow),
  declared in its `store.yml`.
- **meta** (Q37, developers'): the `meta:` part of a package's manifest, what its tool is (kinds,
  block and its schema, RPC, ui, git records, layer, document types and their defaults), never
  edited by a person.
- **setting** (Q38 a): a value stated at a level, the person's or a space's block; policy stays the
  word for a value only tightened.
- **parent, child, root** (Q40): for every tree (spaces, document stores, epics), the thing its noun
  alone, parent or child only for the relation, root the top, above and below for any depth;
  the old names are in `records/ux1njp9s30-old-names.md`.
- **The kind words** (Q39): the glossaries hold only scoped terms: resource kind, state kind, record
  kind, item kind, workflow state, XDG state; the fields `kind:` and `state:`, the register's
  `class:` values and the commands keep their names.
- **Units and epics, two axes** (Q30): a unit is a lasting part of the project (its decisions, its
  feature catalog), an epic an outcome that crosses units, ordered, done when its items are; an
  item has one unit and at most one epic; an epic's groups are child epics (Q40). The record is
  crag's (anfs-e1zqi).
- **Before them** (2026-12-26): a document store's marker is `store.yml` at its root (Q21); a
  space names its store in dsm's block, `dsm: {store: ...}`, singular (Q22 a); wim extracted from
  dsm first (Q27: mambo, anfs-rp3dk, landed); venture's Q1-Q16 retired, what survives asked again
  in the round it belongs to (Q31: section 7).
- **The checks** (the person's direction, 2026-12-27): every level of Q32 is checked, and a round
  is done only when its checks are built and tested: a document store's `store.yml` against its
  tool's meta (every state in a category, transitions naming real states, refs naming real
  stores); every document against its document type (required fields, closed values: a misspelt
  `fleet` tag caught; refs that resolve; a state reached by an allowed move), by the owning tool's
  `validate`, composed by `dsm validate` and run on commit; a space's block and the person's
  settings against their schemas; the glossaries' vocabulary over every document store; `dsm
  migrate` ending at zero fails.

Left from venture's glossary job (its log, 2026-12-28), still to do: the ui's strings (the dsm and
wim plugins and their tests) and the vendored SDK still use the old words; the setting page saying
which level wins, the order checked across the tools first (Q38).

### 7. The rounds: the items first

Venture's order, one document type at a time, each round done when its checks are (section 6):
the document store itself (what every child document store shares, its `store.yml`'s shape), then
items, units, decisions, glossary, standards and guides, notes, reports, releases, context,
attachments. Venture Q31's survivors join their rounds: its Q7-Q9 (domains) the glossary round, Q11
(release notes beside the release, reports by entry) reports and releases, Q12 and Q15-Q16 (the
store.yml's blocks, format 3 and its migration) the document store's own; and its Q19 (a document
store is its own context, a space one of its consumers), open since 2026-12-26 and waiting on the
layering review, the document store's own round too.

**The items round, next** (the person, 2026-12-27), after this item's answers and optic: a tag the
person uses for a body of work (`fleet`: every item about a machine's state, keys, the tailnet) and
an epic (fleet's three use cases: personal, package manager only; a single user on anfs; a fleet on
anfs) as things the document store supports deterministically: a tag vocabulary it declares (Quire's
default, the organisation's own by Q5 and Q6, so validate catches a misspelt tag), and an epic,
either an item kind the document store adds or a record kind of its own, a parent of items (crag
waits on this). concert (anfs-860hm) Q9 (decided, 2026-12-28): `dsm validate` refuses an undeclared
document type, built in this round.

## Plan

1. The person answers Q1-Q27 (Q3 already decided; Q20-Q26 in a domain-modeling session, the
   grilling skill for the round).
2. Done (2026-12-28): filed, each its own item, then reshaped by padlock (anfs-60e8g), the review
   before the unattended build. The Quire chain, set in its items' `after:`: pigeon, pug and weasel
   (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh), which hearth waits on; hearth (anfs-vpwr0), the quire
   package (Q1-Q5, Q7, Q20; items only, padlock Q6; one read command, padlock Q7); resin
   (anfs-tzel4), the ratchet (Q16), right after hearth with today's debts on its allow-list
   (padlock Q11); walnut (anfs-wzp7s), aliases never reused (Q13's note), and turnip (anfs-s8q3a),
   the ui holds no part of Quire (Q14, dill's phase 1), both after hearth (padlock Q2, Q8, Q13);
   egret (anfs-ucbxp), `quire.yml` and tools bound to a state's category (Q6 a, Q7), with bluebell
   (anfs-cjpp8) folded in and dropped (padlock Q8-Q10, Q13); zinc (anfs-o3ny7), the store engine's
   write boundary, values not text (Q12, Q18); optic (anfs-akuyt), dsm's readers on wim's commands
   by a kind's declared tool (padlock Q1 b); then sagebrush's three (Q15, padlock Q12), between
   dill's phase 1 and phase 2: bangle (anfs-1vgw0), the feature catalog parsed once; island
   (anfs-l2a6f), the units' decisions and the glossary's items through wim; sagebrush
   (anfs-89xei), what optic left, the timings taken again. pendant (anfs-9dfza), configurable ids,
   is dropped (padlock Q3). Every one of them writes and logs its Plan before code, says its undo
   and takes its timings (padlock Q12, Q16, Q17). The words (Q8, Q20-Q26) in both glossaries, the
   AGENTS.md block and the diagram (Q17, `docs/architecture/document-layers.md`): kernel 96a2c208.
   Cream's views v1 and v2 marked superseded (Q19).
3. optic (anfs-akuyt) in the chain above, after zinc: dsm's readers moved onto wim's commands, the
   first break closed.
4. The items round (section 7) after this item and optic, then the other rounds in order.
5. **Every refactor that follows from this item measures its cost before and after** (the person,
   2026-12-28; Q27): on main first, then again on its branch, the same measures on the same
   machine, the before and after reported in its log and its merge. The measures: `wim list`, `wim
   show`, `dsm show`, `dsm search` and `dsm validate` on this document store's roughly 1,000 items;
   agm's prompt hook; the ui's item pages (the list and an item's page). padlock Q17 widened them: the
   bench sets (best of 3) and the live set on a pinned docs commit, the writes and the pre-commit
   check, the branch's tools under `ANFS_JOB`, the ui's pages cold and warm; a regression over
   25% on a live read stops that merge for the person.

**Decided:** (the person, 2026-12-28, in review) Q3: quire is its own package, with no dependencies
yet; wim its own package, depending on dsm and quire; dsm never on quire; the stack ships both. And
the core of Q5: Quire defines the front matter and the valid values, ships the defaults, and an
organisation overrides some of them; Q5's detail and Q6 are asked.

Quire and the document types

1. Quire is anfs's standard set of document types: what records mean (an item's fields,
   relations, workflow states and categories; how records relate: refs, attachments, questions),
   abstracted from the tools and from the store engine, and written down whether or not another
   backend ever comes (trowel Q4). Rec: yes.
2. Its scope is every family's document types, items written first (Quire 1 is river's definition,
   the id's grammar moved to the store engine); the other families' come with their tools (cream,
   kiv), one round at a time (section 7). Rec: yes.
3. The package: `quire`, its own, no dependencies yet: the specification, the JSON Schema and the
   standard document types (the item's fields, item kinds, workflow states with their categories,
   the default tag vocabulary); wim depends on dsm and quire, dsm never on quire; the stack ships
   both. Decided (the person, in review).
4. quire holds data and its specification, no library: the rules run in the tools that read it
   (wim, for items), and the sdk and the ui read the same JSON Schema. Against: a library in quire
   that wim and dsm load ("One tool keeps each kind" forbids another tool's library, and dsm never
   depends on quire). Rec: yes.
5. Quire defines the front matter (field names, types, which are required, valid values: kinds,
   states, tags) and the workflow, and ships the defaults; an organisation overrides some per
   document store (its state names mapped to Quire's categories, its tag vocabulary, perhaps an item
   kind of its own). The store engine keeps only the encoding (YAML front matter in Markdown, paths,
   the files beside a record, key order) and may check a value against what is declared, a plain
   enum check, never knowing what it means. Rec: yes.
6. The overrides' file: a) `quire.yml` in each document store, read by quire's readers (wim), never
   by the store engine, by this item's own layer rule, `store.yml` staying the engine's (prefix,
   layout, placement), and the engine's enum check given the values by the tool; b) the document
   store's `store.yml`, in Quire's format. Rec: a. Reverses, if a: venture Q35's definition, now in
   the consumers' glossary ("declared in its `store.yml`"), venture Q28 and Q32 (a store's valid
   values in its `store.yml`), and concert (anfs-860hm) Q9, decided today (package.yml the one
   declaration of a document type's tool and place; a child document store's `store.yml` only its
   values), which also takes placement out of `store.yml`, where a puts it. b keeps all three.

Carried from venture

7. Tools bind to a workflow state's **category**, never its name (venture Q29): each state a
   document store declares is in one of a closed set Quire defines (`open`, `active`, `done`,
   `dropped`; wim's in venture's text, Quire's since Q3), and the tools' behaviour (what can
   start, blocked, a unit's derived progress, `closed:`, an alias released) keys off the category;
   the document store names, orders and adds its own states and their allowed moves. The spike:
   job venture-workflow, kernel 0e57b93e, never merged (two demo stores, three and five states).
   Rec: yes.
8. **workflow** [consumers'] (venture Q36): a document type's workflow states and the moves allowed
   between them, each state in one of Quire's categories; **category** with it. Settled with Q7.
   Rec: then.
9. venture Q34 (two spellings for a store and an epic inside another) was overtaken by its Q40 (parent and child for every tree,
   decided): dropped, nothing to write. Rec: drop.

The layers

10. Four layers, clients, tools, Quire, the store engine, each calling only the one below, never
    around and never up; new code assumes them now. Rec: yes.
11. dsm is two things: its commands in the tools layer (across the families, a client of each
    family's tool; and the plain document types' tool), and the store engine under Quire (`dsm
    record`, the index, git); whether they split into two packages is decided at the first item
    that needs it, not now. Rec: yes.
12. dsmd stays an idea, not designed: the store engine goes behind one write boundary (river Q17,
    trowel Q8), so a service could take it over later with nothing above changed. Rec: yes.

The rule for code

13. The id grammar has one definition, the store engine's (it allocates and resolves every record
    kind's ids), given out through its command (`dsm store show --json`); every other layer, the
    ui's routes and rsm included, asks it; Quire says only unique, stable, never reused. Rec: yes.
14. A client holds no part of Quire: the ui's states, priorities and file pattern come from wim's
    commands (a document store's own workflow, Q7, then reaches it unchanged). Rec: yes.
15. Today's breaks (section 3) are debts, each moved by its item (optic for the readers, cream's
    tools for the families' content, Q13 and Q14's follow-ups) or at the next touch (silver Q9),
    never copied as a pattern. Rec: yes.
16. A ratchet holds the store side, as `tests/ownership.sh` does: dsm's store engine naming a field
    or a place of a kind another tool declares fails, the known debts listed with their item.
    Rec: yes.
17. These layers and the package layering (layer marks; core never names stack) are two rules on
    two axes; kernel AGENTS.md gets a block for this one beside "One tool keeps each kind", and
    `docs/architecture/` the diagram, once the words are settled. Rec: yes.
18. Quire's writes go to the store engine as values, not text: wim hands dsm the fields and body it
    changed, and the store engine writes the front matter (`write.sh`'s copy of the writer goes).
    Rec: yes.
19. This item's diagram replaces cream's layered views v1 and v2 for the layers; cream keeps its
    families table, on hold. Rec: yes.

The words (to domain-modeling; nothing settled here)

20. No new term for Quire's kind of thing: Quire is anfs's standard set of **document types**
    (venture Q35's term), "Quire" its brand; "document model" dropped, as are product, bare model,
    format and schema (section 5). Rec: yes.
21. The first layer: **client** (the toolkit API's word already), not "consumer" (the bus's
    consumer; the consumers' glossary). Rec: client.
22. The fourth layer: **store engine** (dsm's record layer, the index, git), not "store layer"
    (layer is taken) nor the bare "store" (avoided). Rec: store engine.
23. The second layer: **tool** (the consumers' glossary's "a command a package puts on your
    path"), not "command" (one verb of a tool) nor "family tool" (cream Q14's, for a tool of a
    family). Rec: tool.
24. The four together: **the document layers**, always scoped, the bare "layer" staying the
    consumers' term (merged copies) and the package layering keeping its layer marks. Rec: yes.
25. The glossaries: Quire the consumers' (a person meets it in the docs, the ui and the package
    list), defined as the brand of anfs's standard document types, document type already there;
    store engine and the document layers the developers'; client and tool already consumers' terms
    (tool) or the toolkit API's (client), changed only if Q21 or Q23 reword them. Rec: yes.
26. The store words: the person said "parent store, child store, and just plain store" (2026-12-28);
    venture Q33 decided **document store** (the bare "store" avoided: secret store, key-value store,
    iso store), one inside another a child document store, and the glossary says so. a) Q33 kept:
    document store in full, a child, parent or root document store, the short "child store" only
    where the sentence already says which; b) Q33 reversed: the bare **store** a term, parent, child
    and root store beside it. Rec: a.

Measuring

27. Every refactor that follows from this item measures its cost on main first and again on its
    branch, and reports the before and after (Plan, step 5): `wim list`, `wim show`, `dsm show`,
    `dsm search` and `dsm validate` on this document store's roughly 1,000 items, agm's prompt hook,
    and the ui's item pages. Rec: yes.

**Decided:** (the person, 2026-12-28) Q1 yes; Q3 as decided in review; Q5 yes; Q6 a (`quire.yml` in each document store, read by wim, never by the store engine; it reverses venture Q35's wording, venture Q28 and Q32, and concert Q9); Q7 yes; Q9 dropped; Q10, Q11, Q12 yes; Q20-Q27 yes (Q21 client, Q22 store engine, Q23 tool, Q26 a). Still open: Q2 (what a family is), Q4 (a library in quire), Q8 (workflow, with Q7), Q13 (the person asks for the id scheme to be configurable, today's the default; aliases likewise), Q14-Q19 (to be explained in detail).

**Decided:** (the person, 2026-12-28, the second pass) Q2 yes (a family: the other document types, reports, releases, decisions and the rest); Q4 a (rules as data in quire, the computed ones in wim, a quire library only when a second Quire tool needs it); Q13 yes, and configurable: the id scheme a document store's setting in its `store.yml` (today's prefix and five of base 36 the default; sequential integers, UUID or ULID the others), the store engine allocating ids and giving out the pattern, Quire's one rule unique, stable, never reused; aliases are Quire's, their word list overridable in `quire.yml`, and an alias is **never reused**, not even after its item closes (this reverses FORMAT 2.4's release of an alias on close: the person, "a bad idea"; the one or two duplicates now in the store are fixed in the same work); Q14 yes; Q15: the debts are refactored in an item of their own after dill's (anfs-l3ntf) phase 1 lands and before its phase 2, the timings taken again; Q16 yes, its allow-list empty once Q15's item lands; Q18 yes. Open: Q8, Q17, Q19.

**Decided:** (the person, 2026-12-28) Q8, Q17, Q19 yes: every question of this item is answered. Q17 is documentation only (no package changes; Q11 keeps dsm one package until a need).

**Decided:** (the person, 2026-12-28, padlock anfs-60e8g Q3) Q13's configurable id scheme is reversed: ids stay as they are, not configurable, and pendant (anfs-9dfza) is dropped; the id grammar still has its one definition, the store engine's, given out by `dsm store show --json` (optic and sagebrush). The rest of Q13 (aliases Quire's, never reused) stands.

**Sources** (read 2026-12-28): river (anfs-wlhl8) and its research; trowel (anfs-l6q2n) and its
research, parts 1, 2 and 8; lamb (anfs-gbdqc), its log; cream (anfs-d9ylx), its diagrams and log;
silver (anfs-t11yo); optic (anfs-akuyt); venture (anfs-pfjaa), in full; concert (anfs-860hm), its
log; kernel f5fbac00: AGENTS.md "Layering" and "One tool keeps each kind",
`docs/architecture/own-wrap-plug.md`, `packages/dsm`, `packages/wim`, `packages/rsm`,
`containers/ui`; both glossaries.

## Log

### 2026-12-28

- state: draft → ready (claude-code): padlock (anfs-60e8g) Q18: every question answered, needs off, its follow-ups filed and chained
- padlock (anfs-60e8g) applied: Plan step 2 names the follow-ups as they now stand, the Quire chain in their `after:` (pendant and bluebell dropped, sagebrush split in three: bangle anfs-1vgw0, island anfs-l2a6f); step 3 optic after zinc; step 5 widened by padlock Q17; a Decided line for padlock Q3 reversing Q13's configurable ids; state ready (Q18).
- Filed its follow-ups in order (Plan step 2): hearth anfs-vpwr0, bluebell anfs-cjpp8, egret anfs-ucbxp, zinc anfs-o3ny7, pendant anfs-9dfza, walnut anfs-wzp7s, turnip anfs-s8q3a, sagebrush anfs-89xei, resin anfs-tzel4; optic after hearth, zinc its counterpart; dill told of turnip and sagebrush. The words: Quire, workflow, category in the consumers' glossary, store engine and the document layers in the developers'; the AGENTS.md block and docs/architecture/document-layers.md (kernel 96a2c208, job pasture-layers, ff-merged, removed). Cream's views v1 and v2 marked superseded. Alias duplicates funnel, sardine and tailor fixed (walnut's log). needs: person off: every question answered.
- Made the one item for Quire, the document types and the document layers (the person, 2026-12-28): venture (anfs-pfjaa) dropped and merged in (its decided rules section 6; its Q29, Q36, Q34 as Q7-Q9; its rounds, the items round next, section 7); Q3 decided and Q5 rewritten from the person's review, Q4 (quire data only) and Q6 (the overrides' file) asked, Q20 no new term, Q26 the store words (venture Q33 against the person's 'plain store'), Q27 the timing rule (Plan step 5). Q1-Q27 renumbered; title changed, file name kept. crag and shale now after this item; optic, elk and cream point here.
- The person (2026-12-28), in review, before answering the rest: Q3: Quire is its own package, with no dependencies (yet); wim is its own package and depends on dsm, also its own; the stack includes both quire and wim. Q5: Quire also defines the front matter and the valid values (tags and the like); the earlier item on it is venture's sub-store design (anfs-pfjaa: Q28, Q29, Q32, Q35, the items round's tag vocabulary), to be read into this item's questions. And: every refactor this item leads to measures its cost first, on main, and again after, so the before and after are compared.
- Filed for the person (2026-12-28: the task backends closed, the Quire idea kept, the design layered): Quire defined from river's (anfs-wlhl8) definition and trowel's (anfs-l6q2n) point 8; four layers (clients, tools, Quire, the store engine) and where dsm sits, dsmd left open; the rule for code with today's breaks cited from kernel f5fbac00 (dsm's loader parsing items' fields, docs.sh and glossary.sh, optic's readers, the ui's constants, wim's write.sh, the id grammar in 2 definitions and 13 copies of 3 shapes); the layers diagram replacing cream's v1 and v2; the words as questions (product, layer, consumer, format, model taken); Q1-20. optic (anfs-akuyt) retargeted after it; venture's (anfs-pfjaa) Blocked by line names it and optic. Nothing written to a glossary; no code.
