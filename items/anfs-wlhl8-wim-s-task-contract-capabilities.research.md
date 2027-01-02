---
type: document
kind: research
created_at: "2026-12-28T15:59:55+08:00"
description: "Quire against Backlog.md 2.1.1 and Jira Cloud, field by field: Backlog.md keeps a front-matter key it does not own through every task write (frontmatter.ts:84-128), but its regression test was deleted on 2026-12-10, its JSON never shows the key, and its ids are counters it may reuse; Jira holds the extension in an issue property JQL cannot search, so every searchable flag needs a label. dsm's and wim's id grammar is hard-coded to ours."
generated: {by: claude-code, at: "2026-12-28T13:30:00+08:00"}
---

# Research: Quire against Backlog.md 2.1.1 and Jira Cloud, field by field

For [river (anfs-wlhl8)](anfs-wlhl8-wim-s-task-contract-capabilities.md). Read 2026-12-28, nothing
installed or run.

- **Ours**: kernel `packages/wim` and `packages/dsm` at kernel main dca115cc (their `home/.local/lib`,
  `package.yml`, FORMAT.md 2.6); the anfs document store's 1,009 items (their front matter counted).
- **Backlog.md**: a clone of https://github.com/MrLesk/Backlog.md checked out at the tag `v2.1.1`
  (cd360817, 2026-12-27) in the agent's scratch directory; file and line below are that tree's.
  Its git history was read for two commits (7b9112cc, 305cf212). Bun is not installed: nothing of
  it was run, so every behaviour below is read from the code, not observed.
- **Jira**: Atlassian's developer pages (entity properties; rate limiting, last updated
  2026-12-22), Atlassian's knowledge base on JQL search, RubyGems, community answers. Marked
  *unsure* where it rests on memory, a community answer, or a page not read in full.

## 1. What our code does today (the seam that is already there)

- **wim writes only through dsm's record commands**: `dsm record show --text`, `dsm record update
  --from - --if <blob>`, `dsm record create`, `dsm record commit`, `dsm record list` (wim's
  `write.sh:187-252`; `package.yml`: "wim calls dsm's commands ..., never its library"). wim edits
  an item's text in memory and hands it to dsm whole. So wim (the command) and dsm (the engine that
  touches the repository) are already two layers, joined by the `record` noun.
- **dsm's writes are nearly one boundary already.** Every file it writes goes through core's
  `anfs_write_atomic` (records `format/records.sh:489` and `:639`, questions `format/qa.sh:116`,
  notices `format/notice.sh:346`, documents `format/docs.sh:1004` and `:1147`; the store cache
  `dsm.sh:391` is XDG cache, not the repository), and every commit through `_dsm_commit`
  (`dsm.sh:719-742`). The exceptions: `format/migrate.sh` moves with its own `git mv` (`:25`),
  rewrites through its own temp file (`:293-294`) and commits on its own (`:360`); and the index
  (`index/index.sh`) writes its SQLite database, which is XDG cache too.
- **wim keeps a copy of dsm's front-matter writer** (`wim/write.sh:24-87`'s `_wim_yaml_scalar`,
  `_wim_fm_set` against dsm's `format/write.sh`'s `_fmt_yaml_scalar`, `_fmt_fm_set`, the same
  `KEY_ORDER`). Under the contract that copy is the native format's and moves into it.
- **The record kinds are declarations.** wim's `package.yml` declares `meta.wim.kinds`: items
  (`files: ["items/*.md"]`, `place: "items/{id}-{slug}.md"`, `id: prefix`, `alias: {fields, unless,
  latest}`, `links: [after]`) and units; dsm keeps the files from them. A format kept in the
  repository is the same kind of declaration with another layout, plus rules no declaration holds.
- **The id grammar is hard-coded to ours**: `FMT_ID_RE='^[a-z][a-z0-9]{0,11}-[0-9a-z]{4,8}$'` and
  `FMT_ID_PAT` (prose references) in dsm's `format/format.sh:21-22`, and wim's `WM_ID_RE` read by
  `_wim_trailer_key` (`wim.sh:415`) for progress. `TASK-12`, `task-12` (two characters after the
  dash) and `ABC-123` (upper case) match neither: no trailer, `after:` entry, prose reference or
  link would resolve to a Backlog.md or a Jira id today.
- **What lamb's contract names but the code lacks**: no `wim remove` and no `wim next` (`wim
  --help`: list, show, feature, decision, graph, count, unit, create, update, log, promote, verify,
  git, validate; what can start is `wim list --unblocked`); no `item.*` events (dsm sends
  `question.asked|answered` and `notice.*`, `qa.sh:196`, `:295`, `notice.sh:479-662`; no record
  write sends one). Exit codes in use: 64 usage, 1 not found and refusals, 75 a stale `--if`.
- **The items as they are** (1,009 item files): every one has type, id, title, kind, state;
  `created` 987, `unit` 921, `generated` 752, `alias` 687, `closed` 310, `tags` 181, `after` 168,
  `needs` 108, `objective` 37, `repos` 22, `refs` 22, `report` 16, `priority` 9, `assignee` 0;
  keys outside FORMAT 2.3 in use: `date` 13, `plan` 11, `job` 11 (lint: field warnings). 111 logs
  are files of their own (`.log.md`), 10 items have a `.qa.yml`.

## 2. Backlog.md 2.1.1: how it reads and writes a task

- **The keys it owns** on a task (`src/markdown/serializer.ts:58-82`): id, title, status,
  assignee, reporter, created_date, updated_date, field_updated_at, due_date, labels, milestone,
  dependencies, references, documentation, decisions, modified_files, parent_task_id, subtasks,
  priority, type, ordinal, onStatusChange, workflow_history. Read in `src/markdown/parser.ts:120-167`.
  One more it rewrites: a legacy `project:` becomes a label at its startup upgrade
  (`src/core/upgrade-v1.ts:150-162`), and a document's `tags:` becomes `labels:` (`:168-176`).
- **Unknown front-matter keys survive its writes (the brief's question): yes, in 2.1.1.**
  - `stringifyFrontmatter(content, data, originalContent)` (`src/markdown/frontmatter.ts:84-128`):
    "When original source is supplied, keep unknown entries as source text"; the unknown entries
    are cut from the original header as raw YAML (`preserveUnknownFrontmatter`, `:130-221`) and
    written back after the owned ones (`:96-101`). It refuses a write that a preserved YAML anchor
    or alias would change (`:102-126`, `FrontmatterReferenceError`).
  - `serializeTask(task, originalContent)` passes the original (`serializer.ts:132`); `saveTask`
    reads the file it loaded before writing (`src/file-system/operations.ts:1150-1183`,
    `originalContent ??= await Bun.file(loadedFromPath).text()` at `:1158`), `saveDraft` the same
    (`:1643-1653`); transitions (archive, restore, promote, demote) hand the source over
    explicitly (`:1149`'s comment).
  - It came with BACK-747 (commit 7b9112cc, 2026-10-19, "Preserve unknown frontmatter in tasks and
    drafts", closing issue #918, where a task edit deleted another tool's approval block): "task and
    draft writes retain every unknown top-level frontmatter entry", "across repeated writes", on
    "CLI, HTTP, MCP and TUI write paths, including promote/demote and lifecycle operations"
    (`backlog/completed/back-747 - Keep-configured-custom-keys-when-a-task-or-draft-is-written.md`).
  - **But its regression test is gone**: `src/test/task-frontmatter-preservation.test.ts` (303
    lines, added by 7b9112cc) was deleted by 305cf212 (2026-12-10, BACK-917, "... prune low-value
    unit tests"), before v2.0.0. No test in v2.1.1 checks an unknown task key across an edit (the
    remaining ones are for documents and decisions: `src/test/markdown.test.ts:478-490`). A later
    release can drop it without a failing test upstream.
  - **What it does not do with them**: they are never in its JSON ("No opaque data was added to
    Task or public output", BACK-747's notes; `src/formatters/json-output.ts:60-135` has no such
    field), its ui and its search; their order moves (owned keys first, then the unknown).
- **The body**: free Markdown is kept; its own blocks are found by heading and markers
  (`<!-- SECTION:<NAME>:BEGIN -->`, `AC`, `DOD`, `COMMENTS`, `COMMENT`;
  `src/markdown/structured-sections.ts:54-106`, `:547-550`) and re-inserted in a fixed order on a
  write (`:923-1000`), so text outside them stays but its place relative to theirs may move
  (*unsure*: not run).
- **Questions** are a body block (`## Questions & answers` between `SECTION:QUESTIONS` markers),
  `### Q<n>`, "Asked <date> by <author>" and a block quote, answers as more quotes
  (`src/markdown/task-questions.ts:4-51`); text only; a malformed one makes the task unreadable
  ("Questions also validate the file", `parser.ts:118-119`).
- **Ids** are `<prefix>-<n>(.<n>)*`, a counter, prefix letters only (`src/utils/prefix-config.ts`);
  the task files are found by the glob `<prefix>-*.md` (`:159-161`), so any `task-12.<x>.md` beside
  a task is read as a task. Drafts have their own prefix (`draft-<n>`) and get a new id when
  promoted. **An id is released for reuse** when its task is deleted, "once no other branch or
  worktree still holds the task, so a later task can receive it" (`CLI-INSTRUCTIONS.md:180`, `:198`).
- **Folders are states**: `tasks/`, `drafts/`, `completed/` (finished tasks, moved by `backlog task
  archive` or `backlog cleanup`), `archive/tasks/` (canceled); "Off-board tasks ... are read-only.
  `backlog task edit` on one fails" (`CLI-INSTRUCTIONS.md:194-196`).
- **Statuses** are the project's list, default `To Do, In Progress, Done`
  (`src/constants/index.ts:55`), checked on a write (`src/core/backlog.ts:1562`); **types** the
  project's list, default bug, feature, enhancement, task, chore, docs, spike
  (`constants/index.ts:66`), checked (`backlog.ts:1614`); **priorities** the project's, default High,
  Medium, Low (`src/types/index.ts:672`); labels free.
- **Revision**: the first 12 hex of the file's SHA-256 (`src/utils/revision.ts:8-12`); `--revision`
  refuses a stale edit (`assertRevision`, `:27-29`). dsm can compute the same from the file.
- **Commits**: `autoCommit` defaults to false (`ADVANCED-CONFIG.md:37`, `:53`); a project with it on
  commits each change itself, with no trailer of ours.
- **Branches**: `checkActiveBranches` (default true) shows records from local branches, linked
  worktrees' uncommitted changes and fetched `origin` branches (`README.md:283-289`): its view of a
  task may be another branch's.
- **JSON**: schema 3 (`json-output.ts:35`), with `revision` and `path` on a task's details
  (`:103-105`), derived `isReady`, `isBlocked`, `needsFeedback` (open questions), `openQuestionCount`.
- **Data version** `v2.0.2` (`constants/index.ts:4`): a project whose config lacks it is rewritten
  by the startup upgrade on the first command (lamb's research, part 4).

## 3. The Backlog.md mapping, field by field

Where each Quire field lives on a Backlog.md task. **native**: in one of its owned keys or blocks;
**ext**: in the Quire extension (river's plan, the `quire:` key); **lossy**: what is lost, or
changed, either way.

| Quire | Backlog.md 2.1.1 | Where | Lossy |
|---|---|---|---|
| id | `id` (`TASK-12`) | native | a counter, not ours; reused after a delete; a draft's changes on promotion (its old id into the extension's `names`, only when wim promotes) |
| alias (the word, old names) | none | ext | its CLI and ui do not find a task by it |
| title (≤ 100) | `title`, and the file's name | native | the file is renamed when the title changes (ours never is) |
| kind | `type` | native when the project's `types` holds the kind's word, else ext (the type left empty) | a project with the default types has no `plan` or `idea` |
| state | `status` (the project's list); `drafts/` | native for the status; draft as ext `state: draft` on a task in `tasks/` | Backlog.md's own drafts change id on promotion, so wim never makes one |
| category | the status's position (first open, last done, the rest active); `archive/tasks/` dropped | derived | position, not a declared category; Quire's `dropped` exists only as a folder |
| body | the Markdown body; Spec, Plan to its Description and Implementation Plan blocks when wim writes them | native | our headings are kept as text outside its blocks unless wim maps them; its ui shows an empty Description for a body it did not write |
| version | its revision (SHA-256, 12 hex) | native | none: dsm computes it from the file |
| after | `dependencies` | native | another store's entry (`<store>:<id>`) has no form of its own: ext |
| unit | none | ext | its ui cannot filter by it |
| epic | `milestone` | native | its milestones have due dates, ours an order |
| tags | `labels` | native | none |
| priority 0-4 | `priority` (High, Medium, Low) | native for 1-3; 0 and 4 ext | a project's own priority words need a table |
| assignee | `assignee` (a list) | native | ours is one actor |
| needs person | none (its "Waiting for you" is open questions) | ext | its inbox does not show it unless a question is open |
| created | `created_date` | native | none |
| closed | none (its `workflow_history`) | ext | it derives what we write |
| log | `## Comments` (a comment each: body, date, author) | native | ours newest first, its order as written (*unsure*) |
| questions | `## Questions & answers` (text) | native prompt and answers; ext type, options, state, typed value | an answer written in its ui is text; wim reads it against the type, else the question goes to discuss |
| attachments | `documentation` (ids of its documents, `backlog/docs/`) | native | a Markdown file beside the task is read as a task (the glob); a directory of transcripts has no home |
| refs | `references` (strings) | native | no store id; resolved by prefix |
| repos, objective, issue, report | none | ext | none |
| generated, verified | none | ext | none |
| progress, blocked, depth, unblocks | none written | derived by wim | its `isBlocked` uses its own rule (missing or ambiguous blocks): the same as ours |
| commit per write | none (`autoCommit` off) | dsm commits | a project with `autoCommit: true` commits without our trailer |
| path | the file | native | moves with title, archive and cleanup |

**Where it is lossy, in short**: the id (counter, reusable, a draft's changes), drafts, dropped as
a folder, the file's name and folder moving, a body wim did not write, answers as text,
attachments that are files, and everything in the extension being invisible to Backlog.md's own
CLI JSON, terminal ui and browser.

## 4. Jira Cloud: what its API gives

- **Issue properties** (https://developer.atlassian.com/cloud/jira/platform/jira-entity-properties/):
  `PUT|GET|DELETE /rest/api/{2,3}/issue/{issueIdOrKey}/properties/{propertyKey}`, a JSON value,
  "The maximum length of an entity property value is 32768 bytes", a key at most 255 (bytes or
  characters: the page says both), any number of properties; writing needs edit permission on the
  issue, reading needs read; any user or app that can edit the issue can change them (prefix the
  key, keep nothing sensitive in them).
- **JQL cannot search them over plain REST**: only an app that declares an index (Connect
  `jiraEntityProperties`, Forge `jira:entityProperty`) makes `issue.property[key].path` searchable.
  So a flag wim must find by search (an alias, needs person, a unit) is a native field: a label or a
  component.
- **Search**: `GET|POST /rest/api/3/search/jql`, paged by `nextPageToken`; the old `/rest/api/3/search`
  is removed (Atlassian's knowledge base, https://confluence.atlassian.com/jirakb/run-jql-search-query-using-jira-cloud-rest-api-1289424308.html);
  community answers report a page token looping and no total count (*unsure*). Whether a search's
  results can carry issue properties (a `properties` parameter) and how many: *unsure*.
- **Status categories**: three, fixed: To Do, In Progress, Done (keys `new`, `indeterminate`, `done`
  in some APIs, other spellings in others: *unsure* which `GET /statuscategory` returns). A status
  is set through a transition (`POST /issue/{key}/transitions`), never written, and a workflow may
  demand fields on one (*unsure* per project). Dropped is Done with a resolution (Won't Do,
  Duplicate): *unsure* which resolutions a project has.
- **Authentication**: Jira Cloud's REST takes basic auth with the account's e-mail and an API
  token (*unsure*: from memory; Atlassian also has scoped tokens now, not read); Data Center a
  personal access token as a bearer (*unsure*).
- **Rate limits** (https://developer.atlassian.com/cloud/jira/platform/rate-limiting/, updated
  2026-12-22): a points-based hourly quota, enforced from 2026-03-02 for Forge, Connect and OAuth
  2.0 apps ("API token-based traffic is not affected by this change, and will continue to be
  governed by existing burst rate limits"); burst limits per tenant and endpoint (GET 100/s, PUT 50/s
  on a paid site; 25 and 12 on Free); **per issue, 20 writes in 2 seconds and 100 in 30** (whether
  that applies to token traffic: *unsure*); 429 with `Retry-After`, `X-RateLimit-*` and a
  `RateLimit-Reason`; retry idempotent requests only, with backoff and jitter.
- **Bodies are ADF** (Atlassian Document Format, JSON) in v3; v2 takes and returns wiki markup.
  Neither is Markdown; no converter in the API (*unsure*: from memory).
- **Concurrency**: no compare-and-set on an issue edit or a property (no ETag or If-Match) (*unsure*:
  from memory); `fields.updated` read before a write is the only check, and it is not atomic.
- **Ids**: an issue has a numeric id, stable, and a key (`ABC-123`) that changes when the issue moves
  to another project (the old key still resolves: *unsure*).
- **A Ruby gem**: no Atlassian one; the community's `jira-ruby` (SUMO Heavy Industries; 3.0.0
  2025-09-15, 3.1.0 2026-02-26, 3.2.0 2026-05-20 on RubyGems: *unsure*, the snapshots disagree) and
  `ruby-jira` (0.2.0, 2026-03-14). Atlassian publishes the v3 REST API as OpenAPI (*unsure*: not read).
- **Webhooks** need an address Jira can reach; anfsd is not public: no events from Jira in phase 2.

## 5. The Jira mapping, field by field

| Quire | Jira Cloud | Where | Lossy, or *unsure* |
|---|---|---|---|
| id | the key `ABC-123`; the numeric id kept in the extension | native | the key changes on a move; trailers name the old key |
| alias | label `anfs-alias-<word>` and the extension | native label for the search, ext the list | labels are the site's, seen by everyone; two clients can give one word at once (no transaction) |
| title | `summary` (255) | native | none |
| kind | issue type (Task, Bug, Story, Epic: the project's scheme) | native when the scheme has a match, else ext | changing a type may need a move (*unsure*) |
| state | `status`, by transition | native | draft and ready need two To Do statuses, else ext |
| category | `statusCategory`; Done plus a dropping resolution is dropped | native | the resolutions are per site (*unsure*) |
| body | `description` (ADF) | native | Markdown to ADF and back loses what ADF lacks; an edit made in Jira comes back as converted text |
| version | `fields.updated` | native, checked, not atomic | a race between read and write |
| after | issue link "Blocks" (is blocked by) | native | another store's entry: ext |
| unit | a component | native | components are the project's: one must exist per unit |
| epic | `parent` (an epic) | native | child epics as a deeper parent (*unsure*: the hierarchy is per plan) |
| tags | `labels` | native | no spaces in a label |
| priority 0-4 | `priority` (Highest .. Lowest) | native | the site's scheme may differ (*unsure*) |
| assignee | `assignee` (an account id) | native for a person with an account; ext for an agent | an agent is no Jira user |
| needs person | label `anfs-needs-person`, the marker's line in the extension | native label, ext line | none |
| created, closed | `created`, `resolutiondate` | native | none |
| log | comments (ADF), one an entry | native | the date is the comment's; a converted body |
| questions | property `io.anfs.quire.qa` | ext | not seen in Jira's ui unless also written as a comment |
| attachments | issue attachments | native | an attachment is replaced by delete and add, never edited |
| refs | remote links, or ext | native or ext | *unsure*: remote links need a URL; a `{store, id}` has a ui link only when DSM_UI_URL is set |
| repos, objective, issue, report, generated, verified | property `io.anfs.quire` | ext | none |
| progress | our trailers in our repositories | derived by wim | Jira's development panel is not ours |
| path, commit per write, offline | none | absent | the capabilities say so |

## Sources (read 2026-12-28)

- Backlog.md at v2.1.1 (cd360817): src/markdown/{frontmatter,serializer,parser,task-questions,
  structured-sections,section-titles}.ts, src/file-system/operations.ts, src/core/{upgrade-v1,
  config-schema,backlog}.ts, src/utils/{prefix-config,revision}.ts, src/constants/index.ts,
  src/formatters/json-output.ts, src/types/index.ts, src/test/markdown.test.ts, README.md,
  CLI-INSTRUCTIONS.md, ADVANCED-CONFIG.md, backlog/completed/back-747*; commits 7b9112cc, 305cf212.
- https://developer.atlassian.com/cloud/jira/platform/jira-entity-properties/
- https://developer.atlassian.com/cloud/jira/platform/rate-limiting/
- https://confluence.atlassian.com/jirakb/run-jql-search-query-using-jira-cloud-rest-api-1289424308.html
- https://community.atlassian.com/forums/Jira-questions/Is-Atlassian-deprecating-v2-APIs-entirely/qaa-p/3242470 (community)
- https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-workflow-status-categories/ (listed, not read)
- https://rubygems.org/gems/jira-ruby, https://rubygems.org/gems/ruby-jira
- kernel `packages/wim`, `packages/dsm` (FORMAT.md 2.6) at dca115cc; lamb (anfs-gbdqc) and its
  research part 9; silver (anfs-t11yo) Q4, Q7, Q8 and its word questions; venture (anfs-pfjaa) Q29.
