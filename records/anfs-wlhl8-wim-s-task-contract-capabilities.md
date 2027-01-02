---
type: item
id: anfs-wlhl8
title: "wim's task contract: capabilities, conformance suite, Quire's native items behind it"
kind: plan
state: dropped
unit_id: 1y234rcrkc
name: river
created_at: "2026-12-28T11:24:53+08:00"
closed_at: "2026-12-28T16:38:13+08:00"
generated: {by: claude-code, at: "2026-12-28T13:30:00+08:00"}
---

# wim's task contract: capabilities, conformance suite, Quire's native items behind it

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): its Q1-Q4 and Q7, step (1) of Q8's order; reshaped the same day by the
person's newest shape (lamb's log, its last three entries of 2026-12-28), which this plan follows
where it differs from lamb's body. A spike: the person puts it under 50% that it works well, so the
plan is built to fail cheaply. The field-by-field mappings and their evidence are the
[research](anfs-wlhl8-wim-s-task-contract-capabilities.research.md).

## Spec

Three things, each abstracted from the others:

- **Quire** (a placeholder name, to the word session): the full definition of an item, its fields,
  relations, ids and aliases, states and workflow, log, typed questions and attachments. The
  meaning, not a product: the contract every task backend is measured against, and also anfs's own
  format in the repository, the default it ships.
- **wim**: the command and the API over it (the CLI, RPC `wim.*`, the SDK's types). Every consumer
  asks wim, never a format (silver, anfs-t11yo, Q5).
- **dsm**: the engine that reads and writes the git repository under every format that lives in it.
  Its writes stay behind one internal boundary, so a service (dsmd) could take them over later;
  dsmd is not designed here.

A **format** keeps its records either in the repository (Quire, Backlog.md) or in a remote system
reached live (Jira, Linear); no git cache of a remote, a short read cache outside git only if rate
limits bite. A backend **conforms as far as it can**: it translates names (its own id, our alias
beside it) and keeps a **Quire extension** for the rest in its own home (Backlog.md in the task file;
Jira in an issue property). Nothing about a remote ticket is stored locally; flags that must be
searchable map to native fields (a Jira label). A write to a remote goes there first and we keep
only its answer: the ticket first, then its extension, keyed by the ticket's id.

When this plan is done: Quire is written down apart from FORMAT.md; wim's contract (verbs,
capabilities, errors) is written down and held by a conformance suite; today's items pass it with no
file changed; and the spike has said, against explicit criteria, whether Backlog.md can carry a
Quire item, then whether Jira can.

**What it reverses**: lamb Q3 (what a backend lacks kept by wim in the space's native store, keyed
`{store, id}`): gone; the extension lives in the backend's own home. Silver Q4's second clause
("what a backend lacks the fronting tool keeps once in anfs's own store") with it, for tasks. The
stub's overlay bullet goes. Lamb Q7's declaration and Q4's "no file changed" stay.

## Plan

### 1. Quire's definition

Quire 1 is today's item (FORMAT.md 2.3-2.5, 2.10, 2.11, 7) said without its files: what an item is,
not how it is written. **Required** is Quire's core: a format that cannot hold all of it is no task
backend. **Optional** fields a format declares as native, extension or absent (section 2).

| Field | Type | Req | Meaning, rule | In today's format |
|---|---|---|---|---|
| `id` | the format's id; a store declares its pattern (Q10) | core | unique in its store, never changed, never reused; what files, links, `after:` and trailers name | 2.4, built (`<prefix>-<base36>`) |
| `title` | one line, ≤ 100 characters | core | | 2.3, built |
| `kind` | one of the store's item kinds (default plan, bug, idea, task) | core | can change; the id does not | 2.3, built; the store's own kinds wait for venture's items round |
| `state` | a state of the store's workflow | core | intent, the only state written | 2.3, built (draft, ready, done, dropped) |
| `category` | open, active, done, dropped | core, derived from `state` | what tools bind to (what can start, blocked, `closed`, an alias released) | not built: venture (anfs-pfjaa) Q29, open; today draft and ready are open, active is git's |
| `body` | Markdown, MAY `## Spec`, `## Plan`, `## Tasks` | core (may be empty) | the spec; prose a person edits | 2.3, built |
| `version` | an opaque token | core | a write with an older one is refused (compare-and-set) | built: the file's blob, `wim update --if` (75) |
| `alias` | list: the word first, then old names | optional (SHOULD on an active item) | the word unique among the store's active items, reused once closed | 2.4, built (687 of 1,009 items) |
| `unit` | a unit's id | optional | one | 2.3, built |
| `epic` | an epic's id | optional | at most one | not built: crag (anfs-e1zqi) |
| `after` | list of item refs, any store | optional | what must be done first; no cycles | 2.3, 7.1, built |
| `refs` | list of `{store, id}` | optional | | 2.11, built |
| `tags` | list of words | optional | the store's vocabulary, when it declares one | 2.1, 2.8, built |
| `priority` | 0 (highest) to 4 | optional | the store says what each means | 2.3, 2.6, built |
| `assignee` | an actor | optional | | 2.3, built (unused) |
| `needs` | `person`, with the marker's line | optional | a step only the person can take | 2.3, 4, built |
| `created`, `closed` | dates | optional (`created` SHOULD) | `closed` written by wim on done or dropped | 2.3, built |
| `repos`, `objective`, `issue`, `report` | as FORMAT 2.3 | optional | | 2.3, built |
| `generated`, `verified` | `{by, at}`, a list of them | optional | an agent wrote it; the person reviewed it | 2.1, built |
| `log` | entries `{date, text}`, newest first | optional | what happened | 2.5, built (`## Log` or `.log.md`) |
| `questions` | rounds of typed questions (bool, select, multi, text; open, answered, discuss, withdrawn) | optional | asked of the person; answered with a value of the type | 2.10, built (`.qa.yml`) |
| `attachments` | `{part, type, description, content}` (research, review, findings, other) | optional | what was written for the item | 2.1, 2.9, built |

- **Derived, never stored**, by wim for every format alike: `blocked`, `blocked_by`, `depth`,
  `unblocks`, progress (active, merged) from the trailers, `commits`, `branches`, backlinks.
- **The format's, not Quire's**: `path`, `sections`, `url`, `files`, `links_to`. `path` stays in
  `--json` where a format has one (concert's Q10), absent where not.
- **Related records**: units (id, objective, state, decisions `D<n>`, the feature catalog) and epics
  (crag) are Quire's too, as optional capabilities (`units`, `epics`).
- **Workflow**: Quire 1 lets any state follow any (today's); transitions and guards come with Q29.
- **Written as**: `QUIRE.md` in the wim package, with a JSON Schema the SDK's types come from (Q1).
  FORMAT.md becomes Quire's native encoding plus the rest of the document store (documents,
  notices, glossaries), and says so.

### 2. wim's contract

The verbs a consumer calls, through the CLI or RPC, each needing a capability:

| Verb | Capability it needs | Today |
|---|---|---|
| `wim [item] list` (filters: unit, state, category, kind, tags, needs, assignee, `--unblocked`, `--up`) | read (core) | built |
| `wim [item] show <id or alias>` | read (core) | built |
| `wim [item] create` | write (core) | built |
| `wim [item] update <ref> field=value... [--if V]` | write, version (core); each field its own | built |
| `wim promote <ref>` | write (core) | built |
| `wim log create <ref>` | log | built |
| `wim graph show`, `list --unblocked` | after | built (derived) |
| `wim count` | needs | built |
| `wim unit list`, `unit show`, `unit render`, `feature list`, `decision list` | units | built, native only |
| `wim verify <ref>` | verified | built |
| `wim [item] question ask`, `answer`, `list`, `wait` | questions | dsm's today (`dsm ask`, `answer`, `wait`, `dsm question`): Q4 |
| `wim [item] attachment list`, `create` | attachments | dsm's today (`dsm doc create --attach`): Q4 |
| `wim [item] remove` | remove | not built; no format holds it in phases 1-2 (Q11) |
| `wim export`, `wim import` | read on one, write on the other | spectrum (anfs-tm7x2) |
| `wim validate` | the format's own checks | built, native only |

**Capabilities**, each declared by a format as native, extension or absent:

| Capability | Core? | What it means |
|---|---|---|
| read, write | core | list, show, create, update of Quire's core |
| version | core | compare-and-set: `atomic` (refused under a lock) or `checked` (read, compare, write: a race window); Q13 |
| ids | core | stable and never reused (a format that reuses one breaks trailers: Q11) |
| alias, unit, epic, after, refs, tags, priority, assignee, needs, closed, verified | optional | the field |
| log, questions, attachments | optional | the item's log; typed questions; its documents |
| units, epics | optional | the related records |
| remove | optional | an item taken away (none in phases 1-2) |
| files | optional | a path, prose a person edits in an editor |
| commit | optional | one git commit per write, `Dsm-Item:` on it |
| history | optional | the item at a commit (`--at`), its git log |
| offline | optional | works with no network |
| search | optional | the format's own full-text search |
| events | optional | something wakes a waiter when it changes (none from Jira: no public address) |

The contract is the **union** (lamb Q2): every field above exists in the contract; a format holds
what it can, natively or in its extension.

**Errors** (exit status; `--json`'s `error.code`):

| Exit | Code | When |
|---|---|---|
| 64 | `usage` | used wrongly (today's) |
| 1 | `not_found` | no item has that id or alias (today's) |
| 1 | `refused` | a rule (a cycle, an alias taken, a state the workflow does not have, an extension too large) |
| 75 | `stale` | `--if` older than the item (today's) |
| 69 | `unsupported` | a capability the format does not hold: the capability named (silver Q8's 69) |
| 69 | `unavailable` | the format's tool is not installed (core's 69, `log.sh:740`) |
| 65 | `extension` | an extension that does not parse, or of a newer major: read only |
| 74 | `unreachable`, `rate_limited` | a remote did not answer, or kept answering 429; `retry_after` given (proposed: 74 is not used in anfs yet, *unsure*) |
| 1 | `auth` | its token missing from vsm or refused |
| 1 | `partial` | a remote's ticket written, its extension not: the id given (Q14) |

**A missing capability shows** as: a verb or a filter that needs it refused, 69 `unsupported`,
naming the store, its format and the capability (never an empty list that looks like "none"); its
field absent from `show` and `list` output (absent, not null); its facet not drawn by the ui; the
store's capabilities listed by `dsm store show` and in its `--json`. Never imitated (silver Q4): what
the extension holds is held, not imitated.

### 3. The Quire extension

What a format lacks natively, in the format's own home, one per item, keyed by the format's id:

```yaml
quire:
  v: 1                             # Quire's major version
  alias: [falcon, machines/09]     # the word first
  state: draft                     # only where the format has no state of its own for it
  unit: dsm
  needs: {person: true, line: "the click-through, once the copy is converted"}
  closed: 2026-12-28
  repos: [kernel]
  generated: {by: claude-code, at: "2026-12-28T13:30:00+08:00"}
  after: ["rws/docs:rws-b1b1"]     # only entries its own field cannot hold
  names: [DRAFT-3]                 # ids it had before (a promoted draft)
  questions: {rounds: [...]}       # 2.10's shape, or only the typed parts (Q9)
```

- **Only what is missing**: a field the format holds natively is never also in the extension, so
  one field has one home per format (no two copies to drift). Each format's mapping says which
  (the research, parts 3 and 5).
- **Versioning**: `v` is Quire's major. A newer minor adds optional keys: a reader ignores keys it
  does not know and a writer keeps them. A newer major is read only (65 on a write); wim migrates
  majors through the contract (read old, write new).
- **Written whole**, after reading it, with the format's version check; never patched key by key.
- **Read back** by the engine that reads the format: dsm from the task file for Backlog.md (its JSON
  never shows the key); the Jira adapter from the issue's properties, `io.anfs.quire` and
  `io.anfs.quire.qa` (questions apart, for Jira's 32,768 bytes a property); one over the limit is
  refused, never cut.
- **The names** (`quire:`, `io.anfs.quire`) are written into other people's systems: renaming them
  later is a migration of their data. They wait for the word session (Q19), and nothing outside a
  scratch copy is written before then.
- **The native format has none**: it holds every field.

### 4. Formats: in the repository, and remote

- **In the repository**, dsm is the engine. A format is a declaration, as wim's `meta.wim.kinds` are
  today (`files`, `place`, `id`, `alias`, `links`), plus a module for what no declaration holds (its
  id allocation, its body's blocks, its folder moves). Quire's is today's code: wim's library and
  dsm's records moved behind the contract with no file changed (the copy of dsm's front-matter writer
  in wim's `write.sh` folds into the native format). A store names its format in its `store.yml`, or
  the space's block for a project kept unchanged (lamb Q7).
- **dsm's write boundary** (Q17): today every file dsm writes goes through `anfs_write_atomic` (six
  places) and every commit through `_dsm_commit`; only `migrate.sh` moves, rewrites and commits on its
  own (research part 1). One internal pair (write, with its `--if`; commit) takes them all, migrate's
  too, and a ratchet test (as `tests/ownership.sh`) refuses a repository write elsewhere in dsm. A
  format module writes through it; under Q8 (c) Backlog.md's CLI is a write step dsm runs inside it.
- **Remote**, there is no dsm: wim's adapter for the format is an executable with verbs (silver Q8),
  its token read from vsm at each call, never a file. Reads are live; dsm's index does not hold
  remote items; a read cache outside git comes only if a measured run hits the rate limits (its own
  question then). Searching a remote store is its own search (JQL), through wim: optic's to wire.
- **The two writes** of a remote: create the ticket, take its id from the answer, then write the
  extension keyed by it; an update writes native fields first (an edit, a transition), then the
  extension. A failure between is `partial` (Q14).

### 5. Backlog.md 2.1.x (the research, parts 2 and 3)

- **Does its CLI keep a front-matter key it does not know when it rewrites a task? Yes, in 2.1.1**:
  `stringifyFrontmatter` keeps "unknown entries as source text" (`src/markdown/frontmatter.ts:84-128`,
  the raw YAML cut by `preserveUnknownFrontmatter`, `:130-221`), every task and draft write passes the
  file it read (`src/markdown/serializer.ts:132`; `src/file-system/operations.ts:1150-1183`, `:1643-1653`;
  BACK-747, commit 7b9112cc). **Three catches**: its regression test was deleted on 2026-12-10
  (305cf212, BACK-917: `src/test/task-frontmatter-preservation.test.ts`), so nothing upstream guards
  it; the key moves below its own keys on every write (`frontmatter.ts:96-101`); and it is never in
  its JSON, terminal ui or browser.
- **The extension** is one key, `quire:`, in the task's front matter (Q7): it moves with the file
  through renames, archive, restore and cleanup; a sidecar would not (and a `task-12.<x>.md` beside it
  is read as a task: its glob is `<prefix>-*.md`, `src/utils/prefix-config.ts:159-161`).
- **Writes** (Q8, Rec c): dsm reads the files itself (no CLI call per read; its revision is the
  file's SHA-256, 12 hex, which dsm computes), writes Backlog.md's own fields through its pinned CLI
  (its counter ids across worktrees, its statuses, its history fields), writes the extension itself,
  then commits once with the trailer. A project with `autoCommit: true` is refused (its own commits
  carry no trailer of ours).
- **Lossy** (part 3's table): the id (a counter; a deleted task's id is reused,
  `CLI-INSTRUCTIONS.md:180`, `:198`; a draft's id changes on promotion, so wim never makes Backlog.md
  drafts: Quire's draft is the extension's `state` on a task); dropped exists only as
  `archive/tasks/`, read only to its CLI; the file renamed with its title; Quire's typed questions
  are text there (Q9); attachments become its documents (`documentation:`); and everything in the
  extension is invisible to Backlog.md's own tools.
- **Never** run on a project without `backlog_data_version` set, or its first command rewrites it
  (lamb's research, part 4).

### 6. Jira Cloud (the research, parts 4 and 5)

- **The extension** in issue properties (`io.anfs.quire`, `io.anfs.quire.qa`): JSON, ≤ 32,768 bytes
  each, readable by whoever reads the issue and writable by whoever edits it; any app may change them.
- **JQL cannot search a property** over plain REST (only an app's declared index can), so what wim
  finds by search is a native field: the alias a label `anfs-alias-<word>`, needs person
  `anfs-needs-person`, a unit a component. Labels are the site's and seen by everyone; two clients can
  give the same word at once, and only `wim validate` finds it.
- **States** go by transition, never written; categories are three (To Do, In Progress, Done), so
  dropped is Done with a dropping resolution (*unsure*: per site); draft and ready need two To Do
  statuses, else the extension.
- **Bodies are ADF**, not Markdown: the body and log are lossy both ways, and an edit made in Jira
  comes back converted.
- **Authentication**: the account's e-mail and an API token over basic auth (*unsure*: from memory;
  scoped tokens not read); the token in vsm.
- **Rate limits** (Atlassian, updated 2026-12-22): API-token traffic is outside the points quota but
  under burst limits (GET 100/s, PUT 50/s paid; 25 and 12 Free) and, per issue, 20 writes in 2 s and 100
  in 30 s (*unsure* for tokens); 429 with `Retry-After`: honoured with backoff and jitter, idempotent
  requests only. An import of 1,000 items at three writes each is minutes, not seconds.
- **Search**: `/rest/api/3/search/jql`, paged by token; the old `/search` is removed. Whether a search
  returns properties in the same call: *unsure*; if not, a list costs one call per item, the first
  place a read cache would be asked for.
- **Concurrency**: no compare-and-set (*unsure*): `version: checked` (Q13).
- **A Ruby gem**: none of Atlassian's; the community's `jira-ruby` (3.x) and `ruby-jira`. The adapter
  needs a dozen endpoints: plain HTTP from the adapter is likely less churn than a gem (*unsure*).

### 7. The conformance suite

In the wim package, `tests/conformance/`, bats, run per format (`WIM_CONFORMANCE_FORMAT`), with
Quire items as fixtures in the contract's JSON. A format brings its hooks: an empty store in a temp
HOME, and its outside writer (Backlog.md's CLI; Jira's fake server's edit).

What it checks:

1. **Round trip**: each fixture created through the contract and read back is equal.
2. **Each field**: set, changed and cleared through `update`, read back.
3. **Version**: a stale `--if` refused (75); `atomic` or `checked` as declared.
4. **Capabilities**: every absent one refused with 69 `unsupported` and its field absent; every
   declared one exercised (a declared capability no test touches fails the run).
5. **Lists**: every filter's result equals the items whose `show` matches it.
6. **Derived**: blocked, depth, unblocks and the graph equal across formats for one fixture graph.
7. **Aliases**: unique among active items, released on close, found wherever an id is.
8. **Log**: entries appended, newest first.
9. **Questions**: ask, answer each type, discuss, withdraw, wait.
10. **Attachments**: created, listed, read.
11. **Progress**: a commit with `Dsm-Item: <id>` in a fixture repository counts for the item.
12. **No-op**: a write that changes nothing makes no commit and no remote write.
13. **Outside writer**: the format's own tool changes native fields; the extension is unchanged and
    the change reads back.
14. **Extension versions**: a newer major is read only (65); unknown minor keys survive a write.
15. **Ids**: never reused, through create, close and create again.
16. **Refusals**: a cycle, a state the workflow lacks, an alias taken: refused alike.

**How a format proves "a full Quire item round-trips"**: the fixture `full.json` holds every Quire 1
field with a value that is not its default (a 100-character title in more than one script, a body
holding `---` and `<!-- SECTION:...-->` text, a question of each type and state, 50 log entries, an
`after:` into another store, an attachment). It is created through the contract, read back with
`show --json`, normalised (the derived fields, the format's own and the assigned id and version
taken out) and compared to the fixture: the difference must be empty but for the fields the format
declares lossy in its `meta` (each with its reason). **Full conformance** is an empty lossy list;
**core conformance** a lossy list holding none of Quire's core. Then the outside writer runs, and the
item is read and compared again. Last, `wim export` to the format and `wim import` back to the native
store gives the fixture again.

The native format runs it first and must pass in full, with no file changed: that proves the suite
before any other format meets it. Tests never reach the network or a real tool: a fake `backlog`
on PATH and fixtures recorded from the pinned 2.1.1; a fake Jira server answering recorded JSON. The
real Backlog.md binary runs only in a sandbox run of the spike; a real Jira site only in the person's
run at phase 2's gate.

### 8. Phases

1. **The eval** (paper, a separate agent, next): attacks this plan, Quire's definition and the
   Backlog.md mapping against its source; very critical, by the person's brief.
2. **Gate A**, after the eval: go when it names no blocker the spike cannot settle; else stop, or
   take Quire straight to Jira with its own eval.
3. **Phase 1, the spike: Quire against Backlog.md**, in a job, on a branch never merged (as venture's
   workflow spike, anfs-pfjaa): Quire's definition and the contract written; the conformance suite,
   native first; dsm's write boundary; ids by the store's pattern; the Backlog.md format (Q7-Q9); the
   suite on it (fake, then the pinned binary in a sandbox); a converted copy of RWS's small store for
   the person's click-through (kelp, anfs-2nzpk). What is kept whatever the gate says (Quire's
   definition, the contract, the native suite, the write boundary) lands on main on its own once
   answered; the rest waits on the branch.
4. **Gate B** (the spike's). **Pass**, all of:
   - B1 the full fixture round-trips through Backlog.md with no core field in its lossy list;
   - B2 after Backlog.md 2.1.1's own task edit (status, title, label, assignee, a criterion checked, a
     comment, an answer), archive and restore, cleanup to `completed/`, and a title rename, run by its
     pinned binary, the extension reads back equal and the native changes read back as made;
   - B3 its CLI, terminal ui and browser open the project wim wrote with no error and no rewrite (`git
     status` clean after `backlog task list`), listing every task wim made;
   - B4 the ui's wim plugin, agm and the RPC methods the ui calls work on the Backlog.md store with no
     change outside wim, dsm and the format's package, but the capability facets;
   - B5 the anfs document store (1,009 items) passes `dsm validate` and `wim validate` as before, and
     wim's and dsm's suites pass, with ids by the store's pattern in;
   - B6 a commit with `Dsm-Item: TASK-<n>` in the store's tree counts as that task's progress, and
     its alias finds it;
   - B7 no read calls Backlog.md's CLI, `wim list` on 1,000 tasks takes at most twice the native's
     time, and the format's package stays small enough to follow its releases (*unsure*: about 1,500
     lines);
   - B8 the person, after the click-through: it feels like Backlog.md on its side and like anfs on
     ours (recorded on kelp).

   **Fail**, any of: a core field lost; the extension lost or changed by any command of B2; a
   startup upgrade rewriting what wim wrote; a consumer changed beyond its facets; the native store
   broken; B8 no.
5. **Phase 2, Jira**: after a pass, on the same contract; after a fail, straight from Quire, with its
   own eval first. Either way: the eval (paper), then the adapter against a fake server, then the
   person's run on a free Jira Cloud site (Q16). **Gate C** passes when the full fixture round-trips
   with only body, log and assignee lossy (ADF, agents), a list of 100 issues answers within a budget
   set by the eval, a forced `partial` is repaired by the next write, 429s are survived, no file of
   the store and nothing under XDG data changes in a session, and the person, using Jira's own ui
   beside anfs's, says it works.

**What is thrown away**:

| When | Thrown away | Kept |
|---|---|---|
| Gate A says no | nothing is built | this plan and its research |
| Gate B fails | the spike branch: the Backlog.md format, its fixtures and fake, the id-pattern code | Quire's definition, the contract, the native suite, dsm's write boundary, the questions in wim (if Q4) |
| Gate C fails | the Jira adapter, its fake server, its labels | the same |
| Both fail | task backends: back to FORMAT 6's rule (no adapter until a project adopts a tool), lamb reopened | the same: Quire as the native format's specification and test |

### 9. Effort and risks

Sizes (*unsure*; agent days, the person's review apart):

| Step | Size |
|---|---|
| The eval | 1 day |
| Quire's definition and the contract, written | 2-3 days |
| The conformance suite, native passing | 3-5 days |
| dsm's write boundary and its ratchet | 1-2 days |
| Ids by the store's pattern (dsm's grammar, index, references, prose, trailers; wim; the ui's routes) | 4-6 days |
| Questions and attachments fronted by wim (Q4; the ui's answer panel) | 2-3 days |
| The Backlog.md format (reads, writes through its CLI, extension, Q&A, comments, documents) | 6-10 days |
| Fixtures, the fake, the sandbox run, the converted copy | 2-3 days |
| **Phase 1** | **4-6 weeks**, against lamb's 1-2 for the contract alone |
| **Phase 2**, Jira (eval, adapter, fake server, the person's run) | 3-4 weeks |

Risks, the worst first:

1. **Conformance by blob.** For Backlog.md most of a Quire item lands in the extension (alias, unit,
   needs, closed, draft, the typed questions), which Backlog.md's JSON, terminal ui and browser never
   show. The suite can pass while the person, in Backlog.md's own ui, sees a plain task. Only B8
   measures it.
2. **Ids.** Our grammar is hard-coded in dsm (`format.sh:21-22`) and wim (`WM_ID_RE`); `TASK-12` and
   `ABC-123` match neither, so no trailer, `after:`, reference or link resolves today. Counters
   collide across clones on other hosts; Backlog.md reuses a deleted task's id; its drafts change id;
   a Jira key changes when its issue moves. Every trailer rests on this.
3. **Upstream churn.** Nine Backlog.md releases in nine days; the key-keeping has no upstream test;
   its startup upgrade rewrites files. Our pinned binary and the suite's B2 are all that guard it.
4. **Two views of one task.** Backlog.md shows records from other branches and worktrees
   (`checkActiveBranches`, on by default); wim reads the checkout. The same task can read two ways.
5. **Two writers, two writes.** Backlog.md's CLI and dsm in one change; Jira's ticket and its
   property. Half-done states exist and need repair, not rollback.
6. **Remote limits.** No compare-and-set; labels as the only index, seen by all; 32 KB a property;
   ADF; a per-issue write limit; a search endpoint that changed once already.
7. **A capability per facet** in the ui and every consumer: complexity that grows with each format.
8. **Words before code.** Quire, the extension's key names and "format" (which the developers'
   glossary already defines as FORMAT.md's rules) are unsettled, and the key names go into other
   people's data.
9. **The questions move to wim** (Q4): touches optic, the ui's answer panel and `dsm wait`.
10. **The spike's cost.** At under 50%, a half-working result is the expensive one; the gates are
    strict to stop it early.

**What I am unsure of** (for the eval): whether Backlog.md's body rewrite moves our text around
(not run); its comments' order; whether `autoCommit` can be turned off per call; Jira's search
returning properties, its concurrency, its tokens' scopes, its per-issue limit for tokens, its
status-category keys and resolutions; the exit code 74; the 1,500 lines; every size above; and
whether wim fronting questions (Q4) is the person's intent or a step too far.

**Corrections to lamb's contract**: `wim remove`, `wim next` and the `item.*` events do not exist
(what can start is `wim list --unblocked`; dsm sends only `question.*` and `notice.*` events).

**The siblings, once answered**: optic (anfs-akuyt) loses the overlay and reads through the format;
spectrum (anfs-tm7x2) becomes the format of section 5 (Q8), tested by the suite; kelp (anfs-2nzpk)
holds B8; moon (anfs-1edxb) becomes phase 2, ahead of jasmine (anfs-z5jx6), Linear (Q18); weasel
(anfs-3bcqh) unchanged (the adapters' path); venture's Q29 feeds Quire's categories; crag gives
`epic`; silver's Q4 changes as above.

**Needs the person:** the questions below (after the eval, if you prefer to read its verdict first).

Asked:

1. Quire is a definition apart from any format: `QUIRE.md` and a JSON Schema in the wim package, the
   SDK's types from it; FORMAT.md becomes its native encoding plus the rest of the document store.
   Rec: yes.
2. Quire 1's core is id, title, kind, state with its category, body and version; every other field
   is optional, declared by each format as native, extension or absent; a format that cannot hold
   the core is no task backend. Rec: yes.
3. Tools bind to an item's category (open, active, done, dropped: venture Q29's), never a state's
   name, in Quire 1 already; Q29 itself stays venture's. Rec: yes.
4. wim fronts everything about an item, its questions and attachments too (question and attachment
   verbs under cowbell's grammar); dsm's `ask|answer|wait` and `--attach` become its engine for formats
   in the repository; the ui's answer panel calls wim. Rec: yes.
5. A capability a format lacks is refused (69, `unsupported`, naming it), its field absent from
   output and its facet hidden, never imitated; the errors table as written. Rec: yes.
6. The extension holds only what the format lacks natively (one home per field per format), is
   written whole, versioned by a major number (a newer one read only) and keeps keys it does not
   know. Rec: yes.
7. Backlog.md's extension is one key in the task's front matter, which moves with the file and
   which 2.1.1 keeps, not a file beside it. Rec: yes.
8. Backlog.md's writes: a) dsm writes its files itself (nothing of Backlog.md installed; its rules
   copied); b) every read and write through its pinned CLI; c) dsm reads the files, writes
   Backlog.md's own fields through its pinned CLI and the extension itself, one commit. Rec: c, for
   the spike (it bends "dsm writes every format in the repo" for Backlog.md's own fields).
9. Typed questions on a Backlog.md task: a) in the extension only; b) the prompt and answers in its
   own Q&A block, so its ui shows them waiting, the type, options and typed value in the extension.
   Rec: b.
10. A store declares its items' id pattern (ours by default; a counter, a Jira key), and dsm and wim
    read ids, trailers, `after:` and references through it; ours unchanged. Rec: yes.
11. No format removes an item in phases 1 and 2 (`remove` absent everywhere), since Backlog.md
    gives a deleted task's id to the next one. Rec: yes.
12. Jira's extension in issue properties (`io.anfs.quire`, `io.anfs.quire.qa`), not a Markdown
    attachment (an attachment cannot be edited in place), its searchable flags as `anfs-` labels and
    components. Rec: yes.
13. A format declares its version check `atomic` (ours, Backlog.md's revision) or `checked` (Jira:
    read, compare, write); a consumer needing atomic (agm's claims) is refused on a checked one.
    Rec: yes.
14. A remote write that half-succeeds (the ticket, not its extension) is `partial`, the ticket's id
    given, never rolled back, repaired by the item's next write and listed by `wim validate`.
    Rec: yes.
15. The phases and gates as written: the eval, gate A, the spike on a branch never merged, gate B's
    criteria, then Jira after Backlog.md or straight from Quire with its own eval. Rec: yes.
16. Jira's test site is a free Jira Cloud site you create, its API token in vsm; tests meet only a
    fake server; the one run against the site is yours, at gate C. Rec: yes.
17. dsm's repository writes behind one internal boundary now (writes, moves, commits; migrate's
    moved behind it), held by a ratchet test; dsmd not designed. Rec: yes.
18. Jira ahead of Linear: moon (anfs-1edxb) becomes phase 2, jasmine (anfs-z5jx6) after it; optic,
    spectrum and kelp rewritten to this plan once answered. Rec: yes.
19. The words go to silver's (anfs-t11yo) word session, nothing settled here: Quire (placeholder;
    quire.io is taken), the Quire extension, capability, the conformance suite, format (against the
    developers' glossary's format, FORMAT.md's rules) beside task backend (silver's word Q10), and
    the two kinds of format (local and remote the candidates); the extension's key names wait for the
    brand. Rec: yes.

## Log

### 2026-12-28

- state: draft → dropped (claude-code): dropped (the person, 2026-12-28): task backends for Backlog.md and Jira closed after trowel's (anfs-l6q2n) critical eval; the Quire idea goes on in an item of its own
- Full plan written to the person's newest shape (lamb's log): Quire's definition, wim's contract
  (verbs, capabilities, errors), the Quire extension, formats in the repository (dsm) and remote,
  the Backlog.md 2.1.1 and Jira mappings field by field (the research), the conformance suite, the
  phases with gates A, B and C, effort and risks; Q1-19 for the person. Read only: nothing installed
  or run (Backlog.md's source read at v2.1.1 in scratch). Reverses lamb Q3 (the overlay).
