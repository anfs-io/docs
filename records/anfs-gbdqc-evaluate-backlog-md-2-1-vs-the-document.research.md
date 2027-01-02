---
type: document
kind: research
created_at: "2026-12-28T08:02:27+08:00"
description: "Re-scoped to pluggable task backends (part 9: the seam, the common model, the backends' mappings). Backlog.md cannot read the document store as it is (counter ids, its own folders, a data upgrade that rewrites files on the first command), so none of the four ideas works without a rewrite or a lossy copy; its UX is the thing to take, into wim's ui plugin, CLI first."
generated: {by: claude-code, at: "2026-12-28T07:58:21+08:00"}
---

# Research: Evaluate: Backlog.md 2.1 vs the document store and the ui (incorporate, lift)

For [anfs-gbdqc](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md).

The baseline is [farmer (anfs-ha6fp)](anfs-ha6fp-evaluate-chorus-vs-spec-kit-backlog-md.md) and its
research (2026-12-19, Backlog.md 2.0.0 released that day). Our side, read today: venture
(anfs-pfjaa: store.yml per document type, Q28-Q40), crag (anfs-e1zqi: epics, child epics, two
axes), wim's ui plugin (`kernel/packages/wim/ui`: plugin.rb, views, the two Stimulus controllers),
dsm's (`kernel/packages/dsm/ui`), `wim graph --help`, the store's items (`wim list --json`).
Theirs: a shallow clone at 4c98c50 (2026-12-27), its README, ADVANCED-CONFIG.md,
CLI-INSTRUCTIONS.md, `src/` (constants, prefix-config, config-schema, terminal-status,
upgrade-v1, server/index.ts and project.ts, web/lib, the statistics model and the English
locale), the GitHub API, and the live board's HTML. Nothing installed or run.

## 1. What it is now

- **What**: a Markdown task manager and Kanban board for a git repository or a multi-repo
  workspace: a CLI (`backlog`, `--json` everywhere), a 9-tab TUI, a web ui (`backlog browser`, a
  local server, default port 6420) and a static read-only export (`backlog browser export`).
  Tasks, drafts, docs, decisions and milestones are files under `backlog/`.
- **Licence**: MIT (LICENSE, "Copyright (c) 2025 Backlog.md"): code may be copied with the notice.
- **Stack**: TypeScript on **Bun 1.5** (`Bun.serve`, `Bun.Glob`; `bunfig.toml`, `bun.lock`), compiled
  to a native binary per platform and shipped through npm (`backlog.md` with optional
  `backlog.md-darwin-arm64` etc.) and a Nix flake. The web ui is **React 19, react-router 7,
  Tailwind 4, CodeMirror 6, Mermaid 13**, bundled by Bun. `src/` is ~93k lines of TypeScript, of
  which the web ui's `.tsx` is ~30k; 114 test files.
- **Maturity**: created 2025-06-04; 7,927 stars, 543 forks, 65 contributors (API, `anon=1`);
  **527 commits in the last 90 days, 113 since 2026-12-19**; 2.1.1 on 2026-12-27. Bus factor one:
  MrLesk 1,811 commits, the next human 5; most of it written by agents through its own backlog
  (`backlog/tasks/back-1000 ...`).
- **Who**: one maintainer, no company, no hosted product, no telemetry (README).

## 2. What changed since farmer (2.0.0, 2026-12-19 -> 2.1.1, 2026-12-27)

Nine releases in nine days, one of them breaking again:

| Release | Date | What |
|---|---|---|
| 2.0.1-2.0.3 | 12-20 | instructions blocks in AGENTS.md/CLAUDE.md stay removed once removed; Bun 1.5 builds |
| 2.0.4 | 12-21 | 3-4x faster on 10,000 tasks; **`isBlocked`** in JSON (a missing or ambiguous dependency blocks) |
| 2.0.5 | 12-21 | subtask outline and progress on cards; Flow cards show priority, criteria, open questions; `openQuestionCount` |
| 2.0.6 | 12-23 | **one Kanban board across a workspace's projects** (read-only), statuses merged by position |
| 2.1.0 | 12-26 | **JSON schema 3** (breaking: `questions[].answers`); **shared milestones across repositories** with progress and pace; **Kanban lanes by milestone**; drag cards on the workspace board; several answers per question; `--author` on workflow entries; finishing checks Definition of Done too (`--force`) |
| 2.1.1 | 12-27 | **`--revision` on edits** (refused if the record changed since read); a damaged header named, not skipped; amber `?` with the count of open questions on cards, `U` to filter to them; "Needs feedback" renamed "Waiting for you" |

Also new since farmer's read: Groma, an architecture map (OKF 0.2 files in `groma/`) shown in the
web ui, whose button can install a global CLI from the loopback server.

The direction is the one farmer saw, faster: a derived blocked flag and ready queue, a human inbox,
cross-repository work, progress derived from tasks. Two things moved toward venture and crag:
statuses are per project in its config (venture Q28: the workflow is the store's), and milestones
became the cross-project outcome with derived progress (crag's epic). The format churn farmer
warned of continued: JSON schema 2 -> 3 in a week.

## 3. The model against venture and crag

| Theirs | Ours | Agrees or clashes |
|---|---|---|
| task, one file `backlog/tasks/<prefix>-<n> - <Title>.md` | item, `items/<id>-<slug>.md` | same grain; path and id differ (4) |
| id `TASK-<n>`, a counter; subtasks `TASK-5.1`; prefix letters only | `<prefix>-<base36>`, random, never changes | **clash**: counters collide across branches (they read linked worktrees to pick a free one); ours never do |
| `type` (bug, feature, enhancement, task, chore, docs, spike; configurable) | `kind` (plan, bug, idea, task) | maps; ours is closed by the format, theirs by config (venture's items round puts ours in store.yml) |
| `statuses` in config, first = not started, last = done | `state` (draft, ready, done, dropped) + progress from git; venture Q29: a category per state | **agrees** with Q28 (the store's workflow); **weaker** than Q29: position, not category; no dropped status (a folder) |
| drafts in `drafts/`, their own `draft-` ids, promoted to tasks | `state: draft` (421 of 965 items) | clash: a draft is a place, not a state |
| `completed/`, `archive/` folders | one `items/`, state in front matter | clash: a state change moves the file |
| `dependencies`, `isReady`, `isBlocked`, Flow | `after:`, blocked, `wim next`, `wim graph` (farmer, built) | agrees; ours since farmer |
| `parent_task_id` (their stats call a parent an epic) | none; a plan's `## Tasks` | theirs is a tree of tasks; crag Q1 chose an epic record over a parent of items |
| `milestone` (a file; 2.1: shared across projects, lanes, progress, pace, due date) | crag's epic: an outcome across units, progress derived, ordered by `after:` | **agrees** in purpose; clash in the word (our glossary avoids milestone); theirs has due dates, ours order |
| workspace `projects` (child repos) | the document store tree, spaces, `{store, id}` refs | ours is wider (read-up, register) |
| labels | tags (venture: a vocabulary in store.yml) | maps |
| priority labels (High, Medium, Low) | `priority` 0-4 | maps |
| `## Questions & answers` in the body, `task ask/answer`, `promote-answer` | `.qa.yml` beside the item, typed, `dsm ask/wait` | ours typed; promote-answer was taken into anfs-hzhgq (farmer Q6) |
| `workflow_history`, `field_updated_at`, `updated_date`, `ordinal` written on edits | progress, closed and history read from git | **clash** with FORMAT 7: they write what we derive |
| docs, decisions (statuses configurable) | typed documents, ADRs (MADR) | maps; venture's document types |
| no units | units (a part of the project) | ours only |

## 4. Idea 1: run it on a space's document store as it is

**It does not work, and it is not safe to try on the real repository.**

- **Where it looks**: `backlog_directory` (read only from `backlog.config.yml` at the repository
  root, set at `backlog init`, relative, never moved afterwards); under it the folder names are
  constants (`tasks/`, `drafts/`, `completed/`, `archive/`, `docs/`, `decisions/`,
  `milestones/`: `src/constants/index.ts`). Nothing points `tasks/` at `items/`; a link could.
- **Ids**: every id is `<prefix>-<digits>(.<digits>)*` (`buildIdRegex`, `buildFilenameIdRegex` in
  `src/utils/prefix-config.ts`); the prefix letters only, `anfs` allowed. Our ids are base36: of
  965 items, **5 have all-digit ids** (anfs-5993, anfs-6622, ...) and might load; the rest do not.
- **File names**: `<id> - <Title>.md`, renamed when the title changes (1.56); ours `<id>-<slug>.md`,
  fixed.
- **Fields**: it reads `status`, `dependencies`, `labels`, `created_date`, `parent_task_id`,
  `milestone`; ours are `state`, `after`, `tags`, `created`, `unit`. It keeps unknown front matter
  (1.55), so `unit`, `alias`, `needs` would survive its writes, unread.
- **The first command writes**: a config without `backlog_data_version` triggers the startup
  upgrade (`src/core/upgrade-v1.ts`), which rewrites records and moves done tasks into
  `completed/`; `backlog init` offers to add its block to AGENTS.md and CLAUDE.md; every edit
  adds `workflow_history`, `field_updated_at` and `updated_date`, which wim's rules and FORMAT 7
  do not want.

**An adapter that keeps our format** is a projection into a copy, never the store itself:

- a) **one way, read-only**: `wim export backlog <dir>` writes a Backlog.md project into scratch
  (a counter per item, our id and alias kept as a label and in the title, `state` and Q29's
  category to `statuses`, `after` to `dependencies`, `unit` to a label, epics to milestones once
  crag is built), `filesystem_only: true`, `backlog_data_version` set so no upgrade runs. The
  person browses it, or `backlog browser export` makes a static site of it. Edits there are lost.
  ~2-3 days with tests; breaks when their format or JSON changes (twice in nine days).
- b) **two way**: (a) plus reading their edits back (counter to id, status to state, their history
  dropped, conflicts with wim's own writes): ~1-2 weeks, and fragile against their churn.
- c) **upstream**: non-numeric ids in Backlog.md; its sorting, next id and subtask numbering assume
  digits. Not ours to steer.

Either a) or b) also needs Backlog.md installed, as an anfs package (the declared way), never by hand.
What it buys over our own pages is their polish, which section 8 takes anyway.

## 5. Idea 2: embedded in the anfs ui for one space's items

Depends on idea 1's adapter (it reads only its own files), and then:

- **No authentication**: the server trusts the Host header (`localhost`, `127.0.0.1`, `::1`, the
  configured `browser_hostname`) and an Origin equal to it, else 403; its write API (~70 routes:
  `/api/tasks/:id`, `/api/tasks/move`, `/api/docs/:id/delete`, `/api/groma/install`, ...) is open
  to whoever reaches it. Our ui is reached over the tailnet, from the phone too.
- **An iframe** pointing at `localhost:6420` works only on the machine itself; from the phone it
  would have to listen on the tailnet name, unauthenticated.
- **A proxy** under our path (`/anfs/technical/backlog/...`) fails: the SPA's routes and API calls
  are absolute (`/api`, react-router's basename only for a workspace project's `/p/<id>`); a proxy
  would rewrite Host, Origin and every path, and break on each release.
- One Bun server per space, a service to supervise, kept in step with wim's writes.
- The static export (`backlog browser export`, what the person's second link is: the HTML carries
  a `backlog-snapshot` JSON) avoids the server and its writes: a read-only board of the
  projection, served as files. It is still the projection of 4a, and its snapshot is an internal,
  unversioned shape of their types.

**Verdict: no.** At most 4a plus the static export, to look at our items in their ui once.

## 6. Idea 3: its ui lifted wholesale into ours

- **Licence allows it** (MIT: copy with the notice).
- **The stack does not**: a React 19 SPA of ~30k lines `.tsx` (Board, TaskDetails, TaskFlowView,
  Statistics, SearchDialog, MilestoneLanes, ...) calling its own REST API and an SSE stream
  (`record-events`), its state in React contexts. To Phlex it is not a port but a rewrite: our
  pages are server-rendered (Roda, Phlex, ruby_ui, Turbo, Stimulus), and the rule is that the ui
  calls the CLI over RPC, never its own logic. Mounting it as a React island means a second ui
  stack in anfs/ui, a JS build, and an adapter API shaped like theirs over wim: the cost of 4b
  plus a frontend to keep.
- **What ports cleanly**: the chart components (`src/web/components/charts/`: Sparkline,
  DonutChart, ActivityHeatmap, StackedBar, HistogramChart, TreemapChart, `scales.ts`) are small
  SVG maths, rewritable as Phlex SVG with the notice; the board and panel layouts as CSS ideas.

**Verdict: no wholesale; lift the designs, port the charts' maths with the MIT notice.**

## 7. Idea 4: our ui and core rewritten in TypeScript, Backlog.md an extension

- **Its language and runtime**: TypeScript on Bun, confirmed (package.json, `Bun.*` calls,
  bun.lock); the person's guess was right.
- **Backlog.md is an application, not a library**: no plugin or extension API, its core assumes
  its own files (section 4). "Backlog as an extension" would be a fork reshaped to our format: the
  ids, folders, states, history and Q&A model all change, so the fork stops taking upstream.
- **The scale on our side**: kernel ~80k lines of bash in 33 packages, extensions ~14k in 67, with
  ~93k lines of bats; the ui and its plugins ~14k lines of Ruby (no tests counted). A rewrite is
  months, against the person's defaults (Ruby; Roda and Phlex for anfs's own apps; bash for the
  core's tools, `anfs tool`'s libraries), and it would leave the ui's other plugins (agm, pcm,
  pmm, fleet) behind.
- **What it would buy**: their ~30k lines of ui, already built. What it would cost: every tool,
  its tests, the CLI-first rule's RPC, and the toolkit's identity as bash tools anyone can read.

**Verdict: no.** Revisit only if the person's defaults change for other reasons.

## 8. What to lift as UX, page by page

Our pages (wim's plugin): Items (the list, `/items`), Board (`/items/board`), Waiting on you
(`/items/waiting`), an item (`/items/:id`, its graph both ways), a unit (`/units/:unit`); dsm's:
Documents, Decisions, Search (`/docs/search`), Questions, Register. Keys today: J/K, S, P, ⌘K (the
palette), ⌘. (copy id), ⌘⇧. (copy branch).

| # | Theirs | Lands on (ours) | CLI first |
|---|---|---|---|
| 1 | **Task side panel** with a shareable link (`/board?label=bug&task=TASK-42`), Esc back to the same spot | Items and Board: a side peek of the item page in a Turbo frame, `?item=<id>` in the URL; xhlj's option B ("Space opens a side peek"), never built | none: the item page exists |
| 2 | **Statistics**: tabs Pulse & flow, Bottlenecks & aging, Delivery & rigor, Workload & hotspots, Portfolio; tiles (ready now, blocked, waiting on you, weekly pace, median lead time), activity heatmap (16 weeks), throughput and open scope, top unblockers, stale and aging WIP, drafts to triage with the oldest's age | a new Stats page in wim's plugin, per store and per unit; derived from git (trailers give started and merged; theirs from written history), so ours is the more honest | `wim stats --json` (new) |
| 3 | **Flow**: open tasks in dependency order, ready now, what each unblocks | a Flow page over `wim graph show` (layers, depth, unblocks: built for farmer, no store-wide page yet) | exists |
| 4 | **Board**: drag between columns, lanes (by milestone), subtask progress and an amber `?` with open questions on cards, `U` filters to them, cards travel when a status changes elsewhere | Board: drag calls `wim update <id> state=` over RPC; lanes by unit now, by epic after crag; the `?` count from `.qa.yml`; Tasks progress from `tasks_done`; a Turbo stream on index change | `wim update` exists |
| 5 | **Search dialog** anywhere, arrows and Enter, across tasks, docs and decisions | the ui's layout (ui core): a `/` popover over `dsm search --json`, landing on dsm's Search page for more | exists |
| 6 | **Keys**: `?` for the list of keys, `Shift+Y` copy menu (id, path, full path, URL), `1`-`9` tabs | the ui's keys controller: a `?` overlay; ⌘. grows a copy menu (id, branch, path, link) | none |
| 7 | **Waiting for you** merges questions, proposed decisions and drafts | Waiting on you: add proposed ADRs and old drafts | `dsm decision list` exists |
| 8 | **File collisions and hotspots** (tasks touching the same files, from `modified_files`) | Stats and agm: items whose commits touch the same files, a warning when two jobs' items overlap (ours from trailers, nothing written) | `wim stats`, an agm check |
| 9 | **`--revision`** on edits (refused if changed since read) | already built: `wim update --if VERSION` (the file's blob, show's and list's `version`; 75 when changed); the contract's `version`, which Backlog.md's revision maps onto | exists (corrected 2026-12-28: this row first said none) |
| 10 | **Definition of Done** checked on finishing (`--force`) | venture's items round: Q29's transitions and guards (the spike's packaged hooks) | wim |

Not lifted: i18n (one language here), the TUI (the person works in the ui and chat), the static
export (the ui is reachable on the tailnet), Groma's installer (installs software from a web
button).

## 9. Re-scoped: pluggable task backends (2026-12-28)

The person re-scoped the item to a plan (task backends). What follows is the survey under it.

### 9.1 The contract today, and who keeps to it

wim's commands under cowbell's grammar (anfs-gptfs): `wim [item] list|show|create|update|remove`,
`wim log create`, `wim graph show`, `wim next`, `wim count`, `wim unit ...`, `wim feature list`,
`wim decision list`, all with `--json`; RPC `wim.item.*` (the SDK's generated `tools/wim.rb`, so
the shapes are typed); events `item.created|updated|removed`. Today's `wim show --json` keys:
after, alias(es), assignee, blocked(_by), blocks, body, sections, kind, state, priority, unit,
tags, needs(_line), refs, links_to, linked_from, backlinks, documents, files, path, url,
version, progress, commits, branches, merged, unmerged, tasks_done/total, depth, unblocks,
closed, created, updated. `wim update --if VERSION` already refuses a stale write (75).

Who uses only the contract (rg over kernel, extensions and anfs/anfs with hidden directories, tests
and Markdown excluded): the ui's wim and dsm plugins (RPC only: `anfs.wim.item.list|show|update`,
`anfs.wim.graph.show`, `anfs.wim.feature.list`, `anfs.wim.decision.list`, `anfs.dsm.search`,
`anfs.dsm.record.question.list`, `anfs.dsm.record.answer`; no file reads in their lib/ or
views/); agm, cxm, rsm, vrm (the CLI). No package outside dsm and wim reads `items/`, the index or
dsm's library; concert (anfs-860hm) made that a rule with a ratchet in `tests/ownership.sh`.

What reads the native files directly, all inside dsm and wim:

| Where | What it reads |
|---|---|
| `wim/lib/wim/{items,write,graph,lint}.sh` | the item files, through dsm's format library: becomes backend 1 |
| `dsm/lib/dsm/index/index.sh` | `items/*.md`, attachments (`items/<id>-...<part>.md`, `items/<id>/...`), `items/*.qa.yml` by path glob; search.sh and counts.sh over the index |
| `dsm/lib/dsm/format/qa.sh` | the Q&A sidecar `items/<id>.qa.yml` beside the item: `dsm ask|answer|wait`, `dsm question list|show` |
| `dsm/lib/dsm/format/refs.sh` | references and backlinks between records |
| `dsm/lib/dsm/format/{records,format,docs}.sh` | `dsm show|list` of any record, attachments (`dsm doc create --attach`) |
| `dsm/lib/dsm/format/migrate.sh` | format migrations |
| `dsm validate`, `wim validate` | the item rules on the files |
| `path` in `wim show --json`, `dsm record show --json` | kept for a person's editor (concert Q10) |

Backend-independent already: progress from trailers (`dsm git history`, `trailers.awk`; agm's
commit-msg check adds `Dsm-Item:`; rsm's claims; vrm's gate), since it reads git and needs only an
id it can resolve.

### 9.2 Precedents for the pattern

- vsm and its backends: `meta.vsm.backend: bitwarden` in extensions' bitwarden package, sourced from
  `~/.local/lib/vsm.d/bitwarden/` (`vsm_plugin bitwarden`, functions `_vsm_bitwarden_*`) and
  wrapping the `bw` CLI; 1password the same.
- agm's harness adapters: `lib/agm.d/<harness>/` in the claude, opencode, pi, herdr and bosun packages.
- The developers' glossary: **adapter**, "a stack package's side of a contract, which core
  discovers and never names".
- chorus's decision 2 (records/mwuwe6que9-chorus.md, 2026-12-11): "Independent of the document source ... It
  ships one source, its default format; others are adapters behind the same interface ... Nothing
  in chorus's checks, briefs or hooks reads a source's files directly: they ask the source."
  Decision 17 deferred the other sources; FORMAT.md 6 (farmer) deferred the adapters.

### 9.3 The mappings

| Common model | Quire (placeholder), native | Backlog.md 2.1 | Linear (sketch) |
|---|---|---|---|
| id | `<prefix>-<base36>` | `TASK-<n>` (its prefix; default `task`) | `TEAM-<n>` |
| title | `title` | `title` | title |
| kind | `kind` | `type` (bug, feature, task, chore, docs, spike, ...: a table in the package) | a label |
| state, category | `state` + Q29's category | status by position (first open, middle active, last done); `drafts/` open (draft); `archive/` dropped | workflow state type: triage and backlog open, unstarted open, started active, completed done, canceled dropped (*unsure*: from memory) |
| after | `after:` | `dependencies` | blocked-by relations |
| tags | `tags` | `labels` | labels |
| priority | 0-4 | high, medium, low (1, 2, 3) | 0-4 (urgent .. none) |
| unit | `unit` | none (a label `unit:<name>`, or the overlay) | team or a label |
| epic | crag's `epic:` | `milestone` | project |
| body | sections | sections, between SECTION markers | description (Markdown) |
| questions | `.qa.yml`, typed | `## Questions & answers`, text (`task ask/answer`) | comments |
| log | `## Log` or `.log.md` | Implementation Notes, comments | comments |
| version | the file's blob | `--revision` | `updatedAt` |
| path | yes | yes | none |
| commits per write | yes | none (`autoCommit: false`) | none |
| progress from trailers | yes | yes (its ids are stable through renames) | yes, and Linear reads its ids in branches |

### 9.4 The name

The coordinator proposed **Quire**, a gathering of pages bound together (quire.md); the person
said "yes, Quire for now". It is crowded in this very category: **Quire** (quire.io) is a
project-management SaaS ("The best project management software that actually helps remote teams
plan, collaborate...", its page read 2026-12-28). A placeholder only; domain-modeling settles it.

### 9.5 Sources for part 9 (read 2026-12-28)

kernel `packages/wim`, `packages/dsm` (lib, ui), `containers/ui`, `distro/lib/anfs/verbs`;
extensions `packages/bitwarden`, `packages/1password`, the agm.d adapters; records/mwuwe6que9-chorus.md
(decisions 2 and 17); FORMAT.md 6; anfs-gptfs, anfs-860hm (Q3, Q9, Q10), anfs-pfjaa (Q28-Q32),
anfs-e1zqi, anfs-941c, anfs-9lut; https://quire.io/.

## Sources (read 2026-12-28)

- https://github.com/MrLesk/Backlog.md at 4c98c50: README.md, ADVANCED-CONFIG.md,
  CLI-INSTRUCTIONS.md, MIGRATING-TO-2.0.md (listed), LICENSE, package.json, backlog/config.yml and
  backlog/tasks, src/constants/index.ts, src/utils/prefix-config.ts, src/utils/terminal-status.ts,
  src/core/config-schema.ts, src/core/upgrade-v1.ts, src/core/statistics-model.ts,
  src/server/index.ts, src/server/project.ts, src/server/record-routes.ts,
  src/web/lib/browser-snapshot.ts, src/web/lib/api.ts, src/web/App.tsx, src/web/i18n/locales/en.ts.
- https://api.github.com/repos/MrLesk/Backlog.md (stars, forks, licence), `/releases?per_page=30`
  (v1.48.0 to v2.1.1), `/commits?since=` (90 days and since 2026-12-19), `/contributors`.
- https://mrlesk.github.io/Backlog.md/backlog/#/tasks: its HTML (a `backlog browser export`
  snapshot of 2.1.0); not seen rendered (no browser used).
