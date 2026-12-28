---
type: item
id: anfs-s38n0
title: "Quire, and what it means for dsm and wim: the layers from consumer to store"
kind: plan
state: draft
unit: dsm
needs: person
alias: [pasture]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T16:48:00+08:00"}
---

# Quire, and what it means for dsm and wim: the layers from consumer to store

The person, 2026-12-28: the task backends for Backlog.md and Jira are closed (river, anfs-wlhl8;
moon, anfs-1edxb; jasmine, anfs-z5jx6; spectrum, anfs-tm7x2: dropped after
[trowel (anfs-l6q2n)](anfs-l6q2n-evaluate-river-s-quire-contract-against.md)'s critical eval), but
the Quire idea stays, scoped to Quire and what it means for dsm and wim. The design overall is
informed by the investigation: the code we write assumes a layered architecture. The terms are
defined (here, as questions) and the diagram redone to show the layers between the client, the
command, the model and the store. A design and no code: the work is filed once the questions are
answered.

## Spec

### 1. What Quire is

Quire (a placeholder name: Q15) is **the meaning of the documents**: what an item is (its fields,
its relations to other items, its states and workflow, its aliases, its log, the questions asked on
it, its attachments) and how records relate to one another (references, attachments, questions on
any record, the `after:` graph across stores). It is abstracted both from the command that serves it
(wim) and from the store that keeps it (dsm's engine, git and Markdown): it says what a record means,
never where it is or how its bytes are written.

Its starting text is river's definition, field by field
([river, Plan section 1](anfs-wlhl8-wim-s-task-contract-capabilities.md#1-quire-s-definition)):
the core (id, title, kind, state with its category, body, version), the optional fields (alias,
unit, epic, after, refs, tags, priority, assignee, needs, created and closed, repos, objective,
issue, report, generated and verified, log, questions, attachments), what is derived and never
stored (blocked, depth, unblocks, progress from the trailers, backlinks), what is the store's and
not Quire's (path, sections, url, files, links_to), and the related records (units with their
decisions and catalogs; epics). The one change from river: an id's grammar is the store's (Q8);
Quire says only that an id is unique in its store, stable and never reused.

**Worth writing down on its own**, whether or not any other backend ever comes. Trowel's point 8
([research, part 8](anfs-l6q2n-evaluate-river-s-quire-contract-against.research.md#8-the-alternative-attack-7-and-quire-alone-attack-8)):
"Quire as a definition holds up, but it is small": the item's shape already exists as the RPC
result of `wim.item.show` (`sdk/schema/anfs.openrpc.json`) and the sdk's generated models, and its
rules are FORMAT.md 2.3-2.5 and 2.10. Written apart from the files it "pays off for the sdk, a later
remote backend, and the split river draws (meaning in wim, files in dsm)"; its risk is a second
spec beside FORMAT.md that drifts, so the schema is the one source and FORMAT.md becomes its
encoding (trowel Q4). Trowel's other findings bound what this item claims: no id pattern per store,
no contract, capabilities or extension (trowel Q5: they wait for a remote with a named user), and
no conformance suite until a second backend is real.

**Today Quire has no home.** Its meaning is spread over five places that each hold part of it:
FORMAT.md (the rules), wim's `package.yml` (the kinds' declarations: place, id, the alias rule),
wim's library (fields, workflow, the graph, validation), dsm's loader (a second parse of every
item's fields, the alias rule and what "active" means: section 3), the sdk's schema, and the ui
(the states and priorities as constants). Writing it down is also deciding which of those is the
source and which ask it.

### 2. The layers

Four layers, each calling only the one below it, never around it and never up:

1. **Clients** (Q16): the person and agents at the CLI, the anfs ui (its plugins, through the
   toolkit API), agm and anfsd. They know commands and their `--json`, nothing else: no file, no
   path, no field's meaning beyond what the command gives (a state's list comes from the command).
2. **Tools** (the commands): wim for items and units; dsm's own commands; rsm, vrm and cxm for
   their families; later the decisions' and terms' tools if cream's (anfs-d9ylx, kiv) answers make
   them. A tool parses a request, checks a grant, and calls the model.
3. **Quire, the model**: the meaning above. Its rules (a state's category, an alias released on
   close, a cycle in `after:` refused, a question's type and states) run here, once.
4. **The store engine** (Q17): dsm's record layer (`dsm record create|update|commit|resolve`, the
   kinds' declarations it reads, ids allocated and resolved, front matter and body as text, the
   index and search over text, atomic writes, commits with their trailers, migrate) over git and
   Markdown. It knows that a record has an id, a kind, a place and fields; it never knows what a
   field means.

**The line between the model and the store** is meaning against encoding (Q5): Quire says what an
item's `state` is and which values close it; the store says it is a front-matter key in
the item's file under `items/` (named by its id and slug), that a Q&A sidecar sits beside its
record (named by its id, `.qa.yml`), that an attachment's name
starts with its record's id and a dot. A field's meaning never sits in the store engine; a path, a
file name or a front-matter key order never sits above it.

**Where dsm sits.** dsm is more than one thing today, and the layers say which:

- **dsm's commands**, in the tools layer: across the families (`dsm show`, `list`, `search`,
  `ask`, `validate` over the whole store, the register's `dsm notice`) and the tool of the plain
  document types no family tool keeps (`dsm doc`: guides, standards, research, reviews, notes).
  Across the families, dsm is a client of the family tools: it reaches an item through wim's
  commands, never by its own parse of the item's file (optic, anfs-akuyt, is that move).
- **dsm's store engine**, in the store layer, under Quire: what `dsm record` already is to wim
  (`kernel/packages/dsm/README.md`: "The store layer a tool writes its records through"). wim calls
  it through its commands (`wim.sh:3-5`: "read with dsm record list and written with dsm record
  create, update and commit"), which is the layering working.
- Whether these stay one package or split (the commands one tool, the engine another, or a
  library) is Q6's follow-up, not settled here.
- **dsmd** stays an open idea (cream's log, 2026-12-28: dsm the generic API, dsmd a service
  managing access to the stores whichever tool's they are). Nothing here designs it. The layers
  keep it possible: if the store engine sits behind one write boundary (river Q17, trowel Q8's own
  small task), a service can take that boundary over later without a tool above noticing (Q7).

**How this relates to the package layering.** kernel AGENTS.md's "Layering" is a different axis:
which package may depend on or name which (the layer marks `core`, `agents`, `common` and the
extensions' marks, checked by `ppm validate`; core never names stack or a harness, checked by
`tests/layering.sh`). That is a dependency rule between packages, fixed when a package is written.
These layers are a call rule inside the document store at run time: dsm and wim are both marked
`agents`, and the clients, tools, model and store engine all sit inside that one mark. Neither
implies the other; both hold (Q12). The nearest existing rule is "One tool keeps each kind" (kernel
AGENTS.md): every other tool goes through a kind's tool, never its files. That rule stops a client
or a sibling tool reading wim's files; it cannot see the store engine interpreting them, because
dsm keeps those files by declaration (`store: dsm` in wim's `package.yml`) and so passes
`tests/ownership.sh`. These layers add what it lacks: the keeper of the bytes is not the keeper of
the meaning. And against own, wrap, plug (silver, anfs-t11yo; `kernel/docs/architecture/own-wrap-plug.md`):
Quire is owned; the store engine is owned and meets editors by protocol (git and Markdown); if a
task backend were ever reopened it would plug beneath Quire, a second store under the same model,
which is why the model sits above the store and not inside it.

### 3. The rule for code

**New code assumes the layers now** (Q4): a client calls a tool's command; a tool calls the model;
the model calls the store engine; nothing reaches past the layer below, and nothing below learns
what is above. What breaks it today, from the code (kernel f5fbac00; `rg -L` from the space's root
into `kernel/packages/dsm`, `wim` and the ui):

**The store engine holding the model** (the biggest: it sits under every dsm command):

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
| `wim/ui/lib/wim_ui.rb:12-13`, `filters.rb:21`, `views/items.rb:262`, `:292`, `plugin.rb:193` | a client holding the model: the states and priorities as constants, so a store's own workflow (venture Q29) would not reach the ui |
| `wim_ui.rb:19` (`ITEM_FILE`) | a client holding the store's encoding: an item's file name |

**The model writing the encoding** (the other direction): `wim/lib/wim/write.sh:6-17` builds an
item's front matter and `## Log` as text, in its own key order, and hands the whole file to `dsm
record update --from -` (river: "the copy of dsm's front-matter writer in wim's `write.sh`"). Quire
deciding the value is right; wim deciding the bytes is the store's job done above it.

**The id grammar** (thought to be in two places: two definitions, and thirteen copies in three
shapes):

| Shape | Where |
|---|---|
| prefix of 1-12, a dash, 4-8 of base 36 | the two definitions, `dsm/lib/dsm/format/format.sh:21-22` (`FMT_ID_RE`, `FMT_ID_PAT`) and `wim/lib/wim/wim.sh:26-27` (`WM_ID_RE`, `WM_ID_PAT`); copies in `dsm/bin/dsm:612` (`CLI_GIT_RECORD_MATCH`), `dsm/lib/dsm/stores.sh:393` (the prefix), `wim/lib/wim/lint.sh:363`, `rsm/lib/rsm/report.sh:628`, `:630`, `rsm/lib/rsm/facts.sh:252`, `containers/ui/views/events.rb:502` (4-8, any prefix length) |
| any prefix, a dash, any length | `format/refs.sh:28`, `:61` |
| any prefix, a dash, 4 or more | `format/migrate.sh:160`, `wim/ui/lib/wim_ui.rb:15` (`ID_PATTERN`, the routes' matcher), `dsm/ui/lib/dsm_ui.rb:14`, `wim/ui/lib/paths.rb:47`, `dsm/ui/lib/docs.rb:48` |

The ui accepts ids the store would never allocate, and refs.sh resolves tokens the loader would
never read as ids. Under the layers the grammar is the store engine's (it allocates and resolves
ids for every record kind), given out once through its command, and every layer above asks (Q8).

**What this does not do**: rename or move any code. Each break above is moved by its own item: the
readers by optic; the families' content by cream's decisions and terms tools if they are answered
(kiv now); the grammar, the loader's second parse and the ui's constants as follow-ups of Q8-Q11.

### 4. The diagram

The layers, replacing cream's layered views v1 and v2 for this purpose (cream keeps its families
table, on hold). Solid arrows are calls, each one layer down; the dashed ones are what the code does
today around them (section 3).

```mermaid
flowchart TB
  classDef client fill:#eef2f7,stroke:#5a6b85,color:#111
  classDef tool fill:#dfe9f7,stroke:#3b6db3,color:#111
  classDef model fill:#e3f3e1,stroke:#3d8b3d,color:#111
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
  subgraph L3["3. Quire: the model, what records mean"]
    direction LR
    qi["items: fields, states and workflow, aliases, after, log"]
    qr["how records relate: refs, attachments, questions on any record"]
    qo["other families' models, later"]
  end
  subgraph L4["4. The store engine: dsm record, the index, git"]
    eng["records by their kinds' declarations: place, id and its grammar, front matter as text, the index, atomic writes, commits with trailers, migrate"]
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
  class qi,qr model
  class qo later
  class eng store
```

### 5. The terms

Questions for a domain-modeling session (Q15-Q20), nothing written to a glossary. The words already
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
  Jira), which by Q5 is the store's side.
- **model**: unclaimed as a term, but the consumers' `agent` is "an AI model working in a harness":
  a bare "model" in anfs's docs reads as the AI's.
- **schema**: avoided in the consumers' glossary (under `document type`: "JSON Schema's word").
- **store**: the bare word is avoided in the consumers' glossary (under `document store`).
- **family**, **family tool**: cream Q14 already sends them to the session; not asked again here.

## Plan

1. The person answers Q1-Q20 (Q15-Q20 in a domain-modeling session; the grilling skill for the
   round).
2. Then filed, each its own item (none filed yet): Quire 1 written as the item model, the JSON
   Schema the one source and FORMAT.md 2.3-2.5 and 2.10 its encoding (trowel Q4, river Q1-Q3); the
   store engine's write boundary (river Q17, trowel Q8: its own small task); the id grammar given out
   by the store engine and its copies removed (Q8); the ui's constants from wim's commands (Q9);
   the store-side ratchet (Q11); the AGENTS.md block (Q12), with the settled words; the store
   engine writing front matter from values (Q13).
3. optic (anfs-akuyt) after this item: dsm's readers moved onto wim's commands, the first break
   closed.
4. venture's (anfs-pfjaa) items round after this item and optic.

**Needs the person:** Q1-Q20 below (`y all` takes every Rec; Q15-Q20 go to the session as
proposed).

Quire

1. Quire is the model of the documents: their meaning (an item's fields, relations, states and
   workflow; how records relate: refs, attachments, questions), abstracted from the commands and
   from the store, and written down whether or not another backend ever comes (trowel Q4). Rec: yes.
2. Its scope is every family's model, items written first (Quire 1 is river's definition, the id's
   grammar moved to the store); the other families' models come with their tools (cream, kiv), one
   vertical at a time. Rec: yes.
3. Quire lives as a specification and a JSON Schema in wim's package (river Q1's `QUIRE.md`), the
   sdk's types from it, its rules run by wim; others reach items through wim's commands. Against: a
   library package of its own that wim and dsm both load ("One tool keeps each kind" forbids
   another tool's library). Rec: the specification in wim's package.

The layers

4. Four layers, clients, tools, Quire, the store engine, each calling only the one below, never
   around and never up; new code assumes them now. Rec: yes.
5. The line between Quire and the store is meaning against encoding: what a field means is
   Quire's, where a record is and how its bytes are written (paths, front matter, sidecars, an
   attachment's name, a key's order) the store's. Rec: yes.
6. dsm is two things: its commands in the tools layer (across the families, a client of each
   family's tool; and the plain document types' tool), and the store engine under Quire (`dsm
   record`, the index, git); whether they split into two packages is decided at the first item that
   needs it, not now. Rec: yes.
7. dsmd stays an idea, not designed: the store engine goes behind one write boundary (river Q17,
   trowel Q8), so a service could take it over later with nothing above changed. Rec: yes.

The rule for code

8. The id grammar has one definition, the store engine's (it allocates and resolves every record
   kind's ids), given out through its command (`dsm store show --json`); every other layer, the
   ui's routes and rsm included, asks it; Quire says only unique, stable, never reused. Rec: yes.
9. A client holds no part of the model: the ui's states, priorities and file pattern come from
   wim's commands (a store's own workflow, venture Q29, then reaches it unchanged). Rec: yes.
10. Today's breaks (section 3) are debts, each moved by its item (optic for the readers, cream's
    tools for the families' content, Q8 and Q9's follow-ups) or at the next touch (silver Q9), never
    copied as a pattern. Rec: yes.
11. A ratchet holds the store side, as `tests/ownership.sh` does: dsm's store engine naming a field
    or a place of a kind another tool declares fails, the known debts listed with their item.
    Rec: yes.
12. These layers and the package layering (layer marks; core never names stack) are two rules on
    two axes; kernel AGENTS.md gets a block for this one beside "One tool keeps each kind", and
    `docs/architecture/` the diagram, once the words are settled. Rec: yes.
13. The model's writes go to the store as values, not text: wim hands dsm the fields and body it
    changed, and the store engine writes the front matter (`write.sh`'s copy of the writer goes).
    Rec: yes.
14. This item's diagram replaces cream's layered views v1 and v2 for the layers; cream keeps its
    families table, on hold. Rec: yes.

The words (to domain-modeling; nothing settled here)

15. Quire's kind of thing: a) "product" (collides with the products layer, RWS and LGAT); b)
    "model", bare (reads as the AI's); c) "format" (taken: FORMAT.md's rules; and the encoding is
    the store's); d) "schema" (avoided); e) **document model**, always scoped, never bare, as
    "backend" is (silver Q18), with Quire its brand. Rec: e.
16. The first layer: **client** (the toolkit API's word already), not "consumer" (the bus's
    consumer; the consumers' glossary). Rec: client.
17. The fourth layer: **store engine** (dsm's record layer, the index, git), not "store layer"
    (layer is taken) nor the bare "store" (avoided). Rec: store engine.
18. The second layer: **tool** (the consumers' glossary's "a command a package puts on your
    path"), not "command" (one verb of a tool) nor "family tool" (cream Q14's, for a tool of a
    family). Rec: tool.
19. The four together: **the document layers**, always scoped, the bare "layer" staying the
    consumers' term (merged copies) and the package layering keeping its layer marks. Rec: yes.
20. The glossaries: Quire and document model the consumers' (a person meets them in the docs and
    the ui); store engine and the document layers the developers'; client and tool already
    consumers' terms (tool) or the toolkit API's (client), changed only if Q16 or Q18 reword them.
    Rec: yes.

**Sources** (read 2026-12-28): river (anfs-wlhl8) and its research; trowel (anfs-l6q2n) and its
research, parts 1, 2 and 8; lamb (anfs-gbdqc), its log; cream (anfs-d9ylx), its diagrams and log;
silver (anfs-t11yo); optic (anfs-akuyt); kernel f5fbac00: AGENTS.md "Layering" and "One tool keeps
each kind", `docs/architecture/own-wrap-plug.md`, `packages/dsm`, `packages/wim`, `packages/rsm`,
`containers/ui`; both glossaries.

## Log

### 2026-12-28

- The person (2026-12-28), in review, before answering the rest: Q3: Quire is its own package, with no dependencies (yet); wim is its own package and depends on dsm, also its own; the stack includes both quire and wim. Q5: Quire also defines the front matter and the valid values (tags and the like); the earlier item on it is venture's sub-store design (anfs-pfjaa: Q28, Q29, Q32, Q35, the items round's tag vocabulary), to be read into this item's questions. And: every refactor this item leads to measures its cost first, on main, and again after, so the before and after are compared.
- Filed for the person (2026-12-28: the task backends closed, the Quire idea kept, the design layered): Quire defined from river's (anfs-wlhl8) definition and trowel's (anfs-l6q2n) point 8; four layers (clients, tools, Quire, the store engine) and where dsm sits, dsmd left open; the rule for code with today's breaks cited from kernel f5fbac00 (dsm's loader parsing items' fields, docs.sh and glossary.sh, optic's readers, the ui's constants, wim's write.sh, the id grammar in 2 definitions and 13 copies of 3 shapes); the layers diagram replacing cream's v1 and v2; the words as questions (product, layer, consumer, format, model taken); Q1-20. optic (anfs-akuyt) retargeted after it; venture's (anfs-pfjaa) Blocked by line names it and optic. Nothing written to a glossary; no code.
