---
type: document
kind: research
created_at: "2026-12-28T16:16:58+08:00"
description: "No-go on Backlog.md as a live backend: it breaks Quire's own core on ids (reuse, renames, case, dotted subtasks), most of a Quire item would sit in a blob its tools never show, and it changes weekly with one maintainer; go narrower: Quire written down, wim export|import for Backlog.md, the contract kept for a remote system with a user."
generated: {by: claude-code, at: "2026-12-28T16:12:43+08:00"}
---

# Research: Evaluate: river's Quire contract against Backlog.md 2.1.1 and our code (critical)

For [trowel (anfs-l6q2n)](anfs-l6q2n-evaluate-river-s-quire-contract-against.md), the critical eval
of [river (anfs-wlhl8)](anfs-wlhl8-wim-s-task-contract-capabilities.md) and its
[research](anfs-wlhl8-wim-s-task-contract-capabilities.research.md). Read 2026-12-28; nothing
installed or run.

- **Backlog.md**: the scratch clone at `v2.1.1` (cd360817), read and `git log`ged, never run. File and
  line below are that tree's. Its own `backlog/` (Backlog.md tracks itself with Backlog.md) is used
  as a real project: 362 tasks, 755 completed, 55 archived, 16 drafts (1,188 records).
- **Ours**: kernel at 5f02bda4 (`packages/wim`, `packages/dsm`, `packages/rsm`, `packages/agm`,
  `containers/ui`), the sdk clone, the docs store (`wim list --json`: 990 items).
- **Baseline**: lamb (anfs-gbdqc) and its research; farmer (anfs-ha6fp) and FORMAT.md 6 (its "no
  adapter until a project adopts a tool, ... maintenance with no user", 2026-12-19, reversed by lamb).

## 1. Ids: Backlog.md cannot hold Quire's core

River's Quire core says an id is "unique in its store, never changed, never reused" (river, Spec
table, `id`), and "a format that cannot hold the core is no task backend" (river Q2). Backlog.md
breaks it four ways, each by design:

| How | Evidence | River's answer | Why it does not hold |
|---|---|---|---|
| Reused after delete | `backlog task delete` "releases its ID ... so a later task can receive it" (`CLI-INSTRUCTIONS.md:180`, `:198`) | Q11: no format removes in phases 1-2 | Q11 binds wim only. The person deleting in Backlog.md's own ui (B8's point) reuses it; every old `Dsm-Item: TASK-12` then counts for the new task |
| Renamed on a collision | "If two records claim one task ID, `backlog doctor` reports the pair and `--fix` gives one of them a new ID" (`CLI-INSTRUCTIONS.md:200`); `src/core/duplicate-task-repair.ts` is 1,134 lines; 55 commits of its history name duplicate or reused ids (`git log -i --grep`) | none | Counters collide across clones on other hosts (fleet's case) when a push has not been fetched; `remote_operations` (default true, `src/constants/index.ts:79`) narrows the window by a `git fetch` before each allocation (`src/core/backlog.ts:1416-1450`), it does not close it |
| Renumbered on promotion | drafts are `draft-<n>`, a new id when promoted (river's research part 2) | wim never makes drafts | The person promotes drafts in Backlog.md's ui; an existing project has them (16 in Backlog.md's own) |
| Case and shape | ids normalised upper case (`TASK-8`, `src/test/cli-task-view-edit.test.ts:806`; `saveDraft`'s comment, `src/file-system/operations.ts:1652`), file names lower case with spaces (`back-1000 - Title.md`, `operations.ts:1141`, `prefix-config.ts:435-437`), subtasks dotted (`task-5.2.1`, `prefix-config.ts:163-175`): 151 of the 1,188 records | Q10: a store declares its pattern | dsm reads `<id>.` and `<id>-` after an id as an attachment's or a slug's start (`format.sh:205`, `:1213`, `records.sh:258`, `docs.sh:84`, `index.sh:735`: `^($FMT_ID_PAT)([-.]|$)`): `task-5.1` is read as `task-5` plus an attachment. Every default project's prefix is `task`, so 2.11's "its prefix says which store" stops working with the second one |

Also unprovided for: `task-1000` and up match our grammar today (`[0-9a-z]{4,8}` takes `1000`) while
`task-999` does not, so prose scanning (`FMT_ID_PAT`, `format.sh:22`) half-works on Backlog.md ids,
which is worse than not at all.

## 2. What the id grammar costs (attack 4)

| Where | Count | Cite |
|---|---|---|
| dsm's `FMT_ID_RE` / `FMT_ID_PAT` | 2 definitions, 26 uses in 7 files | `format/format.sh:21-22` (12 lines), `refs.sh` 7, `records.sh` 3, `notice.sh` 2, `index/index.sh` 2, `docs.sh` 1, `glossary.sh` 1 |
| wim's `WM_ID_RE` / `WM_ID_PAT` | 2 definitions, 4 uses | `wim.sh:26-27`, `:418` (`_wim_trailer_key`: progress), `lint.sh:49`, `:196`, `items.sh:218` |
| The grammar copied as a literal | 8 more | `dsm` bin `:612` (`CLI_GIT_RECORD_MATCH`), `wim/lint.sh:363`, `rsm/facts.sh:252`, `rsm/report.sh:628`, `:630`, `stores.sh:393` (the prefix), wim's ui `lib/wim_ui.rb:14` (`ID_PATTERN`, its routes' matcher), the ui's `views/events.rb:502` |
| The file layout `items/<id>-<slug>.md` | at least 4 | `refs.sh:167`, `format.sh:793`, `wim_ui.rb:18` (`ITEM_FILE`), wim's `meta.wim.kinds` `place:` |
| The ui's other fixed vocab | 2 | `wim_ui.rb:11-12`: `STATES = draft ready done dropped`, `PRIORITIES = 0..4` |
| `Dsm-Item:` | 30 non-test kernel files, 5 sdk and vendored files | `rg -l Dsm-Item` (dsm, wim, agm `job.sh:1149-1162`, rsm, cxm, `distro/lib/anfs/ownership.sh`, the generated sdk tools) |
| ui pages using the id pattern | 28 lines | `rg ID_PATTERN\|ITEM_FILE\|matcher` in `packages/wim/ui` |
| RPC methods taking an item | 22 `wim.*` of 66 `wim.*`/`dsm.*` | `sdk/schema/anfs.openrpc.json` |

So "ids by the store's pattern" is about 45 code sites in five packages and two Ruby apps, plus the
case rule (ours lower case only), the `.` separator, and file names with spaces in a bash code base
of 13,900 lines (`wc -l` of wim's and dsm's bin and lib). River sizes it 4-6 days; *unsure*, but the
`.` collision alone touches the attachment grammar (FORMAT 2.9.3) and 2.10's `<id>.qa.yml`.

## 3. Conformance by blob (attack 1)

**Our store in Backlog.md's ui.** By `wim list --json`: 440 draft, 95 ready, 421 done, 34 dropped;
414 plans, 187 ideas, 212 tasks, 177 bugs.

- 440 of 535 open items (82%) are draft: in the extension, so on Backlog.md's board they are To Do,
  like the 95 ready ones (river part 5, research part 3 `state`).
- 601 of 990 (61%) are plans or ideas: not in the default types (`DEFAULT_TASK_TYPES`,
  `src/constants/index.ts:66`; a type is refused on a write unless configured, `backlog.ts:1607-1617`),
  so their kind is in the extension and the type left empty.
- The alias, unit, needs person, closed, repos, generated, verified, the typed questions: all in the
  extension, which is never in its JSON (`src/formatters/json-output.ts:60-135`), terminal ui or
  browser (BACK-747's notes).
- The body: our `## Spec`, `## Plan`, `## Log` sit outside its blocks. Its JSON and plain view give
  the blocks (`description`, `implementationPlan`, ...; `CLI-INSTRUCTIONS.md:289`), not `rawContent`
  (`json-output.ts` uses `rawContent` only for decisions and documents, `:474`, `:488`). *Unsure*
  (not run): the task view shows an empty Description for every item wim wrote.

What the person sees there: a title, To Do or Done, maybe labels. B8 asks whether that "feels like
anfs on ours"; it cannot feel like anfs on theirs.

**A real Backlog.md project in our ui** (the adoption user, lamb's Spec: "anfs is a place where you
can run backlog.md projects"). Its own 1,188 records: Acceptance Criteria 969 (82%), Definition of
Done 772 (65%), Implementation Plan 766, Implementation Notes 785, Final Summary 723 (61%), subtasks
151 (13%), milestone 33, reporter 39, comments 14 (1%), questions 10. None of AC, DoD, final summary,
subtasks or parent, due date, reporter, ordinal, modified files or decisions is a Quire field (river
Spec table). Lamb Q2's "the contract is the union" is not what river writes: river's table is
Quire's fields, and the mapping is one way, Quire into Backlog.md (research part 3 has no reverse
table). A Backlog.md user reaching wim gets their checklists as opaque body, their types (`feature`,
`chore`) with no Quire kind (Quire core: "one of the store's item kinds"; the store's own kinds wait
for venture's round), their drafts with ids that change. Gate B never tests this user: B1-B8 run on
our data converted (kelp), not on a project from the wild.

## 4. The mapping, row by row (attack 2)

Rows of river's research part 3 checked against the source. **ok** confirmed; **wrong**; **optimistic**.

| Row | Verdict | Evidence |
|---|---|---|
| id | optimistic | Also renamed by `doctor --fix` and promotion through its own ui, normalised to upper case, dotted for subtasks (part 1 above) |
| alias, unit, needs, closed, repos..., generated, verified | ok (ext) | Invisible to its tools, as the row says |
| title | optimistic | Its titles have no 100-character limit: a task made in its ui can break Quire's core rule (`title` ≤ 100) on read; the file is renamed on a title change (`operations.ts:1184-1186`; BACK-813, 5e678e5f) |
| kind | ok, understated | 61% of our items land in ext (part 3); the reverse (its `feature`, `chore`, `enhancement`, `docs`, `spike`) has no Quire kind |
| state | optimistic | Draft as ext hides 82% of our open items as To Do |
| category, dropped | optimistic | Off-board tasks (`completed/`, `archive/tasks/`) are read only to its CLI: "`backlog task edit` on one fails" (`CLI-INSTRUCTIONS.md:194-196`). Q8 (c) writes its own fields through the CLI, so after `backlog cleanup` no done or dropped item takes a log entry, an answer or a field change without a restore (which moves the file) |
| body | optimistic | Our headings outside its blocks; every comment write collapses blank lines in the whole body (`updateCommentsContent` → `stripCommentsSection` → `collapseBlankLines`, `structured-sections.ts:1423-1433`, `:140`); a description holding a `## ` heading can make an edit refuse ("Cannot replace ... without section markers", `:899-917`) |
| version | ok, but new | The revision and `--revision` (`src/utils/revision.ts`) were added on 2026-12-27 (657f8a0d, BACK-1170), the day before 2.1.1: river's `atomic` rests on a one-day-old feature |
| after | ok, plus | Its dependencies are checked to exist on a write (`backlog.ts:2745`, `:3100`, `:3112`), so a stale `after` written through the CLI is refused |
| blocked (derived) | **wrong** | The research says its rule is "the same as ours". Ours: an entry is satisfied when its item is done **or dropped** (FORMAT 7.1). Theirs: "a dependency on an off-board task counts as satisfied only when that task is in the final status" (`CLI-INSTRUCTIONS.md:194`): a dropped (archived) dependency blocks. The person sees two answers to "can it start" |
| epic | ok | milestone |
| tags, priority, created | ok | |
| assignee | optimistic | Its assignee is a claim (`--take-over`, `checkAssignment`, `backlog.ts:3585`); ours unused (0 items) |
| log | optimistic | Comments through the CLI take today's date (`createdDate: formatUtcTimestamp()`, `src/cli.ts:3255`), so a log's dates are lost unless dsm writes the block itself (bending Q8 c further); "standalone '---' lines are reserved" (`cli.ts:3244-3246`); append-only (`CLI-INSTRUCTIONS.md:184`) where ours is newest first; and comments are used on 1% of its own tasks: our log lands in a feature its users do not look at |
| questions | optimistic | Its questions have no state but answered or not (`task-questions.ts:16-51`: `answers[]`, empty is open): our `withdrawn` shows in its inbox as waiting, `discuss` as answered. Its block's format changed in 2.1.0 (dd7ab560, 2026-12-26: several answers per question) |
| attachments | **wrong** (pessimistic) | `documentation` takes "ID, URL, or path" (`cli.ts:1832`), not only its documents' ids; but where the file lives is still unsolved: not beside the task (the `<prefix>-*.md` glob) |
| refs | ok | |
| commit per write | ok | `auto_commit: false` in its own config |
| path | ok | |

## 5. Fragility (attack 3)

- **Cadence** (`git log --tags --simplify-by-decoration`): 71 tags in 2026; 20 in the last 90 days;
  nine from 2.0.0 (2026-12-19) to 2.1.1 (2026-12-27). 527 commits in 90 days, 500 of them by one
  author: the bus factor is one.
- **Breaks in the last nine days**: 2.0.0 moved finished tasks from `archive/tasks/` to `completed/`
  and rewrites a project on its first command, without asking (`MIGRATING-TO-2.0.md`, "First use");
  2.0.0-2.0.1 wrote HTML into agent instructions, fixed in 2.0.2 (same file); 2.1.0 changed the
  questions block and the JSON schema to 3 (dd7ab560); 2.1.1 added the revision check (657f8a0d).
  99 commits between 2.0.0 and 2.1.1, nine of them in `src/markdown/`.
- **Churn on what river depends on**, commits in 90 days: `file-system/operations.ts` 52,
  `markdown/parser.ts` 25, `serializer.ts` 13, `structured-sections.ts` 9, `frontmatter.ts` 8,
  `core/upgrade-v1.ts` 7, `task-questions.ts` 5.
- **The key-keeping**: confirmed in code (`frontmatter.ts:88-128`, `:130-221`; `serializer.ts:132`;
  `operations.ts:1150-1187`, `:1643-1655`) and untested: 305cf212 (2026-12-10) deleted
  `task-frontmatter-preservation.test.ts` (271 lines then; 303 when 7b9112cc added it) and
  `content-frontmatter-preservation.test.ts` (331). The nearest test left checks owned keys only
  (`cli-task-view-edit.test.ts:775-813`). Its upgrades already rewrite top-level keys they once did
  not own (`project:` to a label, a document's `tags:` to `labels:`, `upgrade-v1.ts:150-176`).
- **How often an upgrade would break us**: *unsure*, no history to measure. On the record above, a
  change touching the task file, its blocks or its folders lands about weekly; at 1.4 releases a
  week, re-recording the fixtures and re-running B2 is a standing chore, and a pinned binary means
  the person's own Backlog.md (brew, npm) drifts from ours within days.
- **Side effects of running it**: reads and every id allocation `git fetch` from `origin` by default
  (`backlog.ts:1416-1450`): network in our write path and in the sandbox run; opening its terminal
  ui or browser refreshes "outdated Backlog sections in `AGENTS.md` and `CLAUDE.md`"
  (`MIGRATING-TO-2.0.md`, "Agent instructions"), files agm's guard covers in a space; `backlog init`
  offers to add them.

## 6. Gate B (attack 5)

| Criterion | Measurable | Can pass while the idea fails |
|---|---|---|
| B1 full fixture, no core field lossy | yes | yes: kind and `state: draft` are in the extension, which is "held, not lossy", so a blob passes |
| B2 its own edits keep the extension | yes | yes: only against 2.1.1; says nothing of 2.1.2 |
| B3 its tools open the project, no rewrite | yes | yes; does not ask what they show |
| B4 consumers unchanged "but the capability facets" | partly: "but the facets" is open-ended; rsm's and the ui's `events.rb` copies are outside wim, dsm and the package | |
| B5 our store passes as before | yes | yes |
| B6 `Dsm-Item: TASK-<n>` counts | yes | yes: never tests a deleted, renamed or promoted id |
| B7 no CLI read; ≤ 2x time; "small enough" | the first two; the third is not a criterion | |
| B8 the person's feeling | no | it is the only one that asks the question |

B1-B7 test plumbing; B8 alone tests value. Missing: a real Backlog.md project (its own `backlog/`, a
copy) read through wim; the next upstream release re-run with no code change; a delete-recreate and a
`doctor --fix` with a trailer already pointing at the old task.

## 7. Effort (attack 6)

River's rows sum to 21-33 agent days (4-6.5 weeks), consistent with its 4-6. Left out:

- the reverse mapping (Backlog.md's own fields into Quire, or a rule that they stay body);
- the ui's capability facets (no row; risk 7 names it);
- rsm's, the dsm bin's and the ui's `events.rb` copies of the grammar; the `.` separator; spaces in
  file names; upper case;
- a package to pin a Bun binary (the rules forbid installing by hand), and its `remote_operations`,
  `check_active_branches` and `config.yml` settings (who writes `config.yml`: unsaid);
- a fake `backlog` faithful enough for B2's commands (status, archive, restore, cleanup, rename,
  comment, answer), or recording them, which needs the binary run;
- per-release upkeep at about 1.4 releases a week.

*Unsure*: 7-10 weeks for phase 1, then upkeep.

## 8. The alternative (attack 7) and Quire alone (attack 8)

**Quire in the repository only, `wim export|import` to Backlog.md** (spectrum's second half):

- Lost: live two-way use (editing in Backlog.md's terminal ui while wim reads the same files).
  That is the one thing a live backend gives, and the thing the person liked was the terminal ui,
  which emblem (anfs-hobec) and lamb's lifts (elk, anfs-m8uj0) address on our side.
- Not needed: the id grammar in dsm, wim, rsm, the ui and the trailers (export maps our ids into
  Backlog.md's and keeps ours in its file; import gives them ours); capability facets; Q8's two
  writers; the extension's survival through its edits (import reads whatever is there; what is lost
  is lost once, visibly, in the import's report).
- Import is the adoption direction (a Backlog.md user moving in), which a live backend does not test.

**The contract for a remote system** is a different case: a team's Jira cannot be exported and
forgotten; there the contract, the capabilities, the `partial` write and the id pattern earn their
keep, and the person has named the user (existing Jira installations, lamb's log). But no such
installation is named, and FORMAT 6's reason ("maintenance with no user") applies until one is.

**Quire as a definition** holds up, but it is small: the item's shape already exists as the RPC
result schema of `wim.item.show` (`sdk/schema/anfs.openrpc.json`) and the generated models
(`sdk/model/lib/anfs/model/generated/wim.rb`), and its rules are FORMAT.md 2.3-2.5, 2.10. Writing it
down apart from the files is a few days and pays off for the sdk, a later remote backend, and the
split river draws (meaning in wim, files in dsm). A second spec beside FORMAT.md can drift; the
schema should come from one source.

## Sources (read 2026-12-28)

- Backlog.md v2.1.1 (cd360817): `CLI-INSTRUCTIONS.md`, `MIGRATING-TO-2.0.md`; `src/markdown/{frontmatter,
  serializer,parser,structured-sections,task-questions}.ts`, `src/file-system/operations.ts`,
  `src/core/{backlog,upgrade-v1,duplicate-task-repair}.ts`, `src/utils/{prefix-config,revision}.ts`,
  `src/constants/index.ts`, `src/cli.ts`, `src/formatters/json-output.ts`,
  `src/test/cli-task-view-edit.test.ts`; `backlog/` (its own project); commits 7b9112cc, 305cf212,
  dd7ab560, 657f8a0d, 5e678e5f; tags and `git log` since 2026-09-29.
- Ours: kernel 5f02bda4 (`packages/{dsm,wim,rsm,agm}`, `containers/ui/views/events.rb`,
  `packages/wim/ui/lib/wim_ui.rb`), FORMAT.md 2.3-2.5, 2.10, 2.11, 6, 7.1; sdk
  `schema/anfs.openrpc.json`; the docs store via `wim list --json`; river, lamb, spectrum
  (anfs-tm7x2), kelp (anfs-2nzpk).
