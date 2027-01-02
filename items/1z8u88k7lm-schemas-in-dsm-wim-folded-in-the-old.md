---
type: item
id: 1z8u88k7lm
title: "Schemas in dsm, wim folded in, the old name dropped: the build after spigot"
kind: plan
state: draft
unit_id: docs-cleanup
name: beret
created_at: "2027-01-02T10:46:28+08:00"
generated: {by: claude, at: "2027-01-02T10:46:28+08:00"}
---

# Schemas in dsm, wim folded in, the old name dropped: the build after spigot

Starts once spigot (43zj1tmiuo) is merged and the person has reviewed this spec.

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
7. What writes records of a schema names it: a skill's `skill.yml` `schemas:`, a tool's
   `package.yml` `meta.schemas:`; installing one in a space runs `dsm schema add` for the space's
   store (sage Q11, which covers caddy Q27).
8. The report schema is the pattern: kernel `schemas/report/`, built on `anfs/document`, written
   by rsm, named by the rsm-reports skill; release (vrm), context (cxm) and adr leave the core
   document schema the same way (caddy Q21).
9. Behaviour is capabilities per kind, implemented once in the store engine for items and
   documents: workflow, log, sections, rollup, progress (done refused while commits naming it are
   unmerged); a document's lifecycle becomes its workflow; a new kind needs no code (caddy Q12).
10. wim folds into dsm: `dsm item create|list|show|update|close`, `dsm document
    create|list|show|update`, `--kind`; what can start, the blocked-by graph, rollup, progress, a
    unit's parts, lint and stats are capabilities; wim's ui plugin and skill become dsm's; the
    `wim` command goes, no second name; rsm, vrm, cxm, hrm and fleet read and write only through dsm's
    commands (caddy Q25; reverses anfs-rp3dk and core AGENTS.md "One tool keeps each kind").
11. Two families over two cores (resource: catalog and ppm; record: dsm), dsm's code split into
    libraries by concern; a concepts page and the developers' glossary say so (caddy Q26).
12. The categories: installable, runnable, artifact, deployable, definition, bundle; schemas are
    definitions (sage Q1).
13. One dependency word, `depends:`; `skill.yml` `requires:` becomes `depends:`; runnables keep
    `x-pcm.depends_on` (sage Q2, option a).
14. Scope is `user` or `space` (organisation reserved; no `store`); `ANFS_SCOPE` becomes
    `ANFS_LIST_SCOPE` (sage Q3).
15. Every installable's manifest has one head (name, version semver, description, depends,
    scope), read by one function in `manifest.sh` against one head schema (sage Q7).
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

## Spec

Paths are the kernel's (`~/.local/share/anfs/sources/anfs/kernel`) unless named.

### Schemas

- When a source has `schemas/<name>/schema.yml`, `anfs catalog list schema` shall list it, its
  address `<org>/<name>`; the kinds register shall have `schemas` (class resource, noun schema,
  tool dsm, manifest `schema.yml`), declared in `packages/dsm/package.yml` `meta.kinds`.
- The kernel shall ship `schemas/record`, `schemas/item` (kinds plan, bug, idea, task, epic),
  `schemas/document` (unit, feature, decision and the plain kinds: glossary, standard, guide,
  note, research, review, findings, roadmap, deliverable, log, transcript), and `schemas/report`,
  `schemas/release`, `schemas/context`, `schemas/adr`, each built on `anfs/document`; their
  content is today's `packages/quire/home/.local/share/anfs/tools/quire/{item,document}.yml`
  and `{item,document}.schema.yml`, split by kind, each file pair merged into one directory.
- `schema.yml` shall hold the head (name, the directory's, checked; version, semver: today's
  integer 1 becomes 1.0.0; description; depends) and the behaviours (kinds, default_kind,
  states, categories, capabilities, tags); `schema.json` shall hold the fields alone, `$id` its
  address, what it builds on as `allOf: [{$ref: <address>}]`.
- When `dsm schema list [--store <store>]` runs, dsm shall list every schema of the catalog
  (`SCHEMA SOURCE VERSION KINDS`), or with `--store` the store's: the core and its `schemas:`,
  resolved, each marked ok or missing.
- When `dsm schema show <address> [--store <store>] [--json]` runs, dsm shall print the schema,
  its fields merged down its `$ref` chain, and with `--store` as that store applies it (its
  model, below). It replaces `quire show` and `wim type show`.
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
  warns.
- When the index is built (spigot's, `packages/dsm/home/.local/lib/anfs/tools/dsm/index/index.sh`),
  dsm shall build its tables from the store's resolved set and keep each schema's path and content
  hash; a changed hash rebuilds the tables that schema shapes, and no other.
- When a store's directory is cloned on another host, the same `store.yml` shall give the same
  schemas: nothing outside the store is read but the catalog.
- A store's own fields and values (spigot's `quire.yml`, `QUIRE.md` "A store's model") shall be read
  from `store.yml` `model:` (`item:`, `document:`, `words:` as today); a `quire.yml` left in a
  store is a `dsm validate` error naming `dsm migrate --to 5`.
- `dsm store create` (judge Q3, Q7, Q8), if spigot has not built it: writes `store.yml` (id,
  prefix, format 5, `schemas: []`), `GLOSSARY.md` and `index.md`, commits them, and writes the
  space's `dsm:` block through `wsm section set`; `--schemas a,b` adds schemas in the same commit.

### Capabilities

- The engine shall implement each capability once, in
  `packages/dsm/home/.local/lib/anfs/tools/dsm/capabilities/<name>.sh`, for any kind whose
  schema names it, with no kind's name in the code: workflow, log, sections, rollup, progress,
  graph (blocked-by and what can start), and the document ones today's schema has (generated,
  attached, frozen, index, part, raw).
- workflow: when a record's state moves, dsm shall allow only the moves its schema gives, set
  `closed_at` on entering a done or dropped category, and write a log line. A document's
  lifecycle (today's `lifecycles:` in the document data: adr proposed to accepted, a unit's
  states) shall be its workflow, each value in a category; dsm's separate lifecycle code
  (`format/docs.sh`, `anfs_quire_lifecycle` at 1216) goes.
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
  cxm,rsm-reports,wsm-spaces}`, extensions' `skills/project-eval`, `docs/guides`, `AGENTS.md`)
  shall name the dsm command.
- wim's record-kind declarations (`packages/wim/package.yml` `meta.kinds`: items, units and their
  state kinds) and `dsm.view` (`views.sql`) shall be dsm's; the commit check's trailer stays
  `Dsm-Item:`.

### The domain tools

- rsm, vrm, cxm, hrm and fleet shall read and write records only through dsm's commands
  (`--json`), never a store's files, its index or dsm's library; `tests/ownership.sh` and
  `tests/store-side.sh` shall check it, rewritten for one store tool.
- rsm: `dsm record create|list|update --type reports` (`rsm/report.sh:16,332,821`) becomes `dsm
  document create|list|update --kind report`; `wim stats show` and `wim list` (`facts.sh:341-413`)
  become `dsm item stats` and `dsm item list`; `anfs_quire_load` (`report.sh:243`) becomes `dsm
  schema show anfs/report --json`. Its `package.yml` says `meta.schemas: [anfs/report]`.
- vrm: `dsm doc create|list` becomes `dsm document create|list --kind release`;
  `meta.schemas: [anfs/release]`.
- cxm: the `anfs_quire_*` calls (`cxm:333`, `cxm/context.sh:235-261`) become `dsm schema show
  anfs/context --json`; `wim list|show` become `dsm item list`, `dsm show`;
  `meta.schemas: [anfs/context]`.
- hrm and fleet write no records today and name no schema (caddy Q4 is open).
- The sdk's model (`sdk/model`, vendored in `containers/ui/vendor/anfs-model`) shall read a
  store's types through `dsm schema show --store --json`, never `wim type show`.

### Declarations

- `skill.yml` shall take `schemas:` (addresses; `packages/psm/skill.schema.yml`, closed today:
  `additionalProperties: false` at line 34), and `depends:` in place of `requires:` (lines 13,
  78; the 24 `skill.yml` in anfs's sources that have it). psm shall read `depends:` only.
- `package.yml` shall take `meta.schemas:` (ppm validate, `distro/lib/ppm/validate.sh`), each an
  address that resolves; a package's record-kind entries in `meta.kinds` go (Open 3).
- When `psm install` installs a skill into a space (`psm.skills`, `wsm apply`) and the skill names
  schemas, psm shall run `dsm schema add <the space's store> <address>` for each not yet there;
  removing the skill shall remove nothing from `store.yml`.
- Every installable's manifest shall say `scope:` with its allowed values and default, from
  `user` and `space` (packages: user; skills: user and space); a value outside them is a
  validate error. A schema has no scope. `ANFS_SCOPE` (`distro/lib/anfs/scope.sh`, 36 files)
  shall be `ANFS_LIST_SCOPE`.

### The old name removed

- The `quire` package (`packages/quire/`: its command, `QUIRE.md`, data, tests) shall be gone:
  its data in the kernel's `schemas/`, `QUIRE.md`'s rules in dsm's FORMAT.md (a section on
  schemas), its tests in dsm's.
- `distro/lib/anfs/quire.sh` (626 lines) shall be dsm's schema library,
  `packages/dsm/home/.local/lib/anfs/tools/dsm/schema/`, its `anfs_quire_*` functions and `QQ_*`
  variables renamed; no other package sources it (Decided 10, 11).
- The `x-quire-*` keys (`-kinds` 238, `-association` 90, `-required` 28, `-inherit` 24, `-summary`
  18, `-writer` 15, `-pattern` 6) shall be renamed (Open 4); the kinds register's `quire:` key
  (spigot's, `distro/lib/anfs/kinds.sh:58,182,204,241`) shall be `schema:`.
- No package shall depend on `quire` (today dsm, wim, rsm, vrm, cxm); `stacks/system/stack.yml:21`
  shall drop `anfs/quire` and `anfs/wim`.
- The format's version is dsm's format number alone (no "`Quire` 3"); FORMAT.md, the READMEs,
  the skills, core `AGENTS.md`, the sdk (`sdk/model`, 39 files), dsmd's comment
  (`runtime/go/internal/dsmd/sqlite.go:7`) and this document store's live documents (`GLOSSARY.md`,
  guides and standards) shall not use the old name; closed records and logs are history, left.
- When the build is done, a word-bounded search of kernel, sdk, runtime and extensions shall
  find the old name only in `distro/lib/anfs/renames.tsv` and the glossaries' Avoid and Old names
  (a test: `tests/old-name.bats`). Today: kernel 127 files (2,362 mentions), sdk 39, runtime 2,
  this document store 91.

### The glossaries

- The consumers' (`docs/concepts/glossary.md`): `### Quire` (241) replaced by `### schema`; the
  six categories added under "What you can install" (installable, runnable, artifact, deployable,
  definition, bundle), each with its members (sage Q1); "document type" (232-236) and "category"
  (277) reworded; the old name under schema's Avoid.
- The developers' (`docs/GLOSSARY.md` of this store): the old name in Avoid and Old names; "The
  document store's format" (396-430) rewritten for two layers over dsm (client, domain tool,
  dsm); dependency (`depends:`), scope, claim (`dep:<kind>:<address>`) defined once each.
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
  `distro/lib/anfs/head.schema.yml`, used by ppm (package.yml), psm (skill.yml), dsm
  (schema.yml) and stm (stack.yml); each kind's own keys checked by its tool after it.

### The architecture page

- `docs/concepts/architecture.md` (new) shall say: two cores (the catalog with ppm; dsm), two
  families (resource: ppm, pcm, pmm, psm, iso, pim; record: rsm, vrm, cxm, hrm, fleet), one rule
  each (a resource tool finds through the catalog and installs through ppm; a record tool reads
  and writes through dsm's commands only), and that a new tool says its family.
  `docs/architecture/document-layers.md` shall match it; core `AGENTS.md` "One tool keeps each
  kind" shall say dsm keeps every record kind and a domain tool names the schemas it writes.

## Plan

Each stage lands alone (`agm job merge`), its tests green: dsm's `bats packages/dsm/tests
</dev/null` and each touched package's, core's `bats packages/core/tests </dev/null` when
`distro/lib` changes, the repo ratchets `bats tests </dev/null`. Every stage's job is
`beret-<n>`; scratch is `agm job path <job> scratch -p`.

**What depends on spigot.** Everything: the records' one directory (`records/`), `store.yml`, the
index built from the schemas (spigot Q13) and the kinds register's `quire:` key are spigot's;
stage 1 starts from its merged kernel, with the five stores at format 4. Whether spigot built
`dsm store create` decides whether stage 1 does. **What the demo needs first:** reports on dsm,
so stages 1 and 2 come first and stage 2 moves rsm onto dsm's commands before anything else of the
fold; stages 3-6 can follow the demo.

### Stage 1: schemas as dsm's, store.yml `schemas:`

- Read first: `packages/quire/` (data, `QUIRE.md`, command), `distro/lib/anfs/quire.sh`,
  `distro/lib/anfs/{resolve,resource,schema,kinds}.sh`, spigot's `packages/dsm/FORMAT.md` 1 and
  2.6, `format/{records,docs,migrate}.sh`, `index/index.sh`, rsm's `report-definitions/` kind (the
  resource pattern), judge's item for `dsm store create`.
- Moves: the data into `schemas/{record,item,document,report,release,context,adr}/`; `quire.sh`
  into dsm's `schema/` library (the `quire` command kept as a thin reader until stage 4 only if a
  test needs it; nothing new calls it); `dsm schema` commands; `store.yml` `schemas:` and
  `model:`; the refusal on write; the index's schema hashes; format 5.
- Tests: `packages/dsm/tests/schemas.bats` (list, show, resolve, new, validate, a missing schema
  and its source, a cycle, two schemas with one kind), `store-schemas.bats` (add, remove refused
  with records, the commit, the refusal on write, the warn on an undeclared kind, the hash
  rebuild), `migrate5.bats`; `packages/core/tests/quire.bats` moves to dsm's.
- Migration: `dsm migrate --to 5` writes `schemas:` from the kinds a store's records hold and
  moves a `quire.yml` into `model:`. Today: anfs `anfs/adr anfs/release anfs/report`; rws
  `anfs/adr anfs/release anfs/report`; cnfs `anfs/adr` (and Open 5); roteoh and rjayroach none;
  no store has a `quire.yml`. Run on copies of the five in the job's scratch, `dsm validate` and
  `dsm item list --json` equal before and after (less the new keys). The live run is the
  person's go.

### Stage 2: the capabilities engine, `dsm item` and `dsm document`, rsm on dsm

- Read first: wim's `wim.sh` (derive, rollup, validates), `items.sh`, `write.sh`, `graph.sh`,
  `lint.sh`, `stats.sh`, `views.sql`; dsm's `format/docs.sh` (lifecycles, ADRs), `format/write.sh`,
  `dsm.sh`; rsm's `report.sh`, `facts.sh`.
- Moves: wim's behaviour into `capabilities/*.sh` and `commands/{item,document}.sh` in dsm's
  library, read from the schema, no kind's name; document lifecycles to workflow; `dsm doc` to
  `dsm document`; rsm, vrm and cxm onto the new commands (rsm first: the demo). wim stays
  installed and working beside it until stage 3, over the same files.
- Tests: wim's `workflow, epics, graph, names, write, records, features, stats, counts, ids`
  bats ported to `packages/dsm/tests/{workflow,rollup,graph,names,item-write,items,documents,
  features,stats,counts}.bats` against `dsm item|document`; `docs.bats` for the ADR workflow;
  rsm's, vrm's and cxm's suites green with no `wim` and no `anfs_quire_` in their code.

### Stage 3: wim folded in and removed

- Read first: `packages/wim/` whole, `packages/wim/ui/`, `packages/dsm/ui/`, `skills/wim/`,
  `packages/dsm/package.yml` (`served_by`, kinds), `containers/ui` (its `wim.*` callers),
  `tests/{ownership,store-side}.sh`.
- Moves: the ui plugin into dsm's; the skill into dsm's; the RPC methods; `meta.kinds` and
  `dsm.view`; `wim count|render|migrate|validate` into dsm's; every skill, doc and stack naming
  wim; `packages/wim/` deleted; the ratchets rewritten for one store tool.
- Tests: the ui plugin's tests under `packages/dsm/ui/test`, the headless check of the items
  pages; `tests/store-side.bats`, `tests/ownership.bats`; a `tests/no-wim.bats` that finds no
  `wim ` command in kernel or extensions.

### Stage 4: the old name removed

- Read first: the search's list (kernel 127 files, sdk 39, runtime 2), `distro/lib/anfs/renames.tsv`
  (how a rename is recorded), spigot's `kinds.sh` `quire:` handling, the sdk's
  `model/lib/anfs/model/`.
- Moves: `packages/quire/` deleted; `x-quire-*` and the kinds register's `quire:` renamed; `QQ_*`;
  the sdk's model and its vendored copy; dsmd's comment; FORMAT.md, READMEs, skills, AGENTS.md.
- Tests: `tests/old-name.bats`; the sdk's `model/test`; the ui's on the vendored model; no
  store migration (no record holds an old-name key: stage 1's copies prove it).

### Stage 5: the shared head, one resolver, `depends:`, one claim, scope

- Read first: `distro/lib/anfs/{manifest,resolve,resource,record,scope}.sh`, `distro/lib/ppm/
  {by,validate}.sh`, psm (`_req_walk` at 420, `PSM_REQ_CLAIM` at 360), `packages/psm/skill.schema.yml`,
  `pcm/deps.sh`.
- Moves: `anfs_manifest_head` and `head.schema.yml`; psm and pcm onto `anfs_resolve`; `requires:`
  to `depends:` in the 24 `skill.yml` and psm; `skill.yml` `schemas:` and psm's `dsm schema add`;
  `meta.schemas:` in ppm validate; `dep:<kind>:<address>`; ppm's tracker onto `resource.sh`;
  `scope:`; `ANFS_LIST_SCOPE`.
- Tests: `packages/core/tests/{manifest,resolve,record,resource,scope}.bats` extended (the head,
  a leaf callback, old labels read as new); `packages/psm/tests/requires.bats` renamed
  `depends.bats`, a skill with `schemas:` adding to a space's store; ppm's `rename.bats` and
  `list.bats` for the new label.
- Migration: the machine's records (ppm trackers, psm's `skills.yml`) rewritten on their next
  write, never by a separate step; tested in a temp HOME.

### Stage 6: docs and glossaries

- Read first: `docs/concepts/{glossary,resources,sources-and-the-catalog}.md`,
  `docs/architecture/{overview,document-layers}.md`, this store's `GLOSSARY.md`, the
  domain-modeling skill.
- Moves: `docs/concepts/architecture.md`; the glossaries' entries; `document-layers.md`; core
  `AGENTS.md`'s kind rule.
- Tests: `dsm validate` (the glossaries' rows) here and on the kernel's docs; `old-name.bats`.

## Open

Not decided; each blocks only the statements that cite it.

1. **The JSON Schema subset.** `schema.json` restricted to what `distro/lib/anfs/schema.sh` reads,
   a key outside a `dsm schema validate` finding: only in withdrawn sage Q6, Q8, Q9. To ask.
2. **`$ref` and `depends:` agreeing.** Both are decided (caddy Q18; sage Q2, Q7); that
   `dsm schema validate` checks they name the same schemas was only in withdrawn sage Q8, Q9.
   To ask.
3. **Where a record kind's store declaration lives** after the fold (place, id, `alias:`, links,
   roles, list, rows: today `meta.kinds` of wim, rsm and dsm, with spigot's `quire:`): the
   spec's proposal is the schema's `schema.yml`, `meta.kinds` keeping resource and state kinds
   only. To ask.
4. **The renamed keys' names**: `x-quire-*` to `x-anfs-*` (as `x-anfs-served-by`), the kinds
   register's `quire:` to `schema:`, `store.yml` `model:` for a store's own fields. The spec's
   proposal; through domain-modeling.
5. **Kinds no schema declares in the real stores**: cnfs's `experts/` files (brief, landscape,
   metrics, overview, rules, workflow, capabilities, questions, kit) and anfs's ADRs with no
   front matter: schemas in the organisation's source, or left undeclared and warned. To ask
   before the live migration.
6. **A user-scope tool's `meta.schemas:`**: ppm installs into the person's home, not a space, so which
   store gets `anfs/report` when rsm is installed: the spec's reading is only through a space
   (its skill in `psm.skills`), `meta.schemas:` then checked, not applied. To ask.
7. **Units in the core document schema**: the spec keeps unit, feature and decision in
   `anfs/document` (wim folded into dsm, caddy Q25); caddy Q21 names only report, release,
   context and adr as moving out. To confirm.
8. Open on their items, bearing on this build: caddy zn8kdngoc6 Q4 (hrm and fleet records), Q7
   (the tracker doc for Pocock's skills, now on dsm), Q16 and Q17 (publish and subscribe across
   spaces), Q28 (reports: an entry's audience a space); swallow anfs-9h15d Q1 and Q2 (schedules:
   `rsm run --due`); judge anfs-836z7 Q1 (`wsm validate --fix`: dsm's part would report a missing
   schema).

For the person: review this spec; answer Open 1-7 (to be asked on this item with `dsm
ask`); the go for each stage's live store migration (stage 1).

## Tasks

### Stage 1
- [ ] T001 `schemas/record`, `item`, `document`: `schema.yml` and `schema.json`, `$ref`, `depends:`
- [ ] T002 `schemas/report`, `release`, `context`, `adr` split out of the document data
- [ ] T003 the `schemas` kind in dsm's `meta.kinds`; `anfs catalog list schema`
- [ ] T004 `quire.sh` into dsm's `schema/` library; callers in dsm switched
- [ ] T005 `dsm schema list|show|resolve` (through `anfs_resolve`)
- [ ] T006 `dsm schema new|validate`
- [ ] T007 `store.yml` `schemas:` and `model:`; `dsm schema add|remove`, committed
- [ ] T008 the refusal on write; the warn on an undeclared kind; the index's hashes and rebuild
- [ ] T009 `dsm store create` with `schemas:` (if spigot has not built it)
- [ ] T010 `dsm migrate --to 5`; `migrate5.bats`
- [ ] T011 the five stores migrated on copies, compared; the live run handed to the person

### Stage 2
- [ ] T012 `capabilities/` workflow, log, sections from wim's code, read from the schema
- [ ] T013 rollup, progress (done refused while unmerged), graph and what can start
- [ ] T014 the document capabilities; lifecycles as workflow; dsm's lifecycle code removed
- [ ] T015 `dsm item create|list|show|update|close|log|graph|stats`
- [ ] T016 `dsm document create|list|show|update|render`; `dsm doc` removed
- [ ] T017 rsm onto `dsm document` and `dsm item` (the demo's path first)
- [ ] T018 vrm and cxm onto dsm's commands; `meta.schemas:` in rsm, vrm, cxm
- [ ] T019 wim's suites ported to dsm's tests

### Stage 3
- [ ] T020 the ui plugin into `packages/dsm/ui/`; `wim.*` methods to `dsm.*`; dsmd's `served_by`
- [ ] T021 wim's skill into `skills/dsm/`; skills, docs, stacks and AGENTS.md on dsm's commands
- [ ] T022 `meta.kinds`, `dsm.view` and `wim count|render|migrate|validate` into dsm
- [ ] T023 `packages/wim/` removed; ownership and store-side ratchets rewritten; `no-wim.bats`

### Stage 4
- [ ] T024 `packages/quire/` removed; FORMAT.md's schemas section; no package depends on it
- [ ] T025 `x-quire-*`, the register's `quire:`, `QQ_*`, `anfs_quire_*` renamed (Open 4)
- [ ] T026 the sdk's model and the ui's vendored copy; dsmd's comment
- [ ] T027 READMEs, skills, core AGENTS.md, this store's live documents; `old-name.bats`

### Stage 5
- [ ] T028 `anfs_manifest_head` and `head.schema.yml`; ppm, psm, dsm, stm read through it
- [ ] T029 psm's `_req_walk` and pcm's `deps.sh` onto `anfs_resolve`
- [ ] T030 `requires:` to `depends:` in psm and the 24 `skill.yml`; `skill.yml` `schemas:`
- [ ] T031 psm install runs `dsm schema add`; `meta.schemas:` in ppm validate
- [ ] T032 `dep:<kind>:<address>`; old labels read as new; ppm's tracker onto `resource.sh`
- [ ] T033 `scope:` in the head; `ANFS_SCOPE` to `ANFS_LIST_SCOPE`

### Stage 6
- [ ] T034 `docs/concepts/architecture.md`; `document-layers.md`; core AGENTS.md's kind rule
- [ ] T035 the consumers' glossary: schema, the six categories, the old name in Avoid
- [ ] T036 the developers' glossary: the old name in Avoid and Old names; dependency, scope, claim
- [ ] T037 `dsm validate` and `old-name.bats` green on the kernel and this store
