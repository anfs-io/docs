---
type: item
id: 1z8u88k7lm
title: "Schemas in dsm, wim folded in, the old name dropped: the build after spigot"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: beret
created_at: "2027-01-02T10:46:28+08:00"
generated: {by: claude, at: "2027-01-02T10:46:28+08:00"}
---

# Schemas in dsm, wim folded in, the old name dropped: the build after spigot

Starts once spigot (43zj1tmiuo) is merged and the person has reviewed this spec. Stage 1 is
being built in job `beret-schemas`. Stages 2-4 are the demo's path (reports written by skills,
run by routines); stages 5-11 follow it.

## Decided

1. A schema is a catalog resource kind, dsm's; the core (record, item, document) is in the
   kernel source's `schemas/`; a schema is found by its address `<org>/<name>`, its `$id`
   (caddy zn8kdngoc6 Q18, Q20, Q24).
2. A schema is a directory `schemas/<name>/` of two files: `schema.yml`, the manifest (the head;
   the behaviours: kinds, states, categories, capabilities), and `schema.json`, plain JSON Schema
   (sage ndtesnoyxz Q7; replaces caddy Q20's `<name>.schema.yml`).
3. What a schema builds on is named twice: `$ref` to its `$id` in `schema.json` (caddy Q18) and
   `depends:` in the manifest (sage Q2, Q7; this amends caddy Q18's "no dependency field of our
   own").
4. dsm manages schemas: `dsm schema list|show|new|validate|resolve` (caddy Q24); `install` is
   replaced by `add|remove` into `store.yml` (sage Q11).
5. A store names its schemas in `store.yml` `schemas:` (the core never listed), by command only,
   committed; nothing is linked, copied or recorded outside the store; dsm finds each in the
   catalog, follows `depends`, keeps path and content hash in the index, refuses a record whose
   kind is not in them; `remove` refuses while records of the kind remain (sage Q11; reverses
   caddy Q10).
6. A schema is a definition (read in place), not an installable (sage Q1 note, Q11).
7. What writes a record names its schema, and that is almost always a skill, not the tool that
   runs it: a skill's `skill.yml` `schemas:`; a space gets schemas through what it installs (a
   skill in its `psm.skills`, or one a routine in its `routines:` runs), `dsm schema add` adding
   them to the space's store, removing the skill removing nothing. A tool's `package.yml`
   `meta.schemas:` is only for a tool whose own code writes records of a fixed kind (vrm's
   releases), joined when the space turns the tool on (beret Q8; sage Q11; covers caddy Q27).
8. The report schema is the pattern: kernel `schemas/report/` (`anfs/report`), built on
   `anfs/document`, named by the report skills that write it (beret Q8; swallow anfs-9h15d Q5);
   release (vrm's, Decided 31), context (the context keeper's skill), adr and unit (beret Q5)
   leave the core document schema the same way (caddy Q21).
9. Behaviour is capabilities per kind, implemented once in the store engine for items and
   documents: workflow, log, sections, rollup, progress (done refused while commits naming it are
   unmerged); a document's lifecycle becomes its workflow; a new kind needs no code (caddy Q12).
10. wim folds into dsm: `dsm item create|list|show|update|close`, `dsm document
    create|list|show|update`, `--kind`; what can start, the blocked-by graph, rollup, progress, a
    unit's parts, lint and stats are capabilities; wim's ui plugin and skill become dsm's; the
    `wim` command goes, no second name; vrm, hrm, fleet and every skill read and write only
    through dsm's commands (caddy Q25; reverses anfs-rp3dk and core AGENTS.md "One tool keeps each
    kind"; rsm and cxm retire, Decided 29).
11. Two families over two cores (resource: catalog and ppm; record: dsm), dsm's code split into
    libraries by concern; a concepts page and the developers' glossary say so (caddy Q26).
12. The categories: installable, runnable, artifact, deployable, definition, bundle; schemas,
    routines and release definitions are definitions (sage Q1; swallow Q3, Q9).
13. One dependency word, `depends:`; `skill.yml` `requires:` becomes `depends:`; runnables keep
    `depends_on` (sage Q2, option a; its place `container.yml`, sage Q15).
14. Scope is `user` or `space` (organisation reserved; no `store`); `ANFS_SCOPE` becomes
    `ANFS_LIST_SCOPE` (sage Q3).
15. Every installable's manifest has one head (name, version semver, description, depends,
    scope, tags), read by one function in `manifest.sh` against one head schema (sage Q7, Q14);
    the file it is read from is the kinds register's manifest column, the anfs manifest of every
    kind (`container.yml` for a container), the file that marks a resource's directory a column of
    its own (sage Q15, Q16).
16. One resolver (`anfs_resolve`), installs and records through `resource.sh` and `record.sh`,
    one claim label `dep:<kind>:<address>` (sage Q5).
17. The old name is dropped: the word is schema; the glossaries replace its entry with schema and
    list it in Avoid and Old names (caddy Q24, 23efxyxdk3).
18. From spigot, the starting point: `store.yml` at the store's root holds its id and every
    setting (spigot Q8); every record in `records/<id>-<slug>.md`, its type and kind in its front
    matter (Q8, Q9); the index built from the schemas, every field declared, `x-` keys kept (Q13);
    `wsm repo create` writes no `.anfs/id` (Q3). From judge anfs-836z7: `dsm store create`
    (Q3, Q7, Q8: directory `store`, remote `store-<id>`), `wsm section set` writes the `dsm:`
    block (Q5).
19. A kind's store declaration (its place, id rule, alias fields, link fields, roles) is in its
    schema's `schema.yml` (`store:`), beside its behaviours; after the fold no package declares a
    record kind (beret Q1).
20. `store.yml` `schemas:` is a map, each schema with what the store declares over it (states,
    moves, tags, defaults, `validates:`); there is no `model:` key. The `x-<old name>-*` keys
    become `x-anfs-*`, the kinds register's old-name key `schema:` (beret Q2 a).
21. unit (with its parts feature and decision) leaves the core: the core is record, item and
    document; `anfs/unit` is a kernel schema built on document, added by `dsm store create` to a
    new store's `schemas:` by default (beret Q5).
22. The schema is the migration (`db/schema.rb`; crag Q15): it fixes a kind's fields and tables.
    A store's additions are values, never fields; a store that wants a field the schema lacks makes
    a schema of its own that depends on it (`roteoh/daily-report` on `anfs/daily-report`). The rule
    is written in the dsm skill, not only in memory (beret Q13).
23. Every file in a store is one of four, and `dsm validate` fails on anything else: (1) a record,
    front matter and a schema (README and GLOSSARY included: `anfs/readme`, `anfs/glossary`, each
    kept current by a skill); (2) an attachment, beside its record in `records/`, allowed by the
    record's schema; (3) generated, written by a tool from records, a `generated:` key in its front matter naming
    the tool, checked current (`index.md`, `BACKLOG.md`, `ROADMAP.md`: the roadmap a view of epics
    and milestones); (4) dsm's own, a fixed list (`store.yml`, `commits-map.tsv`, `AGENTS.md`'s
    pointer). Today's loose files are sorted into these in the next format migration, tested on
    copies; cnfs's `experts/` become `cnfs/expert-kit` and `cnfs/engagement` records with
    attachments, their schemas in cnfs's source (beret Q9).
24. The sdk's models are built at load from the store's resolved schemas, asked of dsm through the
    gateway (anfsd's, or dsm's RPC), never generated into gem files; a generated copy exists only
    to read (`bin/models-dump`); a schema may ship `ruby/<kind>.rb` (domain methods, never
    storage), loaded when the schema is in the store (beret Q6).
25. One class per schema, shared by every store that has it, named by the schema's source and
    name, `<Source>::<Schema>` (anfs's `schemas/xyz` is `Anfs::Xyz`, cnfs's `schemas/abc`
    `Cnfs::Abc`; no `Records` module); an app aliases what it uses. The classes follow the
    index's tables as delegated types (Record by type to Item and Document, Document by kind to
    Report, Adr, Unit, Proposal; a shared id; the parent's fields delegated; a kind with no fields
    of its own has no class); a store's values (states, moves, tags, defaults, `validates:`) are
    read at run time from the record's store; a record is found through its store
    (`store.items`, `Item.in(store)`); classes cached once per schema version, a store's values
    once per store (beret Q13; replaces withdrawn Q10, Q12).
26. A kind's pages in the ui: every kind gets dsm's generic list and show pages from its schema
    alone, no Ruby (columns and facets from its fields; `schema.yml` `ui:` display hints as
    data); a custom layout is a package's ui plugin (`packages/<name>/ui/plugin.rb`, `meta.ui.plugin`)
    claiming the kind with a Plugin DSL call (`record_view '<address>'`, `record_list`), shown only
    in a space whose store has the schema (beret Q11 a).
27. A routine is a catalog definition, `routines/<name>/routine.yml` in a source, one copy, never
    linked or copied: triggers and steps, as a GitHub Actions workflow: `on:` (any of `schedule:`,
    `event:` a type the bus carries, routed like agm's routes, `manual: true`) and `steps:` in
    order, each `run:` (a command), `skill:` (the agent step, headless, in the space) or
    `approval:` (the person's go, anfsd's approvals); a step's output is what later steps read;
    its inputs, audience, default schedule and limits (timeout, budget). A space runs one by
    naming it in `space.yml` `routines:` with what it changes (schedule, audience, narrowing); a
    roll-up is one routine named by several spaces (swallow Q3, Q6).
28. Routines are agm's: `agm routine list|show|validate|run <name> [--space]`; anfsd's clock (one
    a host) checks what is due across every space's `routines:` and emits `routine.due`; agm's
    dispatch starts the run in the space, the run recorded by agm with its steps' outcomes, its
    output written through dsm and published to its audience. No new tool (swallow Q4).
29. rsm and cxm retire as tools: their writing becomes skills (weekly-summary, digest, rollup,
    release-notes; the context keeper's), run by routines; their deterministic parts (rsm's facts
    and reconcile, its trace and internals checks; cxm's gather) become commands those routines
    name, kept with their tests, in dsm where they are record queries and in a small library where
    they are checks. The report-definitions resource kind and `space.yml`'s `rsm:` block go;
    anfsd's package `meta.schedule` (anfs-qn379) stays for plain commands (swallow Q5).
30. On more than one host (fleet), a space's routines run on its home host only (where its
    coordinator is), claimed through the bus's KV so a host away hands them over; until fleet the
    one host runs all (swallow Q2).
31. vrm stays the tool that manages releases (cut, gate, freeze, record: its own lifecycle, not a
    routine). The release record's schema is `anfs/release`, built on `anfs/document`, in the
    kernel's `schemas/`, named in vrm's `meta.schemas:`; its fields are the index's columns: the
    release's name, its version, its window (from, to), its parts (each part, repo, tag, commit),
    the gate's outcome (passed, blocking and minor counts), the items it holds (`item_ids`, a child
    table), `frozen_at`, `recorded_at`, tags. A store has it when its space turns vrm on
    (technical's does, marketing's does not); a routine may call vrm's commands, a release needs
    none (swallow Q8).
32. The record of one release is a release; the catalog resource `releases/<name>/release.yml`
    (the parts a product releases, its notes and gate settings) is a release definition (`vrm
    release definition list`), as report definitions were (swallow Q9 a).
33. Every resource kind takes `tags:` in the shared head (Decided 15), one grammar (the records':
    lowercase words, `/` for a namespace), read by one function; every tool's list takes `--tag`
    (any of, a comma list), `anfs catalog list --tag` every kind's; `package.yml`'s
    `categories:` is renamed `tags:`, categories then meaning a workflow state's only; a
    container's tags are in `container.yml` (sage Q14, amended by Q15).

## Spec

Paths are the kernel's (`~/.local/share/anfs/sources/anfs/kernel`) unless named.

### Schemas

- When a source has `schemas/<name>/schema.yml`, `anfs catalog list schema` shall list it, its
  address `<org>/<name>`; the kinds register shall have `schemas` (class resource, noun schema,
  tool dsm, manifest `schema.yml`), declared in `packages/dsm/package.yml` `meta.kinds`.
- The kernel shall ship `schemas/record`, `schemas/item` (kinds plan, bug, idea, task, epic),
  `schemas/document` (the plain kinds: glossary, standard, guide, note, research, review,
  findings, roadmap, deliverable, log, transcript), and `schemas/unit` (unit, feature, decision:
  Decided 21), `schemas/report`, `schemas/release`, `schemas/context`, `schemas/adr`, each built
  on `anfs/document`; their content is today's `packages/quire/home/.local/share/anfs/tools/quire/{item,document}.yml`
  and `{item,document}.schema.yml`, split by kind, each file pair merged into one directory.
- `schema.yml` shall hold the head (name, the directory's, checked; version, semver: today's
  integer 1 becomes 1.0.0; description; depends), the behaviours (kinds, default_kind, states,
  categories, capabilities, tags) and `store:`, its kinds' store declarations (Decided 19);
  `schema.json` shall hold the fields alone, `$id` its address, what it builds on as
  `allOf: [{$ref: <address>}]`.
- When `dsm schema list [--store <store>]` runs, dsm shall list every schema of the catalog
  (`SCHEMA SOURCE VERSION KINDS`), or with `--store` the store's: the core and its `schemas:`,
  resolved, each marked ok or missing.
- When `dsm schema show <address> [--store <store>] [--json]` runs, dsm shall print the schema,
  its fields merged down its `$ref` chain, and with `--store` as that store applies it (its
  declarations over it, below). It replaces `quire show` and `wim type show`.
- When `dsm schema resolve <address>...` runs, dsm shall print the closure in dependency order
  through `anfs_resolve` (`distro/lib/anfs/resolve.sh:433`), a cycle refused, and for a schema
  not found say which source has it (`anfs source ls`) or that none does.
- When `dsm schema new <name> --source <org>/<label> [--on <address>]` runs, dsm shall write
  `schemas/<name>/schema.yml` and `schema.json` in that source (default `--on anfs/document`),
  `depends:` and `$ref` agreeing, and print the next step; it never picks a source itself.
- When `dsm schema validate [<address>|<dir>]` runs, dsm shall check the head against the head
  schema, that `schema.json` parses and is read by `distro/lib/anfs/schema.sh`, that every kind
  belongs to one schema of the store's resolved set (two schemas declaring one kind: an error),
  and the rules of Open 1 and 2 once the person settles them.
- When `dsm schema add <store> <address>` runs, dsm shall resolve it, refuse a missing one
  (naming the source that has it), add it to `store.yml` `schemas:` (sorted, comments kept) and
  commit that file alone, `Dsm-Item:` when given; adding one already there is a no-op, said.
- When `dsm schema remove <store> <address>` runs and records of its kinds remain, dsm shall
  refuse, naming them (the first ten and the count); else remove it and commit.
- When a record is written (`dsm item create`, `dsm document create`, `update`) and its kind is
  in no schema of the store's resolved set, dsm shall refuse, naming the kind and `dsm schema
  add`. A record already there of such a kind stays, indexed as a record, and `dsm validate`
  warns (a fail from format 6: Decided 23, stage 7).
- When the index is built (spigot's, `packages/dsm/home/.local/lib/anfs/tools/dsm/index/index.sh`),
  dsm shall build its tables from the store's resolved set and keep each schema's path and content
  hash; a changed hash rebuilds the tables that schema shapes, and no other.
- When a store's directory is cloned on another host, the same `store.yml` shall give the same
  schemas: nothing outside the store is read but the catalog.
- A store's own additions (spigot's `quire.yml`, `QUIRE.md` "A store's model") shall be read from
  `store.yml` `schemas:`, under the schema each changes (`anfs/item: {states: [...], moves:
  {...}}`; Decided 20): values, never fields (Decided 22); a `quire.yml` left in a store is a
  `dsm validate` error naming `dsm migrate --to 5`.
- `dsm store create` (judge Q3, Q7, Q8), if spigot has not built it: writes `store.yml` (id,
  prefix, format 5, `schemas: {anfs/unit: {}}`), `GLOSSARY.md` and `index.md`, commits them, and
  writes the space's `dsm:` block through `wsm section set`; `--schemas a,b` adds schemas in the
  same commit.
- The dsm skill (`skills/dsm/SKILL.md`) shall say Decided 22's rule: the schema is the migration,
  a store changes its declarations only, a new field is a new schema.

### Capabilities

- The engine shall implement each capability once, in
  `packages/dsm/home/.local/lib/anfs/tools/dsm/capabilities/<name>.sh`, for any kind whose
  schema names it, with no kind's name in the code: workflow, log, sections, rollup, progress,
  graph (blocked-by and what can start), and the document ones today's schema has (generated,
  attached, frozen, index, part, raw).
- workflow: when a record's state moves, dsm shall allow only the moves its schema gives (and the
  store's declarations over it), set `closed_at` on entering a done or dropped category, and write
  a log line. A document's lifecycle (today's `lifecycles:` in the document data: adr proposed to
  accepted, a unit's states) shall be its workflow, each value in a category; dsm's separate
  lifecycle code (`format/docs.sh`, `anfs_quire_lifecycle` at 1216) goes.
- log: `dsm item log create <id> "<line>" [--more <file>]` writes the `## Log` line or the
  `.log.md`, one commit with `Dsm-Item:`.
- sections: when a record's kind changes to one whose schema gives sections, dsm shall add the
  missing headings with their placeholders before `## Log` (a plan: Spec, Plan, Tasks).
- rollup: a record of a rollup kind (epic) shall be done when every record under it is done or
  dropped, its progress n/m, never written.
- progress: dsm shall read progress from the `Dsm-Item:` trailers of the tree's commits; `dsm item
  update <id> state=done` shall refuse while commits naming it are unmerged (caddy Q12), and warn
  when none names it.
- graph: `dsm item list --unblocked` shall list what can start; `dsm item graph [<id>]` the
  blocked-by graph; a cycle is a `dsm validate` error.
- When a schema names a capability the engine does not have, `dsm schema validate` shall fail,
  naming it.

### The dsm command family

- dsm's record commands shall be by type: `dsm item create|list|show|update|close|log|graph|stats`
  and `dsm document create|list|show|update|render`, `--kind` and the fields the schema
  declares; `dsm show`, `dsm list`, `dsm search`, `dsm ask`, `dsm validate`, `dsm git`, `dsm
  count` stay. `dsm doc` becomes `dsm document` (no second name).
- Each wim command shall have its dsm form, and the `wim` command, package and tests go:
  `wim list` to `dsm item list` (`--unit --state --kind --needs --unblocked --up --at`), `wim
  list --kind unit|feature|decision` to `dsm document list --kind ...`, `wim show` to `dsm show`,
  `wim create` to `dsm item create`, `wim update|set` to `dsm item update`, `wim log` to `dsm item
  log`, `wim graph` to `dsm item graph`, `wim stats` to `dsm item stats`, `wim count` into `dsm
  count` (WAITING beside QUESTIONS NOTICES), `wim type` to `dsm schema show --store`, `wim
  render` to `dsm document render`, `wim validate` into `dsm validate`, `wim migrate` into `dsm
  migrate`.
- wim's RPC methods (`wim.item.list|show|create|update`, `wim.graph.show`, `wim.git.*`,
  `wim.config.validate`) shall be `dsm.item.*`, `dsm.item.graph`, `dsm.git.*`; dsmd's `served_by`
  (`packages/dsm/package.yml`) and anfsd's forwarding follow.
- wim's ui plugin (`packages/wim/ui/`) shall move into dsm's (`packages/dsm/ui/`), its pages
  and URLs unchanged, calling only `dsm.*` methods; its tests move with it.
- wim's skill (`skills/wim/`, its `references/method.md`) shall fold into `skills/dsm/`; every
  skill and doc naming a wim command (kernel `skills/{orient,agm,anfs,anfs-tool,anfs-ui-page,
  wsm-spaces}` and the report skills, extensions' `skills/project-eval`, `docs/guides`,
  `AGENTS.md`) shall name the dsm command.
- wim's record-kind declarations (`packages/wim/package.yml` `meta.kinds`: items, units and their
  state kinds) move into the schemas' `store:` (Decided 19), `meta.kinds` keeping resource and
  state kinds only; `dsm.view` (`views.sql`) shall be dsm's; the commit check's trailer stays
  `Dsm-Item:`.

### Reports as skills

- The kernel shall ship four skills, `skills/{weekly-summary,digest,release-notes,rollup}/`, each
  from `report-definitions/<name>/report.md`: its reader, sections and voice in `SKILL.md`; its
  settings (`reads:` `space` or `subspaces`, `checks:`, `since:`, `appendix:`) in `skill.yml`, with
  `schemas: [anfs/report]` and a `description` the psm catalog shows.
- When a report skill runs (a routine's `skill:` step, or by hand in a session), it shall read the
  facts a `run:` step before it gave (Open 3's commands), write one record of kind report through
  dsm (`dsm doc create --kind report`, `dsm document create` from stage 5) with the fields
  `anfs/report` declares (window, counts, findings, scores, entry), and never a store's files.
- release-notes writes a report; given a release (`--input release=<name> <version>`), its window
  and items are the release record's (`anfs/release`'s window and `item_ids`, read through dsm).
- When a skill whose `skill.yml` names `schemas:` is installed into a space (`psm.skills`, `wsm
  apply`), psm shall run `dsm schema add <the space's store> <address>` for each not yet there;
  removing it removes nothing from `store.yml` (Decided 7). `packages/psm/skill.schema.yml` takes
  `schemas:` (closed today: `additionalProperties: false` at line 34).
- The report facts and checks shall be commands of their own (Decided 29), each with rsm's tests:
  rsm's facts (`rsm fact list`, `rsm activity show`: `facts.sh`) and reconcile (its findings:
  claim, silent, ...) as dsm record queries, rsm's checks (trace, internals, percent) in a small
  library with a command, each taking a written report's path and exiting non-zero on a finding.
  Their names and homes: Open 3.

### Routines

- `routines` shall be a resource kind of the kinds register (class definition, noun routine,
  tool agm, manifest `routine.yml`), declared in `packages/agm/package.yml` `meta.kinds`;
  `anfs catalog list routine` lists each `routines/<name>/` of a source, address `<org>/<name>`.
- `routine.yml` shall hold the head (Decided 15, its `tags:` too) and `on:` (`schedule:`,
  `event:`, `manual: true`), `steps:` (each one of `run:` argv, `skill:` address with its inputs,
  `approval:` a prompt; an `id:` so later steps read its output), `inputs:`, `audience:`,
  `limits:` (timeout, budget); `agm routine validate [<address>|<dir>]` checks it against
  `packages/agm/routine.schema.yml`, every `skill:` resolving and every `run:` command on PATH.
- A space's `space.yml` `routines:` (agm's section schema) shall name routines by address, each
  with what the space changes (`schedule:`, `audience:`, `inputs:`); written with `wsm section
  set`, never by hand; a skill a named routine runs joins the space's skills for its schemas
  (Decided 7).
- `agm routine list [--space <space>|-a] [--tag]` (`ROUTINE SPACE ON LAST NEXT`), `agm routine
  show <name> [--space]` (its definition merged with the space's changes, its last runs), `agm
  routine run <name> [--space] [--input k=v]`: one run, steps in order, a failed `run:` stopping
  it, an `approval:` waiting on the person (anfsd's approvals, `agm message`), the run recorded by
  agm (its id, each step's outcome, its output's record id).
- anfsd's clock (anfs-qn379's schedule runner) shall check every installed space's `routines:`
  and emit `routine.due {space, routine}`; agm's dispatch routes it to `agm routine run` in the
  space (an event trigger routed as agm's routes). A space's routines run on its home host, the
  host of its coordinator, the claim a key in the bus's KV (`routine.<space>.<name>`, the home
  host's, taken over when its holder is away past a lease) (Decided 30); with one host it is
  always that host's. Dispatch is paused today: a routine starts no agent until the person
  resumes it.
- The kernel shall ship `routines/{weekly-summary,digest,rollup,release-notes}/`: a `run:` step
  gathering the facts, the `skill:` step, a `run:` step of the checks; `release-notes` on
  `manual: true` with a `release` input. Where a run's record is published (its audience a space)
  waits on caddy Q16, Q17; until then it is written in the running space's store.

### rsm and cxm retired

- rsm (`packages/rsm/`: its command, `facts.sh`, `report.sh`, `prompt.md`, `views.sql`,
  `section.schema.yml`, its `meta.schedule` and `meta.kinds`) and cxm (`packages/cxm/`) shall be
  gone, their deterministic parts moved first (Reports as skills; cxm's `context gather` and
  `detectors.yml` as a command a routine's `run:` names, its home in Open 3).
- vrm's gate (`vrm release gate`, today calling rsm's reconcile of the window) shall call the
  moved reconcile command.
- The `report-definitions` resource kind (the register's entry, `report-definitions/`) shall go;
  the rsm-reports skill becomes the report skills' and routines' guide (in the dsm skill or the
  agm skill, no rsm command in it); the cxm skill becomes the context keeper's skill, its
  `skill.yml` `schemas: [anfs/context]`, run by a routine `routines/context/`.
- `space.yml`'s `rsm:` and `cxm:` blocks shall go: an rsm entry becomes a space's `routines:` entry
  (definition to routine, `schedule:` and `audience:` kept); `wsm validate` warns on a block left;
  the live spaces' blocks are changed by the person's `wsm section` runs (a listed mapping, printed
  by `agm routine migrate --dry-run`).
- rsm's ui plugin (`packages/rsm/ui/`, `views/reports.rb`) shall move into dsm's
  (`packages/dsm/ui/`), its URLs unchanged, calling only `dsm.*` methods, until stage 8's generic
  pages replace it; rsm's RPC methods go with their callers in `containers/ui`.
- anfsd's package `meta.schedule` stays for plain commands; no package's schedule runs rsm or cxm.
- The records already written (kind report, kind context) stay, read through `anfs/report` and
  `anfs/context`.

### The record tools

- vrm, hrm and fleet shall read and write records only through dsm's commands (`--json`), never
  a store's files, its index or dsm's library; `tests/ownership.sh` and `tests/store-side.sh`
  shall check it, rewritten for one store tool and no rsm or cxm.
- vrm: `dsm doc create|list` becomes `dsm document create|list --kind release`;
  `meta.schemas: [anfs/release]`, joined when a space turns vrm on (`wsm section set <space> vrm`
  runs `dsm schema add`); technical's store has it, marketing's does not.
- `anfs/release` shall declare Decided 31's fields (name, version, window from and to, parts with
  part, repo, tag and commit, the gate's passed, blocking and minor counts, `item_ids` a child
  table, `frozen_at`, `recorded_at`, tags), a new minor version of stage 1's schema (1.1.0);
  `vrm release record` writes them.
- vrm's words (Decided 32): `vrm release list|show` (the resources) become `vrm release definition
  list|show`, the kinds register's noun release definition; `vrm release cut|gate|freeze|record|
  status` and the record keep release.
- hrm and fleet write no records today and name no schema (caddy Q4 is open).

### Every file one of four (format 6)

- `dsm validate` shall fail on a file of a store that is not a record, an attachment its record's
  schema allows, a generated file with a current `generated:` key, or one of dsm's own
  (Decided 23); the kernel shall ship `schemas/readme` and `schemas/glossary` (their places the
  root), and a schema's `store:` says which attachments it allows.
- `index.md`, `BACKLOG.md` and `ROADMAP.md` shall be generated from records (the roadmap a view
  of epics and milestones), each with its `generated:` key, `dsm validate` checking it current.
- `dsm migrate --to 6` shall sort a store's loose files (today's `DELIVERABLE.md`, `MIGRATION.md`,
  `ROADMAP-apps.md`: records or gone), give anfs's ADRs with no front matter theirs (kind adr, the
  adr schema's fields), run on copies of the five stores; the live run is the person's go.
  cnfs's `cnfs/expert-kit` and `cnfs/engagement` schemas are cnfs's coordinator's (a message, no
  write to a cnfs repo from here).

### The sdk's model

- The sdk's model (`sdk/model`, vendored in `containers/ui/vendor/anfs-model`) shall be built at
  load (Decided 24): `Anfs::Model.load(store: <store>)` asks dsm (through the gateway) for the
  store's resolved schemas (`dsm schema show --store --json`, never `wim type show`), builds one
  class per schema named `<Source>::<Schema>` (Decided 25), as delegated types over the index's
  tables, the store's values read at run time from the record's store.
- A schema's `ruby/<kind>.rb` shall be loaded when the schema is in the store, beside an app's own
  `app/models`; `bin/models-dump` writes a copy to read, never loaded.

### The ui's kind pages

- Every kind of a store shall have dsm's generic pages (Decided 26): its list (columns and facets
  from its fields, enums as facets, dates sortable, `schema.yml` `ui:` hints) and its show (the
  front matter as a panel, the body, links as associations), under the rail's records, from the
  schema alone.
- The ui's Plugin DSL shall take `record_view '<address>' { ... }` and `record_list`, a plugin's
  claim on a kind, used only in a space whose store has that schema; dsm's report pages (from
  rsm's) become the generic pages or a `record_view` claim.

### Declarations

- `skill.yml` shall take `schemas:` (stage 2), and `depends:` in place of `requires:` (lines 13,
  78; the 24 `skill.yml` in anfs's sources that have it). psm shall read `depends:` only.
- `package.yml` shall take `meta.schemas:` (ppm validate, `distro/lib/ppm/validate.sh`), each an
  address that resolves, for a tool whose own code writes a fixed kind (Decided 7); a package's
  record-kind entries in `meta.kinds` go (Decided 19).
- Every installable's manifest shall say `scope:` with its allowed values and default, from
  `user` and `space` (packages: user; skills: user and space); a value outside them is a
  validate error. A schema and a routine have no scope. `ANFS_SCOPE` (`distro/lib/anfs/scope.sh`,
  36 files) shall be `ANFS_LIST_SCOPE`.
- Every resource kind's manifest shall take `tags:` in its head (Decided 33), checked by one
  function (`anfs_tags_valid`, the records' grammar); every tool's list shall take `--tag` (any of,
  a comma list), `anfs catalog list --tag <tag>` across kinds; `package.yml` `categories:` (59
  files, about 16 of ppm's and the library's) shall be `tags:`.

### The old name removed

- The `quire` package (`packages/quire/`: its command, `QUIRE.md`, data, tests) shall be gone:
  its data in the kernel's `schemas/`, `QUIRE.md`'s rules in dsm's FORMAT.md (a section on
  schemas), its tests in dsm's.
- `distro/lib/anfs/quire.sh` (626 lines) shall be dsm's schema library,
  `packages/dsm/home/.local/lib/anfs/tools/dsm/schema/`, its `anfs_quire_*` functions and `QQ_*`
  variables renamed; no other package sources it (Decided 10, 11).
- The `x-quire-*` keys (`-kinds` 238, `-association` 90, `-required` 28, `-inherit` 24, `-summary`
  18, `-writer` 15, `-pattern` 6) shall be `x-anfs-*`; the kinds register's old-name key
  (spigot's, `distro/lib/anfs/kinds.sh:58,182,204,241`) shall be `schema:` (Decided 20).
- No package shall depend on `quire` (today dsm, wim, rsm, vrm, cxm); `stacks/system/stack.yml:21`
  shall drop `anfs/quire` and `anfs/wim`.
- The format's version is dsm's format number alone; FORMAT.md, the READMEs, the skills, core
  `AGENTS.md`, the sdk (`sdk/model`), dsmd's comment (`runtime/go/internal/dsmd/sqlite.go:7`) and
  this document store's live documents (`GLOSSARY.md`, guides and standards) shall not use the old
  name; closed records and logs are history, left.
- When the build is done, a word-bounded search of kernel, sdk, runtime and extensions shall
  find the old name only in `distro/lib/anfs/renames.tsv` and the glossaries' Avoid and Old names
  (a test: `tests/old-name.bats`). Today: kernel 127 files (2,362 mentions), sdk 39, runtime 2,
  this document store 91.

### The glossaries

- The consumers' (`docs/concepts/glossary.md`): the old name's entry (241) replaced by `### schema`
  and a `### routine`; release and release definition (Decided 32); the six categories added
  under "What you can install" (installable, runnable, artifact, deployable, definition, bundle),
  each with its members (sage Q1); "document type" (232-236) and "category" (277: a workflow
  state's only, Decided 33) reworded; tag; report definition and the old name under Old names.
- The developers' (`docs/GLOSSARY.md` of this store): the old name in Avoid and Old names; "The
  document store's format" (396-430) rewritten for two layers over dsm (client, record tool or
  skill, dsm); dependency (`depends:`), scope, claim (`dep:<kind>:<address>`), routine, run and
  home host defined once each.
- Both through the domain-modeling skill, the terms as decided (no new word).

### The shared code

- One resolver: `dsm schema resolve`, psm (`_req_walk`, `packages/psm/home/.local/bin/psm:420`,
  onto `anfs_resolve` with a leaf callback for npx) and pcm (`pcm/deps.sh`, its bind hooks kept)
  shall call `anfs_resolve`; stm and pmm's `from:` stay their own (not installables' depends).
- One claim label, `dep:<kind>:<address>`: ppm's `dep:<pkg>` (`distro/lib/ppm/by.sh:14,127,153,
  230`) becomes `dep:package:<addr>`, psm's `skill:<addr>` (`PSM_REQ_CLAIM`, psm:360) becomes
  `dep:skill:<addr>`; an old label is read as the new and written back new, as `record.sh` does
  for `hand`; `record.sh`'s opening comment lists the labels.
- ppm's tracker records through `resource.sh`'s record functions (`anfs_res_rec_*`).
- One head reader: `anfs_manifest_head <file> <kind>` in `distro/lib/anfs/manifest.sh`, against
  `distro/lib/anfs/head.schema.yml` (name, version, description, depends, scope, tags), used by
  ppm (package.yml), psm (skill.yml), dsm (schema.yml), agm (routine.yml), vrm (release.yml), pcm
  (container.yml, sage Q15) and stm (stack.yml), the file the register's manifest column names for
  each kind (sage Q16); each kind's own keys checked by its tool after it.

### The architecture page

- `docs/concepts/architecture.md` (new) shall say: two cores (the catalog with ppm; dsm), two
  families (resource: ppm, pcm, pmm, psm, iso, pim; record: vrm, hrm, fleet and the skills that
  write records), one rule each (a resource tool finds through the catalog and installs through
  ppm; what writes records reads and writes through dsm's commands only), routines as agm's
  (timed and triggered work is a routine, on the space's home host), and that a new tool says its
  family. `docs/architecture/document-layers.md` shall match it; core `AGENTS.md` "One tool keeps
  each kind" shall say dsm keeps every record kind and a skill (or a record tool) names the
  schemas it writes.

## Plan

Each stage lands alone (`agm job merge`), its tests green: dsm's `bats packages/dsm/tests
</dev/null` and each touched package's, core's `bats packages/core/tests </dev/null` when
`distro/lib` changes, the repo ratchets `bats tests </dev/null`. Stage 1's job is
`beret-schemas`; every later stage's is `beret-<n>`; scratch is `agm job path <job> scratch -p`.

**What depends on spigot.** Everything: the records' one directory (`records/`), `store.yml`, the
index built from the schemas (spigot Q13) and the kinds register's key are spigot's; stage 1
starts from its merged kernel, with the five stores at format 4. **What the demo needs first:**
a report written by a skill, run by a routine, so stages 1-3 come first (schemas; the report
skills and their facts and checks; routines and `agm routine`), then stage 4 retires rsm and cxm.
Stages 5-11 follow the demo: 5 (the engine, vrm's release) before 6 (the fold), 6 before 7
(format 6's generated views use the engine) and 8 (the model reads `dsm schema show --store`, the
ui plugin is dsm's), 8 before 9 (the old name's sdk part is then small), 10 after 6, 11 last.

### Stage 1: schemas as dsm's, store.yml `schemas:`

- Read first: `packages/quire/` (data, `QUIRE.md`, command), `distro/lib/anfs/quire.sh`,
  `distro/lib/anfs/{resolve,resource,schema,kinds}.sh`, spigot's `packages/dsm/FORMAT.md` 1 and
  2.6, `format/{records,docs,migrate}.sh`, `index/index.sh`, rsm's `report-definitions/` kind (the
  resource pattern), judge's item for `dsm store create`.
- Moves: the data into `schemas/{record,item,document,unit,report,release,context,adr}/`, each
  kind's store declaration in its `schema.yml` (Decided 19); `quire.sh` into dsm's `schema/`
  library (the `quire` command kept as a thin reader until stage 9 only if a test needs it;
  nothing new calls it); `dsm schema` commands; `store.yml` `schemas:` as a map of the store's
  declarations (Decided 20); the refusal on write; the index's schema hashes; format 5; the dsm
  skill's rule (Decided 22).
- Tests: `packages/dsm/tests/schemas.bats` (list, show, resolve, new, validate, a missing schema
  and its source, a cycle, two schemas with one kind), `store-schemas.bats` (add, remove refused
  with records, the commit, the refusal on write, the warn on an undeclared kind, the hash
  rebuild), `migrate5.bats`; `packages/core/tests/quire.bats` moves to dsm's.
- Migration: `dsm migrate --to 5` writes `schemas:` from the kinds a store's records hold and
  moves a `quire.yml` under the schemas it changes. Today: anfs `anfs/adr anfs/release
  anfs/report anfs/unit`; rws `anfs/adr anfs/release anfs/report`; cnfs `anfs/adr` (its
  `experts/` files: format 6, Decided 23); roteoh and rjayroach none; no store has a `quire.yml`.
  Run on copies of the five in the job's scratch, `dsm validate` and `dsm item list --json` equal
  before and after (less the new keys). The live run is the person's go.

### Stage 2: the report schema's skills, their facts and checks

- Read first: `report-definitions/*/report.md`, `schemas/report/` (stage 1's), rsm's `facts.sh`,
  `report.sh` (the reconcile, the narrative, the checks), `prompt.md`, its tests (`facts.bats`,
  `run.bats`, `validate.bats`, `rollup.bats`), `skills/rsm-reports/`, `packages/psm/skill.schema.yml`
  and psm's install (`psm.skills`).
- Moves: the four report skills (Reports as skills); `skill.yml` `schemas:` in psm's schema and
  psm's `dsm schema add` on install (pulled forward from stage 10); rsm's facts and reconcile
  into dsm record-query commands, its checks into a small library with a command (Open 3), rsm
  and vrm's gate calling them until stage 4.
- Tests: `packages/psm/tests/schemas.bats` (a skill with `schemas:` adding to a space's store, a
  removed one leaving it); rsm's facts, reconcile and checks tests ported to the new commands'
  suites, green; each report skill's `skill.yml` valid (`psm validate`); a report written by hand
  through `dsm doc create --kind report` from the facts passing the checks, in a temp HOME.

### Stage 3: routines, `agm routine`

- Read first: `packages/agm/home/.local/lib/anfs/tools/agm/{dispatch,headless,job,message,
  coordinator,presence}.sh`, agm's routes and section schema, anfsd's schedule runner and handler
  KV (anfs-qn379, anfs-1e99h), anfsd's approvals, `distro/lib/anfs/kinds.sh`, swallow's record.
- Moves: the `routines` kind; `routine.yml` and `packages/agm/routine.schema.yml`; `space.yml`
  `routines:` in agm's section schema; `agm routine list|show|validate|run`; the run's record;
  anfsd's `routine.due`, the home host's claim in the bus's KV and agm's dispatch of it; the
  kernel's `routines/{weekly-summary,digest,rollup,release-notes}/`.
- Tests: `packages/agm/tests/routines.bats` (validate, list, show merged with a space's changes,
  run: steps in order, a failed `run:` stopping it, an `approval:` waiting, an event trigger
  routed, the run recorded) with a stub harness for the `skill:` step; anfsd's tests for
  `routine.due` and the claim (Go, `runtime`: one host takes it, a second defers, the claim taken
  over when the holder's lease lapses); an end-to-end run of `weekly-summary` on a copy of this
  space's store in a temp HOME, writing a report that passes its checks.
- Waits: publishing to an audience (caddy Q16, Q17). The live demo needs the person's resume of
  dispatch.

### Stage 4: rsm and cxm retired

- Read first: `packages/rsm/` and `packages/cxm/` whole, `skills/{rsm-reports,cxm}/`,
  `packages/rsm/ui/`, `containers/ui` (its `rsm.*` callers), vrm's gate, the kinds register's
  `report-definitions` entry, wsm's section handling, the five stores' spaces' `rsm:` and `cxm:`
  blocks.
- Moves: cxm's gather into a command (Open 3); the context keeper's skill and
  `routines/context/`; vrm's gate onto the moved reconcile; rsm's ui pages into dsm's plugin; the
  skills rewritten with no rsm or cxm command; `report-definitions/` and its kind deleted;
  `packages/rsm/`, `packages/cxm/` deleted; `agm routine migrate --dry-run` printing each space's
  blocks as routines; every skill, doc and stack naming rsm or cxm.
- Tests: the ui's report pages' tests under `packages/dsm/ui/test` and the headless check;
  `tests/no-rsm-cxm.bats` (no `rsm `, `cxm ` command in kernel or extensions); the moved commands'
  suites; vrm's gate tests; `wsm validate` warning on a block left. The spaces' blocks changed
  live by the person's `wsm section` runs.

### Stage 5: the capabilities engine, `dsm item` and `dsm document`, vrm's release

- Read first: wim's `wim.sh` (derive, rollup, validates), `items.sh`, `write.sh`, `graph.sh`,
  `lint.sh`, `stats.sh`, `views.sql`; dsm's `format/docs.sh` (lifecycles, ADRs), `format/write.sh`,
  `dsm.sh`; vrm's command and record calls, `releases/anfs/release.yml`.
- Moves: wim's behaviour into `capabilities/*.sh` and `commands/{item,document}.sh` in dsm's
  library, read from the schema and the store's declarations, no kind's name; document lifecycles
  to workflow; `dsm doc` to `dsm document`; vrm and the report skills onto the new commands;
  `anfs/release` 1.1.0 with Decided 31's fields and vrm writing them; `vrm release definition
  list|show`; vrm's `meta.schemas:` joined on `wsm section set`. wim stays installed and working
  beside it until stage 6, over the same files.
- Tests: wim's `workflow, epics, graph, names, write, records, features, stats, counts, ids`
  bats ported to `packages/dsm/tests/{workflow,rollup,graph,names,item-write,items,documents,
  features,stats,counts}.bats` against `dsm item|document`; `docs.bats` for the ADR workflow; a
  store's declared states and moves honoured; vrm's suite green with no `wim` and no
  `anfs_quire_` in its code, a release record's fields and `item_ids` indexed, the definition
  commands renamed.

### Stage 6: wim folded in and removed

- Read first: `packages/wim/` whole, `packages/wim/ui/`, `packages/dsm/ui/`, `skills/wim/`,
  `packages/dsm/package.yml` (`served_by`, kinds), `containers/ui` (its `wim.*` callers),
  `tests/{ownership,store-side}.sh`.
- Moves: the ui plugin into dsm's; the skill into dsm's; the RPC methods; `meta.kinds` into the
  schemas' `store:` and `dsm.view`; `wim count|render|migrate|validate` into dsm's; every skill,
  doc and stack naming wim; `packages/wim/` deleted; the ratchets rewritten for one store tool.
- Tests: the ui plugin's tests under `packages/dsm/ui/test`, the headless check of the items
  pages; `tests/store-side.bats`, `tests/ownership.bats`; a `tests/no-wim.bats` that finds no
  `wim ` command in kernel or extensions.

### Stage 7: every file one of four, format 6

- Read first: FORMAT.md 1 (the lints: type, attachment, generated), `format/{records,migrate}.sh`,
  the five stores' root files, the generated item list (`dsm document render`).
- Moves: `schemas/{readme,glossary}`; a schema's allowed attachments in `store:`; the four-way
  check in `dsm validate`; `index.md`, `BACKLOG.md`, `ROADMAP.md` generated with their `generated:` keys;
  `dsm migrate --to 6`; a message to cnfs's coordinator for its schemas.
- Tests: `packages/dsm/tests/{four-kinds,generated,migrate6}.bats`; the five stores on copies,
  each file sorted, `dsm validate` with no new fails. The live run is the person's go.

### Stage 8: the sdk's model and the ui's kind pages

- Read first: `sdk/model/lib/anfs/model/` (its `@stores` registry, the reflection of types),
  `containers/ui/vendor/anfs-model`, the ui's Plugin DSL (`containers/ui`), `packages/dsm/ui/`,
  the anfs-ui-page skill, the index's tables (`index/schema.sh`).
- Moves: `Anfs::Model.load(store:)` over dsm's gateway; one class per schema, `<Source>::<Schema>`,
  delegated types; the store's values at run time; `ruby/<kind>.rb` extensions; `bin/models-dump`;
  the generic list and show pages from the schema and its `ui:` hints; `record_view` and
  `record_list` in the Plugin DSL; dsm's report pages onto them.
- Tests: the sdk's `model/test` (a class per schema shared by two stores with different states, a
  delegate's fields, a kind with no class, an extension loaded, the caches' keys); the ui's tests
  on the vendored model; a generic page for a schema with no plugin and a `record_view` claim shown
  only where the store has the schema, with the headless check.

### Stage 9: the old name removed

- Read first: the search's list (kernel 127 files, sdk 39, runtime 2), `distro/lib/anfs/renames.tsv`
  (how a rename is recorded), spigot's `kinds.sh` key handling, what stage 8 left of the sdk.
- Moves: `packages/quire/` deleted; `x-quire-*` and the kinds register's key renamed; `QQ_*`;
  what is left in the sdk's model and its vendored copy; dsmd's comment; FORMAT.md, READMEs,
  skills, AGENTS.md.
- Tests: `tests/old-name.bats`; the sdk's `model/test`; the ui's on the vendored model; no
  store migration (no record holds an old-name key: stage 1's copies prove it).

### Stage 10: the shared head, tags, one resolver, `depends:`, one claim, scope

- Read first: `distro/lib/anfs/{manifest,resolve,resource,record,scope}.sh`, `distro/lib/ppm/
  {by,validate}.sh`, psm (`_req_walk` at 420, `PSM_REQ_CLAIM` at 360), `packages/psm/skill.schema.yml`,
  `pcm/deps.sh`, the kinds register's manifest column (sage Q16), `container.yml` (sage Q15), the
  records' tag grammar (FORMAT.md 2.8), the 59 `package.yml` with `categories:`.
- Moves: `anfs_manifest_head` and `head.schema.yml`, read from each kind's anfs manifest;
  `tags:` in the head, `anfs_tags_valid`, `--tag` on every tool's list and `anfs catalog list`,
  `categories:` to `tags:` in `package.yml` and ppm; psm and pcm onto `anfs_resolve`; `requires:`
  to `depends:` in the 24 `skill.yml` and psm; `meta.schemas:` in ppm validate;
  `dep:<kind>:<address>`; ppm's tracker onto `resource.sh`; `scope:`; `ANFS_LIST_SCOPE`. Moving
  `x-pcm` into `container.yml` is sage's build, not this one's, read here once it has landed.
- Tests: `packages/core/tests/{manifest,resolve,record,resource,scope,tags}.bats` extended (the
  head, a tag outside the grammar, a leaf callback, old labels read as new);
  `packages/psm/tests/requires.bats` renamed `depends.bats`; ppm's `rename.bats` and `list.bats`
  for the new label and `--tag`.
- Migration: the machine's records (ppm trackers, psm's `skills.yml`) rewritten on their next
  write, never by a separate step; tested in a temp HOME.

### Stage 11: docs and glossaries

- Read first: `docs/concepts/{glossary,resources,sources-and-the-catalog}.md`,
  `docs/architecture/{overview,document-layers}.md`, this store's `GLOSSARY.md`, the
  domain-modeling skill.
- Moves: `docs/concepts/architecture.md`; the glossaries' entries (schema, routine, run, home
  host, tag, release and release definition; the old name and report definition as old names);
  `document-layers.md`; core `AGENTS.md`'s kind rule.
- Tests: `dsm validate` (the glossaries' rows) here and on the kernel's docs; `old-name.bats`.

## Open

Not decided; each blocks only the statements that cite it.

1. **The JSON Schema subset.** `schema.json` restricted to what `distro/lib/anfs/schema.sh` reads,
   a key outside a `dsm schema validate` finding: only in withdrawn sage Q6, Q8, Q9. To ask.
2. **`$ref` and `depends:` agreeing.** Both are decided (caddy Q18; sage Q2, Q7); that
   `dsm schema validate` checks they name the same schemas was only in withdrawn sage Q8, Q9.
   To ask.
3. **The moved commands' names and homes** (Decided 29): rsm's facts and reconcile as dsm record
   queries (the spec's proposal `dsm fact list|reconcile`), its checks and cxm's gather in a small
   library with a command (the proposal: core's `distro/lib/anfs/checks.sh`, `anfs check report
   <file> --checks trace,internals`). Through domain-modeling; to ask before stage 2's T014.
4. Settled since the draft: the kind's store declaration (beret Q1), the renamed keys and the
   store's additions (Q2 a), the kinds no schema declares (Q9, withdrawn Q3, Q7), a user-scope
   tool's schemas (Q8, withdrawn Q4), units out of the core (Q5); the home host (swallow Q2), the
   release schema (swallow Q8), release and release definition (swallow Q9 a), tags (sage Q14).
5. Open on their items, bearing on this build: caddy zn8kdngoc6 Q4 (hrm and fleet records), Q16
   and Q17 (publish and subscribe across spaces: a routine's audience, stage 3), Q19 (generic
   coordinators), Q29 (Pocock's tracker-routed skills, now on dsm); judge anfs-836z7 Q1 (`wsm
   validate --fix`: dsm's part would report a missing schema).

For the person: review this spec; answer Open 1-3 (to be asked on this item with `dsm ask`); the
go for each stage's live store migration (stages 1 and 7) and for the spaces' `rsm:` and `cxm:`
blocks (stage 4); resuming dispatch for the live demo (stage 3).

## Tasks

### Stage 1
- [ ] T001 `schemas/record`, `item`, `document`: `schema.yml` and `schema.json`, `$ref`, `depends:`
- [ ] T002 `schemas/report`, `release`, `context`, `adr` split out of the document data
- [ ] T003 the `schemas` kind in dsm's `meta.kinds`; `anfs catalog list schema`
- [ ] T004 `quire.sh` into dsm's `schema/` library; callers in dsm switched
- [ ] T005 `dsm schema list|show|resolve` (through `anfs_resolve`)
- [ ] T006 `dsm schema new|validate`
- [ ] T007 `store.yml` `schemas:` and the store's declarations; `dsm schema add|remove`, committed
- [ ] T008 the refusal on write; the warn on an undeclared kind; the index's hashes and rebuild
- [ ] T009 `dsm store create` with `schemas:` (if spigot has not built it)
- [ ] T010 `dsm migrate --to 5`; `migrate5.bats`
- [ ] T011 the five stores migrated on copies, compared; the live run handed to the person

### Stage 2
- [ ] T012 the report skills `weekly-summary`, `digest`, `release-notes`, `rollup` from `report-definitions/`
- [ ] T013 `skill.yml` `schemas:` in psm's schema; psm install runs `dsm schema add`
- [ ] T014 rsm's facts and reconcile as dsm record queries (Open 3), rsm's tests ported
- [ ] T015 rsm's checks (trace, internals, percent) in a small library with a command (Open 3)
- [ ] T016 a report from the facts through `dsm doc create --kind report`, passing the checks

### Stage 3
- [ ] T017 the `routines` kind in agm's `meta.kinds`; `routine.schema.yml`; `anfs catalog list routine`
- [ ] T018 `space.yml` `routines:` in agm's section schema, written by `wsm section set`
- [ ] T019 `agm routine list|show|validate`
- [ ] T020 `agm routine run`: `run:`, `skill:`, `approval:` steps; the run's record
- [ ] T021 anfsd's `routine.due`; the home host's claim in the bus's KV; agm's dispatch; event triggers
- [ ] T022 `routines/{weekly-summary,digest,rollup,release-notes}/`; the end-to-end run on a copy

### Stage 4
- [ ] T023 cxm's gather as a command (Open 3); the context keeper's skill; `routines/context/`
- [ ] T024 vrm's gate onto the moved reconcile; rsm's ui pages into `packages/dsm/ui/` on `dsm.*`
- [ ] T025 the skills and docs with no rsm or cxm command; `agm routine migrate --dry-run`
- [ ] T026 `report-definitions/` and its kind deleted; `packages/rsm/`, `packages/cxm/` deleted; `no-rsm-cxm.bats`
- [ ] T027 the spaces' `rsm:` and `cxm:` blocks handed to the person (`wsm section`)

### Stage 5
- [ ] T028 `capabilities/` workflow, log, sections from wim's code, read from the schema
- [ ] T029 rollup, progress (done refused while unmerged), graph and what can start
- [ ] T030 the document capabilities; lifecycles as workflow; dsm's lifecycle code removed
- [ ] T031 `dsm item create|list|show|update|close|log|graph|stats`
- [ ] T032 `dsm document create|list|show|update|render`; `dsm doc` removed
- [ ] T033 vrm and the report skills onto dsm's commands; vrm's `meta.schemas:` joined on `wsm section set`
- [ ] T034 `anfs/release` 1.1.0 with swallow Q8's fields; `vrm release definition list|show`
- [ ] T035 wim's suites ported to dsm's tests

### Stage 6
- [ ] T036 the ui plugin into `packages/dsm/ui/`; `wim.*` methods to `dsm.*`; dsmd's `served_by`
- [ ] T037 wim's skill into `skills/dsm/`; skills, docs, stacks and AGENTS.md on dsm's commands
- [ ] T038 `meta.kinds` into the schemas' `store:`, `dsm.view` and `wim count|render|migrate|validate` into dsm
- [ ] T039 `packages/wim/` removed; ownership and store-side ratchets rewritten; `no-wim.bats`

### Stage 7
- [ ] T040 `schemas/readme`, `schemas/glossary`; a schema's allowed attachments
- [ ] T041 the four-way check in `dsm validate`; generated files' `generated:` keys and currency
- [ ] T042 `dsm migrate --to 6`; the five stores on copies; the live run handed to the person
- [ ] T043 the message to cnfs's coordinator for `cnfs/expert-kit` and `cnfs/engagement`

### Stage 8
- [ ] T044 `Anfs::Model.load(store:)` over dsm's gateway; `<Source>::<Schema>` classes
- [ ] T045 delegated types over the index's tables; the store's values at run time; the caches
- [ ] T046 `ruby/<kind>.rb` extensions; `bin/models-dump`; the ui's vendored copy
- [ ] T047 the generic list and show pages from the schema and its `ui:` hints
- [ ] T048 `record_view` and `record_list` in the Plugin DSL; dsm's report pages onto them

### Stage 9
- [ ] T049 `packages/quire/` removed; FORMAT.md's schemas section; no package depends on it
- [ ] T050 `x-quire-*`, the register's key, `QQ_*`, `anfs_quire_*` renamed (Decided 20)
- [ ] T051 what is left in the sdk's model and the ui's vendored copy; dsmd's comment
- [ ] T052 READMEs, skills, core AGENTS.md, this store's live documents; `old-name.bats`

### Stage 10
- [ ] T053 `anfs_manifest_head` and `head.schema.yml`; ppm, psm, dsm, agm, vrm, pcm, stm read through it
- [ ] T054 `tags:` in the head, `anfs_tags_valid`, `--tag` on every list; `categories:` to `tags:`
- [ ] T055 psm's `_req_walk` and pcm's `deps.sh` onto `anfs_resolve`
- [ ] T056 `requires:` to `depends:` in psm and the 24 `skill.yml`; `meta.schemas:` in ppm validate
- [ ] T057 `dep:<kind>:<address>`; old labels read as new; ppm's tracker onto `resource.sh`
- [ ] T058 `scope:` in the head; `ANFS_SCOPE` to `ANFS_LIST_SCOPE`

### Stage 11
- [ ] T059 `docs/concepts/architecture.md`; `document-layers.md`; core AGENTS.md's kind rule
- [ ] T060 the consumers' glossary: schema, routine, release definition, tag, the six categories, the old names
- [ ] T061 the developers' glossary: the old name in Avoid and Old names; dependency, scope, claim, routine, run, home host
- [ ] T062 `dsm validate` and `old-name.bats` green on the kernel and this store

## Log

### 2027-01-02

- stage 6 landed: wim gone
  - stage 6 landed 2027-01-02: kernel 2892f04a (21 commits: the update path 04d67518, T036 wim's ui plugin into dsm's, T038 0c16c76a, the facts on dsm, prose and skills, no-wim.bats, T039 packages/wim deleted), sdk 9e01b71 (4), extensions 5ebebd1; pushed. Rollback heads in scratchpad/landing6/heads.tsv. ppm remove -f anfs/wim, psm's wim skill dropped; dsm, core, psm, agm, quire, vrm, rjayroach/core reinstalled; stm install anfs/system; the ui restarted, its pages 200; dsm validate 2128 ok, 89 warn. Update on a store copy: title 7.6 s -> 1.8 s (target ~1 s not met: record-layer calls 0.15-0.25 s each).
- stages 5-6 landed (6 partial)
  - stages 5-6 landed 2027-01-02 (stage 6 partial): kernel 0811feb7 (17 commits: the item engine, dsm item, dsm document, wim's commands/tests/skill folded into dsm, gadget 1o6wghg85q and bobbin 0ny367akjt), 87b129d1 (where.not), 2430f1f8 (the sdk re-vendored); sdk 18be869 (514 -> 534 methods; dsm.doc.* gone). Pushed. Rollback heads in scratchpad/landingB/heads.tsv. anfs/core, agm, dsm, quire, vrm, wim reinstalled; vrm migrate: anfs 2/2 and rws 4/4 release records to anfs/release 1.1.0 (anfs 04606cb8, rws 5a56e2a, pushed); dsm index validate ok on both; the ui restarted, its pages 200. Left of stage 6: T036 (wim's ui plugin into dsm's), T038, T039 (delete packages/wim), extensions' bug-fix skill.yml requiring wim, ~90 prose mentions.
- stages 2-4 landed: reports as skills, routines, rsm and cxm retired
  - stages 2-4 landed 2027-01-02: kernel to 98057a6f (22 commits: report skills, dsm fact, anfs report check, agm routine, dsm context, rsm and cxm deleted, the migrate-5 kind-scan fix, the routines symlinked-TMPDIR fix) and 46ade226 (the sdk re-vendored); extensions 03cf18a; sdk fa2d3ae (regenerated: 528 to 514 methods, rsm and cxm gone). Pushed. On this Mac: anfs/rsm (forced: its record still named vrm) and anfs/cxm removed; core, agm, dsm, fleet, ppm, psm, quire, vrm, wim, wsm, claude, opencode, pi reinstalled; anfsd and nats to 0.52.0 (the person's go); dispatch still paused; the ui restarted, its pages 200. No live migration needed. Open: the fleet ui's suite (dev image) not run; model_schemas.rb and gateway.rb still read rsm's view; the glossary's 'report definition' to redefine.
- stage 8 landed: models and generic pages
  - stage 8 landed 2027-01-02: kernel 4cff93c0, c6771e2f, a8e72698, 9b39ac7e, cc4e0886 (the ui: hints, committed after 4cff93c0 reached main); sdk 1e69cec, bc899b9, 1281ae1; pushed; the ui restarted: items, reports, docs, records pages 200; the console's Anfs::Item and Anfs::Report.in(store) answer (1235, 7). T048's move of dsm's report pages onto record_view waits on track A. Follow-up: the adr list's 16 s (filed).
- stage 1 landed: schemas in dsm, format 5
  - stage 1 landed 2027-01-02 (the person's explicit go): kernel 4d9b6427..6fbf098e (5 commits, on e8944303) merged and pushed; the five live stores at format 5 (anfs 46 s: adr, release, unit; rws 8 s; cnfs 13 s; roteoh 6 s; rjayroach 3 s, schemas {}), each dsm validate with no new fails (anfs ok 2101 warn 2); anfs/report added by dsm schema add to anfs and rws afterwards (the migration skipped report, a kind rsm's package declares: fix in the migration's kind scan); dsm list, wim list, questions read in each; the ui's items, reports, docs 200; pushed. Rollback heads: /private/tmp/claude-501/s/890545998482/scratchpad/landing5/heads.tsv.
- the person's explicit go on landing stage 1
  - The person's explicit go (tier 3), 2027-01-02: 'I'm giving you now my explicit go on the landing and migrating the 5 live stores. Go.' Landing stage 1 once its rebase reports ready.
- the person's go on the migrations
  - The person's standing go, 2027-01-02 ~14:00 (tier 3): 'the migrations you just handle them. Don't come back to me. Just do it.' Covers landing stage 1 (the five live stores to format 5) and the later stages' live migrations, with the same procedure as spigot's (rollback heads, coordinators told before and after, validate and reads checked, the ui checked, then push). cnfs's store content is still left as it is (only what a format migration must write).
- cnfs's store left unstructured: the onboarding example
  - The person, 2027-01-02: cnfs's store is not to be structured by any agent (its experts/, README, ROADMAP and other loose files stay as they are): it is the example for onboarding an organisation whose documents predate anfs, reviewed with the person tonight; a cnfs skill and schema may or may not come of it. Stage 7's format-6 rule and migration exclude cnfs's store until then, and no message goes to cnfs's coordinator about its schemas. LGAT's documents are the next such onboarding, in the next few days.
