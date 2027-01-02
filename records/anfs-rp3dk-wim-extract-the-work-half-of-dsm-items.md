---
type: item
id: anfs-rp3dk
title: "wim: extract the work half of dsm (items, units, the graph) into its own tool, nothing else changed"
kind: plan
state: draft
unit_id: 1y234rcrkc
name: mambo
created_at: "2026-12-26T08:05:48+08:00"
generated: {by: claude-code, at: "2026-12-26T08:05:10+08:00"}
---

# wim: extract the work half of dsm (items, units, the graph) into its own tool, nothing else changed

Step 1 of [venture (anfs-pfjaa)](anfs-pfjaa-the-docs-store-s-layout-a-section-per.md)'s redesign,
as the person decided it there (2026-12-26, Q27): the work half of dsm becomes a tool of its own,
**wim** (work item manager), and nothing else changes. A store reads the same before and after: its
layout, paths, file formats, the `Dsm-Item:` trailer, `space.yml` and `.anfs/store.yml`. Nothing is in
production, so no aliases and no shims: every caller changes in the same landing. A plan and no code:
the inventory and the contract are for the person's review first; then the layering's review, then
venture's remaining questions.

## 1. Inventory

Measured on main (dsm 0.52.0-dev.1, kernel `packages/dsm`): 12,769 lines of shell, 4,466 of ui, 147
bats tests (4,340 lines) and 134 ui tests (2,129 lines). **Work** moves to wim, **store** stays in dsm,
**split** is a file or a command with both halves (flagged below the tables).

### Commands (`dsm help`, each group's help)

| Group | Work (moves) | Store (stays) | Split |
|---|---|---|---|
| items | `list`, `create` (but `--attach`), `update`/`set`, `log create`, `promote`, `verify`, `graph show` | | `show` (items, units, catalog rows and documents) |
| units | `unit list`, `unit render`, `feature list` | | `decision list` (ADRs and units' `D<n>`) |
| store | | `store list/show/path/cd`, `section show`, `config list/show/update/remove`, `index`, `migrate` | |
| documents | | `doc list`, `doc create` | `create --attach` (a document, made by an item command) |
| questions | | `ask`, `answer`, `wait`, `question list/show` | |
| register | | `notice post/list/show/respond/finalize/withdraw` | |
| git, checks | | `git history/diff/status/check` | |
| reads | | `search` | `count` (WAITING is items', QUESTIONS and NOTICES the store's) |
| validate | `validate item`, `validate unit` | `validate store/doc/notice/config` | `validate store` (its item, unit, catalog, after and decision rows) |

12 commands move, 31 stay, 5 split.

### Library (`home/.local/`), lines and functions

| File | Lines | Work | Split | Store | What moves |
|---|---|---|---|---|---|
| `bin/dsm` | 1,131 | ~210 | ~60 | ~860 | the item, unit, feature, graph, log commands' declarations; `topic_documents`' items half |
| `lib/dsm/dsm.sh` | 776 | 0 | 0 | 776 (39 fns) | none: stores, cache, locate, commit, events |
| `lib/dsm/stores.sh` | 473 | 0 | 0 | 473 (13) | none |
| `lib/dsm/trailers.awk` | 146 | 0 | 0 | 146 | none |
| `format/format.sh` | 2,603 | 1,100 (42 fns) | 650 (8) | 812 (36) | aliases, progress, the commits map's reading, units' `## Items` block, catalogs, list, show's item view, new item, item, unit, catalog, tag, after and decision lints |
| `format/write.sh` | 573 | 437 (14) | 0 | 117 (7) | update, state, alias reopen, log, promote, set, verify; `_fmt_fm_set` and the write open/close stay |
| `format/graph.sh` | 459 | 459 (14) | 0 | 0 | all |
| `format/docs.sh` | 1,084 | 103 (2) | 42 (1) | 903 (28) | units' `D<n>` in `_doc_decisions` |
| `format/migrate.sh` | 683 | 137 (4) | 16 (1) | 506 (12) | the 2.6 alias step, the items check, the old commits |
| `format/qa.sh` | 521 | 0 | 0 | 521 (23) | none (item-bound today: `_qa_open` refuses any other record) |
| `format/notice.sh`, `refs.sh`, `glossary.sh` | 745, 539, 283 | 0 | 0 | 1,567 | none |
| `index/index.sh` | 2,069 | 667 (21) | 314 (6) | 1,019 (42) | items, units, features, afters tables' scripts; derived (blocked, depth, ready), graph, list, show's progress |
| `index/search.sh` | 558 | 0 | 0 | 558 (10) | none (it searches the items' and units' FTS tables by name) |
| `index/counts.sh` | 126 | 0 | 52 (2) | 31 (2) | WAITING |
| **Total** | 12,769 | **~3,110** | **~1,080** | **~8,580** | |

### RPC methods (the SDK's `schema/anfs.openrpc.json`: 49 of dsm's, of 441)

- **Work (14)**: `dsm.item.list`, `.create`, `.update`, `.log.create`, `.promote`, `.verify`; `dsm.unit.list`,
  `.render`; `dsm.feature.list`; `dsm.graph.show`; `dsm.validate.item`, `.unit`; split `dsm.item.show`, `dsm.decision.list`.
- **Store (35)**: `dsm.doc.*` 2, `dsm.search`, `dsm.index`, `dsm.notice.*` 6, `dsm.migrate`, `dsm.store.*` 4,
  `dsm.section.show`, `dsm.config.*` 4, `dsm.validate.store/doc/notice/config`, `dsm.git.*` 5; split `dsm.count`.
- **Misnamed by the move (5)**: `dsm.item.ask`, `.answer`, `.wait`, `.question.list`, `.question.show` are
  questions under dsm's implicit noun `item` (`CLI_NOUN=item`): they stay dsm's and are renamed with it (contract below).

### `meta.kinds` and `keeps` (dsm's `package.yml`)

| Entry | Class | To |
|---|---|---|
| `items` (`items/*.md`, `items/*.qa.yml`; fields state, needs, alias, closed) | record | wim, but `items/*.qa.yml` to dsm's `questions` |
| `units` (`units/*.md`, `units/*/*.md`) | record | wim |
| `logs`, `features`, `graphs` | state | wim |
| `decisions` | state | split: ADRs dsm's, units' `D<n>` wim's |
| `docs`, `register`, `stores` | record, record, state | dsm |
| `questions` | state | dsm, made a record kind owning `items/*.qa.yml` |
| `keeps: state [dsm]`, `files: {store: [.anfs/store.yml]}`, `trailers: [Dsm-Item]` | | dsm (wim reads the trailer through `dsm git history`) |

### The ui plugin (`packages/dsm/ui/`, 4,466 lines) and its tests

- **Work, 1,587 lines**: `views/items.rb` (the board), `items_list.rb`, `items_item.rb`, `items_graph.rb`,
  `items_units.rb`, `lib/graph.rb`, `filters.rb`, `sorting.rb`, `lists.rb`, `public/items_controller.js`.
- **Store, 1,787**: `items_docs.rb`, `register.rb`, `items_questions.rb`, `items_search.rb`, `items_refs.rb`,
  `lib/docs.rb`, `notices.rb`, `questions.rb`, `search.rb`, the palette, the css.
- **Shared, 385**: `lib/dsm_ui.rb` (context, carry, the id and unit patterns), `place.rb`, `reads.rb`, `texts.rb`.
- **Split, 707**: `plugin.rb` (one plugin, `items`, holding both rails' entries), `items_waiting.rb` (items
  needing the person, questions, agm's messages), `lib/counts.rb`, and the space page's **Records** section
  (`space.rb`, `space_section.rb`: the store's facts, its open items, the notices in force).
- **Tests**: work `items_test.rb` (82) and `graph_test.rb` (8); store `docs_test.rb` (13),
  `questions_test.rb` (11), `register_test.rb` (10); split `counts_test.rb` (7), `space_test.rb` (3).

### The bats files (`packages/dsm/tests/`)

- **Work, 49 tests**: `aliases.bats` 6, `features.bats` 9, `graph.bats` 8, `records.bats` 17, `write.bats` 9.
- **Store, 61**: `docs` 9, `glossary` 9, `notices` 7, `qa` 11, `refs` 5, `search` 7, `store-migrate` 6, `hooks` 7.
- **Split, 37**: `commands.bats` 19, `index.bats` 8, `counts.bats` 6, `scale.bats` 4; the helpers
  (`helper.bash`, `synth.bash`, `setup_suite.bash`, 426 lines) serve both.

### What does not sort cleanly

- **The index**: one SQLite file whose `items`, `units`, `features`, `afters` tables and FTS are work's
  data and whose `docs`, `questions`, `notices`, `commits`, `links` are the store's; the derived columns
  (blocked, depth, ready) are SQL over `afters`. Resolved in the contract: generic tables, wim derives.
- **Search**: dsm's, but it names the items' and units' tables and their URLs (`/items/<id>`): it reads the
  generic records table instead, its rows typed by the record's type and linked by the type's page.
- **`validate`**: the store's rows (format, ids, refs, git, documents, register, glossary, config) stay; the
  item, unit, catalog, tag, after and decision lints (~250 lines) are wim's. Core's pre-commit already runs
  each kind's `validate --staged` (`lib/anfs/git.sh`), so wim's kinds are checked there with no hook of its own.
- **`migrate`**: the 2.6 step (an alias for every active item) is work's and rws's store is still at
  2.1; the default path moves a store off chorus (`DSM_OLD_TOOL=chorus`, 28 code lines), which all three
  stores have done.
- **`count`**: WAITING (items with `needs: person`) is wim's, QUESTIONS and NOTICES dsm's; the ui's Work
  count adds them.
- **The commit-msg check**: dsm's (it checks the trailer block, a store keep); the warning at `set
  state=done` when no commit names the item moves with `update`.
- **Questions**: the person kept them in dsm "since they work on any document", but today they are an
  item's only (`items/<id>.qa.yml`, the items kind's glob, `_qa_open`). Step 1 makes them dsm's record kind
  and lets `ask` take any record with an id; the files stay where they are.
- **`show` and `decision list`**: each reads both halves; each splits into dsm's (a record, an ADR) and
  wim's (an item's progress and graph, a unit's catalog, units' `D<n>`).
- **`create --attach`**: a research, review or findings document, written by an item command; it becomes
  `dsm doc create --type research|review|findings --attach <id>`.
- **The ui's Records section**: one section with the store's facts, open items and notices; it becomes
  dsm's "Docs store" section and wim's "Work" section on a space's page.

## 2. The contract

What the moved code does to files today: it writes a new `items/<id>-<slug>.md` (a fresh id, an alias,
`generated:`), sets and removes front-matter keys (`_fmt_fm_set`), edits the body (a `## Log` line, a
plan's sections, a unit's generated `## Items` block, a catalog row), writes two records in one commit
(an item and its unit), and reads the index, git's history by `Dsm-Item:`, the branches named for items
and `.anfs/store.yml`'s `priorities` and `planned`.

**Exists as dsm commands** (renamed by the noun below, no other change):

- Read one: `dsm show <ref> --json` (fields, body, sections, files, documents, refs, backlinks), as `dsm record show`.
- History by trailer: `dsm git history list [<id>...] [--trailer K=V] --json` (every commit with its ITEMS),
  `dsm git diff`, `dsm git status`.
- A document by type: `dsm doc create --type <t> --from -` (rsm, cxm and vrm use it); search; refs; store settings
  (`dsm store show --json`).

**New in dsm** (the store layer's generic calls, on any declared record type):

1. `dsm record create --type <t> --from - [--slug s] [--commit -m --items ids]`: dsm places it by the type's
   declaration, gives the id and the alias, writes `generated:`, checks the front matter against the type's
   fields; `--json`: id, alias, path, url, commit.
2. `dsm record update <ref> [k=v | k=]... [--body-from -] [--if <blob>]`, and `dsm record commit <ref>... -m
   --items ids`: front matter set and removed, the whole body replaced (wim edits the text: log lines, plan
   sections, the generated block, catalog rows; `--if` refuses a stale read), several records in one commit.
3. `dsm record list --type <t> [--where k=v,v]... [--fields a,b] [--limit --offset] --json`: a query by the
   type's declared fields, from the index, its rows the front matter as `fields`.
4. `dsm git branch list --json`: the store's repos' branches and the ids they name (progress's `active`,
   and `state=done`'s refusal while a branch is unmerged).

**The index** becomes generic: a `records` table (type, id, alias, path, title, fields as JSON, body for
FTS), the `after:` edges as a declared link field in the `links` table; the derived columns (blocked,
depth, ready, unblocks) and progress are wim's code over `record list` and `git history`
(`graph.sh`'s `_gr_from_items` path exists already). `bench/` gates it: `wim list` within 2x of today's
`dsm list` (0.2 s for 588 items).

**How wim declares its kinds** (its `package.yml`, today's `meta.kinds` with four new keys, read by core's
`lib/anfs/kinds.sh`):

```yaml
kinds:
  - name: items
    class: record
    noun: item
    files: ["items/*.md"]
    fields: [state, needs, alias, closed, kind, unit, after, priority, assignee, verified]
    store: dsm                                  # the store layer keeps the files
    place: "items/{id}-{slug}.md"               # where dsm writes a new one
    id: prefix                                  # dsm's id: the store's prefix and a hash
    alias: {while: {state: [draft, ready]}}     # dsm gives and frees a word by this rule
    links: [after]                              # fields holding ids: the index's links
  - {name: units, class: record, noun: unit, files: ["units/*.md", "units/*/*.md"], store: dsm, place: "units/{name}.md", id: name}
  - {name: logs, class: state, noun: log}
  - {name: features, class: state, noun: feature}
  - {name: graphs, class: state, noun: graph}
```

**The ownership check** (`lib/anfs/ownership.sh`) still holds with one rule: a record kind with `store:
dsm` has its **files** kept by dsm and its **fields** by its tool. dsm's code names no kind's path or
field literally (it reads both from the declarations, so no hit), and wim's code names no path (it
calls dsm) and owns the field writes it hands dsm. dsm's own kinds become `docs`, `register`,
`questions` (`items/*.qa.yml`, a record), `decisions` (ADRs) and `stores`.

**Ids and aliases belong to dsm's store layer**, declared by the type. Ids are the store's namespace
(shared with notices, the prefix `.anfs/store.yml`'s, refs across stores resolved by prefix in `refs.sh`),
and every dsm command that takes a ref (`show`, `ask`, `git history`, `search`) resolves an alias with
core's word list; the type's `alias.while` tells dsm when a word is held, so dsm never knows "active".

**dsm's implicit noun** becomes `record` (`CLI_NOUN=record`), the developers' glossary's word for "what a
tool or an agent writes into a document store": `dsm show`, `dsm list`, `dsm ask` read any record, and their
methods are `dsm.record.show`, `dsm.record.list`, `dsm.record.ask`. wim's noun is `item`: `wim list`,
`wim create`, `wim show`, `wim update`/`set`, `wim log create`, `wim promote`, `wim verify`, `wim unit
list|render`, `wim feature list`, `wim graph show`, `wim decision list`, `wim count`, `wim validate
item|unit`; methods `wim.item.*`, `wim.unit.*`, `wim.feature.list`, `wim.graph.show`.

## 3. Callers

Found with `rg -L` across the space and the other spaces (the work commands, `dsm.item.*` and the other work
methods; the store commands counted apart). Files / occurrences of work calls:

| Repo | Work | Main patterns, and what else changes |
|---|---|---|
| kernel, packages | 8 / 20 | cxm `context.sh` 6 (`dsm list --json --repo`, the context text it writes), rsm `facts.sh` 5 and `report.sh` 1 (`dsm list --at`, `dsm unit list --at`), vrm 4, agm 3 (the start hook's example `{run: dsm list --state ready}`, `coordinator.md`) |
| kernel, `distro/` | 6 / 9 | comments and examples in `cli.sh`, `methods.sh`, `tool.sh` (`dsm list` as `dsm.item.list`), `words`, `bench.sh`, `bin/anfs` |
| kernel, skills | 5 / 44 | dsm 29 and `method.md` 5, orient 7 (`unit list`, `decision list`, `list --up`, `--needs person`), cxm 2, anfs-tool 1 |
| kernel, docs | 8 / 45 | `AGENTS.md` 10, `docs/guides/dsm.md` 14, `architecture/signals-events-work.md` 3, `guides/agents.md` 1, the digest report's prompt 1 (releases' `perf.tsv` and `0-51.md` are history: unchanged) |
| kernel, ui and fleet-ui | 3 / ~140 | the vendored SDKs' `generated/tools/dsm.rb` and `tools.rb`; the ui's `jobs_test.rb` (`dsm.item.update`), its README, the manifest's `/admin/items/waiting` |
| kernel, tests naming dsm's kinds | 8 files | core `resolve`, `source`, `registry`, `system` bats, wsm `reserved.bats`, the ui's `organizations_test.rb` and `plugin_test.rb`, `tests/ownership.bats`; `stacks/system` and `stacks/bus` install anfs/dsm and its skill (wim added) |
| sdk | ~40 / ~200 | the schema's 49 dsm methods, `generated/tools/dsm.rb`, `tools.rb`, 8 ruby test files (~53), the ui-kit's `rpc_test.rb` 8, README 8 |
| extensions | 4 / 10 | project-eval 8 (`create --kind plan --needs person`, `unit list`, `feature list`, `unit render`), bug-fix 2 (`log create`, `set state=done`), domain-modeling 1 (`decision list`), the claude agm hook's comment (`dsm verify`) |
| anfs/anfs | 3 / 3 | lifecycle tests' and `LIFECYCLE.md`'s comments (`dsm new`); the spaces' AGENTS.md none; `space.yml`'s `dsm:` block stays |
| runtime | 8 / 14 | `dsm new` as the harness rules' example write: `harness.go`, two tests, three goldens, README, CHANGELOG |
| the anfs document store | 3 / 10 | `README.md` 7, `BACKLOG.md` 2, `records/026wmf03oc-roda-apps.md` 1 (items' own text unchanged: records) |
| `~/.config/agents/AGENTS.md` | 1 / 1 | "the item's alias, dsm's one word" (rjayroach/anfs's `agents-conf`: the person's to change) |
| events, website | 0 | no `item.*` event types |
| cnfs/technical (listed only, tier 3) | docs 2 / 5; partitia 10 / 70; testbed 6 / 12 | `docs/AGENTS.md` and `README.md` (`create`, `promote`, `set`, `unit render`, `feature list`); partitia's `anfs` engine's Item, Question and Document models over `dsm.item.list/show/create/update/ask/answer` and `dsm.item.question.list` (37 refs in tests); testbed's anfs-console (`writable!("dsm.item.update")`, `"dsm.item.answer"`, `fake_anfs.rb`). Both load the SDK through `~/.local/share/gems/anfs-sdk` (a link to `sdk/ruby`), so they break at the landing |

About 50 files and 160 work calls in anfs's repos, the SDK's RPC on top; cnfs's 18 files are the person's.
The main patterns: `dsm list` (with `--json`, `--up`, `--at`, `--unblocked`, `--needs person`), `dsm create`,
`dsm set`/`update`, `dsm unit list|render`, `dsm log create`, `dsm show` of an item, and `dsm.item.*`.

- **`dsm show <file> --front-matter`** of a document (rsm `report.sh`, vrm `release.sh` and `vrm`, cxm
  `context.sh`) stays dsm's: `dsm show` reads any record (contract), so these four do not change.
- **rsm reads items and units itself**: `_rs_docs_facts` runs `git diff` on the store's `*.md` and finds
  decisions by a regex, sorting paths by `dsm list --at` and `dsm unit list --at`; it changes to `wim list
  --at` and `wim unit list --at`, and its file reading is a finding for the layering's review.
- **Tests in other packages drive items**: rsm's `helper.bash` sources dsm's test helper and writes
  items and a unit with a `### D1.` decision; cxm's and vrm's load rsm's. The item helpers move to wim's
  `tests/helper.bash`, which rsm's sources.
- **Questions' methods** (`dsm.item.ask`, `.answer`, `.question.list`) become `dsm.record.*`: the ui's
  questions pages, partitia's Question model and testbed change with them.

## 4. Skills

The **dsm skill** splits in two. The dsm skill keeps the store: finding stores (`dsm store`), reading any
record (`dsm show`, `dsm search`, `dsm list --up`), documents and attachments, questions for the person,
the register, commits carrying `Dsm-Item:`, links and `dsm validate`; its description loses items and
units. A new **wim skill** (kernel `skills/wim`) takes items (kinds, states, `after`, `needs: person`,
aliases), units, the catalog, logs, `promote` and `verify` (the person's), and `references/method.md` (how
a plan is sized and written). The orient, agm, bug-fix, domain-modeling and project-eval skills change
their commands and name both skills where they now name dsm.

## 5. The job

One `agm job` (`wim`), worktrees in kernel, sdk, extensions, anfs/anfs, runtime and docs; small commits,
each with `Dsm-Item: <this item>`; one landing (`agm job merge wim`, `merge: person`), so no caller ever
sees dsm without its work half and wim not yet there; push is the person's.

1. **Core** (kernel `distro/lib/anfs`): `kinds.sh` reads `store`, `place`, `id`, `alias`, `links`;
   `ownership.sh`'s files-and-fields rule. Tests: `packages/core/tests` kinds' file, `tests/ownership.sh`,
   `tests/layering.sh`.
2. **dsm's generic layer**: `dsm record create|update|commit|list`, `dsm git branch list`, the generic index,
   ids and aliases from the declarations, `questions` as a record kind, `ask` on any record; dsm still
   declares items and units at this commit, so its suite passes unchanged. Tests: `bats packages/dsm/tests`.
3. **wim** (kernel `packages/wim`, layer agents, depends on core and dsm): bin, `lib/wim/` (items, write,
   graph, units and catalog, lints, count), the kinds moved from dsm's `package.yml`, the work bats moved
   (49 tests and the work halves of the 37), the ui plugin `packages/wim/ui` (Items, Board, Waiting on you,
   a unit's and an item's pages, the space page's Work section; anfs-ui-page skill). Tests: `bats
   packages/wim/tests`, its ui tests, `anfs tool validate wim`.
4. **dsm without the work half**: the code above deleted, `CLI_NOUN=record`, the questions' methods
   renamed, `count` and `decision list` split, its ui keeps Documents, Register, Questions, Search and
   the space page's Document store section. Tests: `bats packages/dsm/tests`, its ui tests, `anfs tool validate dsm`,
   `tests/ownership.sh`, `tests/calls.sh`.
5. **The SDK, same merge**: `bin/export-schema` with wim's methods, `bin/generate` (`generated/tools/wim.rb`,
   dsm's rewritten), its drift test; then `containers/ui/bin/vendor-sdk` and fleet-ui's vendored copy in
   kernel. Tests: the sdk's ruby suite, the ui's and fleet-ui's plugin tests.
6. **Callers** (section 3), each repo's own commit, with `stacks/system` and `stacks/bus` installing wim
   and its skill. Tests: rsm's, cxm's, vrm's and agm's named bats files, core's `resolve`, `source`,
   `registry` and `system` bats, wsm's `reserved.bats`, runtime's `go test ./...` for the harness rules.
   cnfs's partitia, testbed and docs are the person's, changed at the landing (tier 3).
7. **Skills** (section 4) and the docs: dsm's README and FORMAT.md's command lines, wim's README, the
   glossaries' entries for wim (domain-modeling skill), the anfs space's AGENTS.md.
8. **Checks before the landing**: `dsm validate` and `wim validate` on the anfs, cnfs and rws stores (read
   only) give the same rows as today's `dsm validate`; `bench/run` within the gate; the ui checked headless.

Tests run with `/opt/homebrew/bin/bats` (the mise shim hangs), under `timeout` and `</dev/null`, in a temp
HOME; never the live ui, anfsd or nats (their restart after the landing is the person's).

## 6. Size and risks

**Size**: XL. About 3,100 lines move and 1,100 split, 600-900 new (the record calls, the generic index,
the declarations), 1,600 ui lines move, 86 bats and 90 ui tests move or split, and the callers above;
two or three days of agent work in one job.

- **The index's speed**: the derived graph leaves SQL for wim's code; the bench gate stops the landing
  if `wim list` is more than 2x slower, and a wim cache in its own state is the fallback.
- **Other agents in the same files**: paging in `dsm list` and `table.sh`, the REST core in kernel core and
  the SDK; the job rebases often and lands after them.
- **cnfs**: partitia's and testbed's callers break at the landing until the person changes them (cnfs is
  tier 3); listed in section 3 for one change of theirs at once.
- **The vendored SDKs** (ui, fleet-ui) drift if one is missed; the drift tests catch it.
- **The ownership rule** is looser for dsm (it may write any `store: dsm` kind's files); held by dsm
  naming no path or field literally, which `tests/ownership.sh` checks.

Asked (answered below):

1. The name: **wim**, the work item manager, its noun `item`, a package in kernel (`anfs/wim`) beside
   dsm. Rec: yes.
2. Ids and aliases stay in dsm's store layer, each type declaring them (`id:`, `alias: {while: ...}`),
   since every dsm command resolves refs and notices share the ids. Rec: yes.
3. dsm's generic calls take the glossary's noun `record` (`dsm record create|update|commit|list`, dsm's
   implicit noun, so `dsm show`, `dsm list` and `dsm ask` read any record, `dsm.record.*`). Rec: yes.
4. The ownership rule: a record kind declaring `store: dsm` has its files kept by dsm and its fields by
   its tool; dsm names no kind's path or field in its code. Rec: yes.
5. The index made generic (records, fields, links) and wim deriving the graph and progress in its own
   code, gated by the bench at 2x; a cache of wim's only if the gate fails. Rec: yes.
6. Questions become dsm's own record kind (`items/*.qa.yml`, the files unmoved) and `dsm ask` takes any
   record with an id. Rec: yes.
7. Delete, not move, `dsm migrate`'s chorus path (all three stores are off it) and its 2.6 alias step,
   after you run `dsm migrate --to 2.6` in rws's store (still at 2.1) before the job. Rec: yes.

**Decided:** (the person, 2026-12-26) yes to Q1-6, as recommended. Q7 is open: the person looks
at rws's store (its migration to 2.6) later.

**Decided:** (the person, 2026-12-26) Q7 go: rws's store migrated to 2.6 by the coordinator (rws/docs
f63b0a3, its unit lists rendered ba90306; old head 58a5bac; dsm validate clean; not pushed), so the
chorus path and the 2.6 alias step are deleted in the job.

Q8. Asked (answered below): two new verbs in core's `lib/anfs/verbs`, `commit` and `resolve` (dsm's
`record commit`, a tool's own commit of what it wrote through the store layer; `record resolve`, an
id or alias to its record): the grammar wants a command's last word a verb. Rec: yes.

**Decided:** (the person, 2026-12-26) Q8 yes: `commit` and `resolve` join core's verbs.

Q9. Asked (answered below): the landing (`merge: person`) in the order the log gives. Rec: yes.

**Decided:** (the person, 2026-12-26, through the coordinator) Q9 go: land it.

Q10. Asked (answered below): the cnfs changes (tier 3), the patch the job wrote. Rec: yes.

**Decided:** (the person, 2026-12-26, through the coordinator) Q10 go: sent to cnfs/technical's
coordinator (agm message a5ad98c5; the patch at `~/.local/share/anfs/work/wim-cnfs.patch`) to apply
on branches and fast-forward, no push.

## Log

### 2026-12-26

- Landed (ff-only, not pushed): sdk 25d8038, kernel a53afb62, extensions 2d818ac, anfs/anfs f4eb7e2,
  runtime 34a03ca, docs (this commit); nozzle-src 5915396e on the kernel. Old heads in the
  scratchpad's old-heads.txt: sdk cfd6a42, kernel 7e082e14, extensions af12d36, anfs/anfs 7966bb3,
  runtime 9280fc3, docs 3e03242.
  After: the schema exported from the installed tools (sdk 25d8038; DriftTest passes) and vendored
  into ui and fleet-ui; wim and its skill installed, dsm reinstalled, the ui restarted. Fixed on
  the way: dsm's ui plugin's `:item_id` matcher kept wim's plugin from loading (now `:record_id`);
  the index and the store's version did not follow the record types, so stores indexed before wim
  was installed said 0 items (now the types are in both, with a test). dsm 94/94, wim 65/65.
  dsm validate + wim validate: anfs 0 fails; cnfs clean (186 records, 27 documents; 21 units, 165
  items); rws clean (20 records, 3 documents; 6 units, 14 items). Left for the person: push.
- The job built on branch wim in six repos; handed back to the coordinator, not landed
  Branches `wim` (not landed, not pushed): kernel (main..wim), sdk, extensions, anfs/anfs, runtime, and
  this document store's. Landing order, each `git rebase main` then `git merge --ff-only`: sdk, kernel,
  extensions (its main moved: rebase), anfs/anfs, runtime, docs; nozzle-src (995fcb15) right after.
  3e741e07 (sources from `wsm ls --json`) lands with it.

  - Checks: dsm and wim suites green; callers' files (rsm, cxm, vrm freeze, core resolve, source,
    system, wsm reserved, tests/ownership) green but main's known fails (resolve 31, system 6, wsm
    reserved.bats). tests/ownership.sh, layering.sh, calls.sh pass. SDK rake test: only DriftTest
    (against the installed anfs, until it is installed). Runtime go tests pass. The ui's and the
    plugins' Minitest not run (no ui bundle on this host).
  - dsm validate + wim validate on the anfs, cnfs and rws stores: the same findings as main's dsm
    validate; the clean row is one per tool now.
  - Bench (ms, 1k/5k/20k; gate 2x main's dsm): list 249/349/673 (734/2524/14756), a page 231/273/414
    (472/558/1524), show 504/555/866 (1014/1076/1408).
  - The SDK's schema was spliced from the job's tools (no installed anfs): run bin/export-schema and
    bin/generate after install; vendor it again into the ui and fleet-ui if the sdk is rebased.
  - cnfs (tier 3, not written): partitia's anfs engine, testbed's anfs-console and cnfs/technical/docs
    call wim.item.* and dsm.record.*; the patch is the coordinator's hand-back.
  - Left: dsm's `[lint: migrate]` and the old settings file's read name `dsm migrate`, whose path is
    deleted (Q7); dsm still names items/ and units/ in `_fmt_load`, refs, the index, qa.sh, search.
