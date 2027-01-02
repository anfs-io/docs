---
type: document
kind: review
id: 2wtwf4lucb
title: "The chorus document format: a review, and chorus format v2 (2026-12-15)"
created_at: "2026-12-15T18:34:53+08:00"
---

# The chorus document format: a review, and chorus format v2 (2026-12-15)

Asked by the person: the format (units, plans, logs, ROADMAP, BACKLOG) "was conceived about a
year ago and before Google release[d] OkF and lots of other changes in the AI ecosystem"; it will
soon be applied across several projects (cnfs, LGAT and others) through chorus. A review only:
no existing doc was changed. Read: the chorus skill and its `references/method.md` (installed
copy and stack's), `stack/packages/chorus` (README, `chorus`, `report/report.sh`), this repo's
README, ROADMAP, BACKLOG, DELIVERABLE, `units/` (chorus, workflow, machines, vsm, remote-agents,
agents, the frontmatter of every unit, plan and log), `notes/`, `adr/`, `dev-process/`,
`reports/`, the docs' git log, and LGAT's and cnfs's doc trees for portability. Web sources are
at the end of section 4.

## 1. Verdict

**Evolve it; don't replace it.** The bones are right and, as it turns out, close to where the
industry has landed: markdown files with YAML frontmatter in git, one directory per piece of
work, a design doc (plan) apart from what happened (log), decisions written beside the work, and
a tool outside the project that reads it. Google's OKF (section 4.1) is the same idea made
generic, and spec-kit and Kiro use the same per-feature folder.

What fails is not the structure but three habits that don't scale past one agent at a time:

1. **Status is written by hand, in prose, in up to six places** (unit, plan, log, ROADMAP,
   BACKLOG, DELIVERABLE). It drifts, and the reports repeat the drift.
2. **BACKLOG.md is one shared 99 KB file** that every agent edits. It collides, and its items
   have no identity.
3. **Nothing is typed or has a stable id.** Statuses are sentences, markers are improvised,
   plans are found by their position (`unit/NN`), and the tool falls back to phrase matching.

The fix is a written, versioned, lintable spec ("chorus format v2", section 6) with four rules:
**write intent, derive progress** (from git); **one file per backlog item**; **ids never change**;
**a closed set of fields and markers that `chorus lint` checks**. Most of the migration is
scripted; the one step that needs a quiet window is splitting the BACKLOG.

## 2. What works (keep)

- **Markdown + YAML frontmatter + git.** Readable by people and every harness, diffable,
  offline, no service. OKF, spec-kit, Kiro, Backlog.md and MADR all chose the same. Keep it.
- **Unit → plan → log.** A plan is a long design doc an agent can execute in one session; the
  log is what actually happened. This maps to spec-kit's spec/plan/tasks and to Jira's
  epic/issue/comments (dev-process Thread 1), and is better than a tracker for long specs. Keep.
- **Plans as compaction boundaries** with a Context section listing files to read
  (method.md). This is the part of the method that has aged best. Keep.
- **Chorus outside the project** (chorus decisions 1-2): the project never depends on chorus;
  the source is an interface. Keep; it is what makes portability possible.
- **Facts first, AI narrative second, mechanical checks after** (../items/anfs-8xxb-report.md). The right
  architecture: it is exactly why a typed format pays off, since every typed field removes a
  heuristic from `report.sh`.
- **`**Needs the person:**`**: the one marker that was designed rather than improvised. Keep it,
  and back it with a field (6.4).
- **DELIVERABLE.md's checkable milestones** and "no percentages". Keep; make the unit list
  explicit (6.7).
- **Decisions numbered inside the unit, with who and when** ("Decision 20 (the person,
  2026-12-15)"). Traceable and cheap. Keep the habit; give it a parseable shape (6.6).
- **notes/ for evaluations** (cim-eval, orchestrators-eval, multi-machine): one file each, no
  ceremony. Keep, add `type: note`.

## 3. Problems, ranked

### P1. Status is written, in prose, in many places, and drifts (severity: high)

- **The 2026-12-15 evidence:** secrets/02, secrets/03 and machines/01 said "branch ... not
  merged" days after merging; the first direction report repeated "still on unmerged branches"
  (BACKLOG "Stale plan statuses mislead direction"; fixed by hand in docs `0c92a80`).
  `records/9s74kxc69o-secrets.md` still reads "03 not merged" today.
- **The same failure, earlier:** dev-process Thread 1 found units saying `pending` for merged
  work and the tracking stopped for 149 commits (2026-10-24 on). The cure then was "write status
  more carefully"; it did not hold.
- **Where status is written today:** a unit's `status:`, a plan's `status:`, a log's `status:`,
  a ROADMAP line (checkbox *and* strikethrough *and* "(done 2026-12-15: core ...)"), a BACKLOG
  entry (`~~...~~`, `**Done**`, `**Done:**`, "Done, not reproduced"), DELIVERABLE's Status
  column. machines/09 alone carries its state in five of these.
- **The values are sentences.** Of 121 plans, 42 have a `status:` (79 have empty or no
  frontmatter); of 99 logs, 42. The values seen include `complete` (28), `done` (17), `merged`
  (5), `built` (4), `verified`, `partial`, `in_progress`, and dozens of one-off sentences
  ("Linux half done 2026-12-15 (core 86e17ae, pmm 0.9.0, ...); macOS half not started"). Of 41
  units, 9 say `pending`; the rest are sentences up to 300 characters. `report.sh` shortens them
  and hopes.
- **What is actually unknowable from git** is small: whether a plan is *meant* to be done,
  dropped or waiting for someone. Merged or not, active or not, when, in which repos: git knows.

### P2. BACKLOG.md: one shared, unbounded file (severity: high)

- 1,738 lines, 98,869 bytes (about 25k tokens): too large to read in a session, so agents
  append without reading, and duplicates and stale entries accumulate.
- **Hot spot:** 54 commits touched it in the last two days (of 111 docs commits). With several
  agents on one checkout, an agent's commit twice swept up another agent's uncommitted BACKLOG
  edits (the person's report, 2026-12-15); dev-process README records the same in core
  (`3467454` carried another agent's `registry.bats` change).
- **It mixes five kinds of thing** with no field to tell them apart: ideas, tool bugs (eight
  `r-2026...` reports appended by `anfs report`'s file backend, about 100 lines each with
  diagnostics), follow-ups of finished plans, chorus findings, and done entries kept for history
  (42 struck-through lines).
- **No identity.** An item is a bold phrase; moving it to a unit, linking it from a plan or a
  commit, or closing it means quoting text. The report detects "added" and "done" by diffing
  lines with regexes.

### P3. No stable ids; plans are numbered by order and renumbered (severity: medium-high)

- shell-frameworks `02-oh-my-bash` became `03-oh-my-bash` (ca99f35); `chorus/09-report` became
  `records/anfs-8xxb-report.md` (7fd9b64). Every commit message, ROADMAP line, DELIVERABLE row and report
  that said the old name now points nowhere, and `report.sh` groups commits by `unit/NN` taken
  from messages and paths.
- Order is improvised past the numbers: `02a-bus.md`, `02b-dispatch.md`, `06b2-global.md`,
  `04a-log.md`, log files named per sub-plan. The regexes in `report.sh` allow `[0-9]{2}[a-z]?`
  and miss `06b2`.
- Plan dependencies live in prose ("after 09", "needs psm's space scope first").

### P4. Markers and decisions are improvised; the tool reads phrases (severity: medium)

- Waits: `**Needs the person:**` (designed), plus "waits for the person", "the person's step",
  "by hand, before", "needs you" (the fallback list in `report.sh`). Done: `**Done**`,
  `**Done:**`, `~~...~~`, `[x]`. Decisions: found by the regex
  `(Decided|Decision [0-9]+|Agreed)[^.]{0,40}\(the person` or a numbered bold item in a unit.
- Every new phrasing is either missed or another regex. A marker that is not in a closed list
  and checked by a linter will drift the same way statuses did.

### P5. The format has no single spec, and its copies disagree (severity: medium)

- **Three descriptions, none authoritative:** the skill's `references/method.md` (still
  describes `chorus/units/`, the foundation/production/platform tiers and logs with
  `status: complete`, none of which this repo does), this README's "Repository layout", and the
  chorus README's "Chorus documents".
- **The installed skill is stale:** `~/.claude/skills/chorus` is a copy from 2026-12-11; stack's
  `skills/chorus` has the "What waits on the person" section (chorus 0.6.0) and the installed one
  does not. The agent that read the skill this session got the old rules.
- Nothing validates a document. `chorus ls` tolerates anything; a broken file is "left out".

### P6. Parallel agents share one docs checkout on main (severity: medium)

- `git worktree list` shows one docs worktree, on main; the docs are not a governed repo, so
  every agent commits there directly. With `git add` then `git commit`, whatever another agent
  staged rides along (P2's sweeps).
- **Agents are indistinguishable in history:** all 426 commits have one author; the 52 commits of
  2026-12-15 carry one and the same `Claude-Session` trailer. "Which agent wrote this status" is
  not answerable.

### P7. Units become decision logs; ROADMAP duplicates status (severity: medium-low)

- `records/mwuwe6que9-chorus.md` is 269 lines (20 KB) and `records/v2w88ouq21-config.md` 23 KB: case, 20 decisions, a
  revision, a review table, plans, open questions and criteria in one file, decisions numbered as
  list items with no anchors. ADRs exist but were used twice, in two different shapes
  (`op-001` from February, `anfs-001`).
- ROADMAP.md (37 KB) holds the order, a done-history with commit hashes, the reasoning for the
  order, and a second checklist from October: three jobs, one file.

### P8. Portability: anfs's vocabulary is baked in (severity: medium, rising)

- The format assumes "the person", a DELIVERABLE table of a set shape, units named after
  packages (the report's "a commit with no plan counts for the unit its package is named
  after"). The records/anfs-8xxb-report.md "Next" already lists this as work.
- **LGAT already has its own format** (`lgat/next/docs/AGENTS.md`): an Obsidian vault with
  `canon/`, `decisions/NNNN_title.md`, `spec/`, `_gtd/`, and a `status` frontmatter meaning
  *how settled* a document is. cnfs has `doc/adrs`, `doc/notes`. Chorus v2 must coexist with
  those, not overwrite them, and must not reuse the word `status` for a different meaning.

## 4. The landscape (late 2026), and what each offers this format

### 4.1 OKF, Google's Open Knowledge Format: identified

**What it is.** An open, vendor-neutral specification from Google Cloud for packaging knowledge
as a directory ("bundle") of markdown files with YAML frontmatter, for agents and people to read.
Announced on the Google Cloud blog in June 2026 as v0.1 ("formalizes the LLM-wiki pattern"); v0.2
added trust and freshness fields; development has since moved to an independent GitHub
organization, `open-knowledge-format`, now at **v0.3**, Apache-2.0, with a validator and Agent
Skills (`okf-generate`, `okf-consume`) and Claude/Antigravity plugin manifests. Google's
Knowledge Catalog ingests OKF bundles. Its origin is data catalogs (BigQuery tables, metrics),
not project management.

**What it standardizes (v0.3):**

- One concept per file; **the path is its identity**; the directory tree is the only implied
  hierarchy; ordinary markdown links are untyped edges (typed relations deferred to a later
  version).
- **Exactly one required field, `type`** (any string; unknown types must not be rejected).
  Optional: `title`, `description`, `resource` (URI of the thing described), `tags`, `status`
  (`draft | stable | deprecated`, absent = stable, plus `superseded_by`), `generated: {by, at}`,
  `verified: [{by, at}]` (trust tiers: unverified, machine-confirmed, human-reviewed, counting
  only verifications at or after `generated.at`), `stale_after`, `sources` (with `id` for
  per-claim footnotes). Actors are `<producer>/<version>`, `human:<id>` or `process:<id>`.
- **Reserved files:** `index.md` (navigation; only the bundle root's may carry frontmatter:
  `okf_version`, `title`, `description`, `license`) and **`log.md` (no frontmatter; date headings
  `YYYY-MM-DD`, newest first)**.
- Conformance: frontmatter parses; reserved files have their shape. Consumers must tolerate
  unknown keys, unknown types, broken links, missing indexes.

**How it relates.** OKF is a *knowledge* format, not a work tracker: it has no notion of a task,
an owner, a dependency or progress, and its `status` is about settledness (like LGAT's), not
work. It overlaps with chorus where chorus holds knowledge: units' cases and decisions, notes,
ADRs. Three things are worth taking:

1. **`type` on every document**, so one parser can tell a unit from a plan from a note without
   relying on its path. Free, and it makes the docs a valid OKF bundle for any OKF consumer.
2. **`generated` / `verified` with actors.** Most of these docs are written by agents and
   confirmed by the person; OKF has a standard way to say which, and to say when a human last
   checked. That answers P6's "which agent wrote this" for documents, and lets a report say
   "unverified" instead of repeating an agent's claim as fact.
3. **Don't overload `status`.** OKF (and LGAT) use `status` for settledness. Chorus should call
   work state something else (`state`) and leave `status` free for OKF's meaning.

One conflict: OKF reserves `log.md` for a frontmatter-less, date-headed history. Chorus's
`log.md` has frontmatter. v2 resolves it in OKF's favour (6.3), since a log's frontmatter
mostly carried status, which v2 derives anyway.

Confidence: high. "OkF" in the person's words is this; no other Google release by that name was
found.

### 4.2 Spec-driven development: GitHub spec-kit, Kiro

- **spec-kit:** a project `constitution.md` (rules every feature obeys), then per feature
  `specs/<NNN-feature>/spec.md` (what and why), `plan.md` (how), `tasks.md` (checkbox lines
  `- [ ] T012 [P] [US1] description with file path`: sequential ids, `[P]` = parallel-safe,
  story labels), and `/speckit.analyze`, a consistency check across them and the constitution.
  **Offers:** the constitution is what AGENTS.md plus the workflow's rules already are here; the
  `[P]` marker and a file path per task are a cheap way to say what may run in parallel; an
  "analyze" pass is the precedent for `chorus lint`. It does not solve status (tasks are ticked
  by hand) or multi-agent collisions.
- **Kiro:** `.kiro/specs/<feature>/requirements.md` (user stories, EARS acceptance criteria),
  `design.md`, `tasks.md`, and `.kiro/steering/` (product, tech, structure). **Offers:** EARS
  ("When <trigger>, the <system> shall <response>") makes a plan's Verification section
  checkable; worth suggesting in the plan template, not requiring.

Both confirm the unit/plan grain. Neither is a reason to rename `plan.md`.

### 4.3 Decision records: MADR

MADR 4's template: frontmatter `status`, `date`, `decision-makers`, `consulted`, `informed`;
sections Context and Problem Statement, Decision Drivers, Considered Options, Decision Outcome
(Consequences, Confirmation), Pros and Cons. **Offers:** a shape for anfs's ADRs, which today
have two. Its `status` (`proposed | accepted | rejected | deprecated | superseded by ...`) is a
decision's lifecycle and fits OKF's `status` meaning closely enough to keep. LGAT's
`decisions/NNNN_title.md` is already MADR-like.

### 4.4 Agent instructions: AGENTS.md, Agent Skills

- **AGENTS.md** is now a Linux Foundation (Agentic AI Foundation) project, the cross-harness
  convention for repo-level agent instructions. **Offers:** where a project tells *any* agent
  that its docs follow chorus format v2 (one line and a link), without depending on chorus.
- **Agent Skills** (`SKILL.md`, agentskills.io) are an open standard with a reference validator
  (`skills-ref`). **Offers:** the chorus skill already is one; the problem is distribution (P5:
  a stale copy). psm should link, not copy, or check the installed copy's version.

### 4.5 Agent-native trackers

- **beads (`bd`):** issues in a Dolt (versioned SQL) database in the repo, **hash ids**
  (`bd-a1b2`, hierarchical `bd-a3f8.1`) "to prevent merge collisions in multi-agent/multi-branch
  workflows", typed dependencies (`blocks`, `related`, `parent-child`, `supersedes`), `bd ready`
  (work with no open blockers), atomic `--claim`, and "memory decay" summarizing old closed
  issues. JSONL is an export, not the truth; the embedded mode is single-writer.
  **Offers:** hash ids, typed `blocks` edges, and "ready = no open blockers" are exactly what the
  backlog lacks. **Not adopted wholesale:** a database is not a design doc, the person can't
  read it in Obsidian, and DELIVERABLE (decision 17) already puts beads under "later, as an
  orchestrator plugin".
- **Backlog.md:** one markdown file per task (`backlog/tasks/task-12 - Title.md`), YAML
  frontmatter (`id`, `title`, `status`, `assignee`, `labels`, `dependencies`, `created_date`),
  ids by prefix, a CLI, MCP and a board; it shows tasks from other branches and **worktrees**
  and tracks status, labels and assignee changes per branch. **Offers:** proof that one file
  per item in git works with parallel agents, and the shape v2's backlog takes.
- **git-issue / git-bug:** issues in `.gitissues/` files, or as git objects. **Offers:** same
  lesson; nothing beyond Backlog.md.

### 4.6 Trackers as backends: GitHub Issues, Linear, Jira

- GitHub now has sub-issues and issue types (GA 2025) and **issue fields**, typed custom fields
  per issue type (GA July 2026). Linear has agent sessions and *delegation* (a human assignee,
  an agent delegate; session state tracked from the agent's activity, not written by it).
- **Offers:** a v2 backlog item's fields map one-to-one onto issue type + issue fields (kind,
  state, needs, unit), so a GitHub or Linear source adapter (chorus decision 2) becomes a field
  mapping, not a redesign. Linear's "state from activity, never written" is the same rule as
  v2's derived status. Plans stay files: they are long specs, and trackers are poor at those.

### 4.7 Other conventions now common

- **Commit trailers as the link from code to work** (`Refs:`, `Closes:`, Gerrit's `Change-Id`):
  one parseable line per commit, read by `git log --format='%(trailers:key=...)'`. This is how
  v2 derives "merged" without anyone writing it.
- **Karpathy's "LLM wiki"** (the pattern OKF formalizes): an index the agent reads first, small
  linked pages, a log. `chorus brief` is already the index; keep it generated, never committed.

### Sources

- OKF: [Google Cloud blog, introduction (2026-06)](https://cloud.google.com/blog/products/data-analytics/how-the-open-knowledge-format-can-improve-data-sharing);
  [v0.3 repository](https://github.com/open-knowledge-format/open-knowledge-format) and
  [SPEC.md](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md);
  [the deprecated Google repo, v0.2](https://github.com/GoogleCloudPlatform/open-knowledge-format);
  [the original snapshot in knowledge-catalog](https://github.com/GoogleCloudPlatform/knowledge-catalog/tree/main/okf);
  [Karpathy's LLM Wiki gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f);
  commentary: [heise](https://heise.de/-11332310), [GitBook](https://www.gitbook.com/blog/what-is-okf-open-knowledge-format).
- spec-kit: [Microsoft dev blog](https://developer.microsoft.com/blog/spec-driven-development-spec-kit),
  [quickstart](https://raw.githubusercontent.com/github/spec-kit/master/docs/quickstart.md),
  [tasks command](https://www.mintlify.com/github/spec-kit/commands/tasks).
- Kiro: [specs](https://kiro.dev/docs/specs/), [feature specs](https://kiro.dev/docs/specs/feature-specs/).
- MADR: [adr.github.io/madr](https://adr.github.io/madr), [template](https://github.com/adr/madr/blob/develop/template/adr-template.md).
- AGENTS.md and AAIF: [Linux Foundation](https://www.linuxfoundation.org/press/linux-foundation-announces-the-formation-of-the-Agentic-ai-Foundation),
  [OpenAI](https://openai.com/index/agentic-ai-foundation/). Agent Skills: [agentskills.io](https://agentskills.io/).
- beads: [README](https://github.com/steveyegge/beads). Backlog.md: [README](https://github.com/MrLesk/Backlog.md).
  git-issue: [docs.rs](https://docs.rs/git-issue).
- GitHub: [sub-issues and issue types GA](https://github.blog/changelog/2025-04-09-evolving-github-issues-and-projects/),
  [issue fields GA](https://github.blog/changelog/2026-07-02-issue-fields-are-now-generally-available).
  Linear: [agent interaction](https://linear.app/developers/agent-interaction), [agents in Linear](https://linear.app/docs/agents-in-linear).

## 5. Recommendations, ranked

| # | Recommendation | Benefit | Cost | Chorus changes |
|---|---|---|---|---|
| R1 | **Derive progress from git; write only intent** | P1 gone: "not merged" can no longer be written | trailer habit; a script for old statuses | yes: `lint`, `ls`, report read trailers |
| R2 | **One file per backlog item**, `backlog/<id>-<slug>.md` | P2: no collisions, items addressable | one split script, a quiet window | yes: report reads files, `chorus note` writes one |
| R3 | **`git commit --only -- <paths>`, never a commit of the whole index** | P6 sweeps stop today | a line in the skill | no (optional `chorus commit` wrapper) |
| R4 | **Ids never change**; plan numbers are ids, not order | P3: references survive | a lint rule; order moves to `after:` | yes: lint, report |
| R5 | **One versioned spec, `FORMAT.md` in stack/chorus, checked by `chorus lint`** | P4, P5: a closed set of fields and markers | writing the spec (section 6 is the draft), the linter | yes: new `lint` |
| R6 | **`type` on every document, OKF-compatible** | one parser; OKF consumers read the docs | a scripted frontmatter pass | small |
| R7 | **Decisions as headings with ids; cross-cutting ones as MADR ADRs** | traceable, linkable, parseable | new decisions only | report's decision detection |
| R8 | **ROADMAP is order only; DELIVERABLE names units explicitly** | P7; direction stops guessing units by words | a rewrite of two files | report reads the lists |
| R9 | **Agent identity in commits and documents** | who wrote what; "unverified" claims marked | a trailer; `generated`/`verified` fields | brief sets the trailer value |
| R10 | **Install the skill by link and check its version** | P5's stale copy | psm/ppm change | `chorus hooks status` reports skill version |

**R1. Derive progress; write only intent.** A plan's frontmatter carries `state`, set by a
decision and changed rarely: `draft`, `ready`, `done`, `dropped`. Everything about progress is
computed: *active* (a branch or worktree named for the plan, or commits with its trailer not yet
on the default branch), *merged* (every trailered commit reachable from its repo's default
branch), *when* (first and last trailered commit). A commit for plan machines/09 carries
`Chorus-Plan: machines/09`. A unit's progress is its plans'; ROADMAP and DELIVERABLE show
computed status, never store it. `chorus lint` flags the contradictions a person can't see:
`state: done` with unmerged commits ("done but not merged"), commits on the default branch for a
`draft` plan, a `ready` plan with merged commits and no log. *Migration:* a script maps today's
status sentences to `state` (table in 7.1), the person reviews the ambiguous ones; old commits
keep being matched by `report.sh`'s message/path heuristics as a fallback; trailers from now on.

**R2. One file per backlog item.** `backlog/b-7k3q-pmm-show-snapshots.md`, frontmatter typed
(6.5). New items are new files, so two agents never touch the same file; closing one is a
one-line edit of that file. Random short ids (beads' lesson) need no counter. `anfs report`'s
file backend writes its reports as `kind: bug` items. A `chorus backlog` (or `ls backlog`) view
replaces reading 99 KB. *Migration:* a script splits BACKLOG.md by its top-level bullets and `##`
report sections (7.1, step 4); BACKLOG.md becomes a one-paragraph pointer.

**R3. Commit only your paths, atomically.** `git commit --only -m "..." -- <paths>` commits
exactly those paths from the working tree and leaves whatever else is staged alone (checked in a
scratch repo: another file staged before the commit stayed staged, uncommitted). A new file must
be known to git first (`git add -- <new files>` immediately before; `--only` refuses an untracked
path), and that brief window is harmless once *every* agent commits with `--only`: the sweep
happens only when an agent commits the whole index. Put it in the chorus skill's Working list and
the anfs-dev working agreements. This alone stops the sweeps; R2 then removes most contention.
An optional `chorus commit <paths> -m` wraps it and adds the trailers (R1, R9).

**R4. Ids are immutable.** A plan's directory number is allocated once (the unit's highest + 1)
and never changed; it is an id, not a position. Order and dependency are `after: [ids]` in the
plan and the order in ROADMAP. A plan that moves to another unit keeps a `moved_to:` stub (or
the report maps `moved_from:`). No sub-letters for new plans (`02a`, `06b2`): a follow-up is a
new plan with `after:`; existing ones are grandfathered ids. `chorus lint` refuses a renamed plan
directory (git's rename detection on `units/*/*/`).

**R5. One spec, linted.** Section 6 becomes `stack/packages/chorus/FORMAT.md` (`format: 2`),
the skill's method.md shrinks to the *how to work* and links the spec, this README's layout
links it. `chorus lint [path]` checks it (6.9), `--json` for the ui; warn first, then a docs
pre-commit hook once the backlog is split.

**R6. `type` everywhere, OKF-compatible.** Add `type:` (and `id:`) to every unit, plan, note,
ADR, item. The docs then are a conformant OKF v0.3 bundle (bar old logs, R1's migration), and
chorus can tell document kinds apart without path rules. Don't adopt OKF's `index.md` files as
committed artifacts: generated indexes are a collision hot spot; `chorus brief`/`ls` is the
index.

**R7. Decisions with ids.** In a unit: `### D20. The base, and the chorus stack` then one line
`*Decided 2026-12-15 by human:person; supersedes D6.*`. A decision that crosses units or layers
(anfs-001's shape) is an ADR in MADR 4 form, `adr/<prefix>-NNN-<slug>.md`, and the unit's
decision line links it. The report finds decisions by heading, not by "(the person" regex. Old
numbered-list decisions stay as they are.

**R8. ROADMAP and DELIVERABLE carry references, not status.** ROADMAP: an ordered list of plan
and unit ids, each with one line of why; done lines leave (git and the reports hold the
history). DELIVERABLE's table gains a `Units` column (ids); its Status column stays the person's
agreed assessment, and the direction report shows the derived status beside it and calls out a
mismatch.

**R9. Who wrote it.** A trailer `Chorus-Agent: <harness>/<session-id>` on agent commits (the
adapters know both); a document written by an agent carries OKF's `generated: {by: claude-code/
<version>, at: ...}`, and the person's review adds `verified: [{by: human:<id>, at: ...}]`. The
direction report then says when a claim rests on an unverified document.

**R10. The skill by link.** The installed chorus skill must be the stack's (psm link, or a
version line `chorus hooks status` compares). Small, but it is why agents follow old rules.

Not recommended: moving the backlog to beads or GitHub Issues now (decision 17 stands; v2 keeps
the mapping cheap), adopting spec-kit's or Kiro's file names (churn for no gain), committing
generated indexes.

### 0. Flatten: one record per file, plans and backlog items one kind (the person, 2026-12-15)

Added after the review, with the person. The unit directories (`units/<unit>/NN-name/plan.md`)
were a requirement of an old tool no longer used. Portability comes from ids and typed
references, not from where files sit; once each record carries its id and names its parent in a
field, nesting is only convenience, and a flat layout maps one-to-one onto a tracker such as
Linear (unit = Project, item = Issue, log = comments/activity, decisions = project documents,
ROADMAP/DELIVERABLE = initiatives/milestones). In Linear a plan and a backlog item are the same
record at different stages; here they are two kinds only by history, and promoting one moves and
renames it (the source of renumbering and stale references).

```
units/<unit>.md          one per unit: objective, decisions (### D<n>.), a generated list of its items
items/<id>-<slug>.md     every piece of work: kind: plan | bug | idea | task; unit:; state:;
                         after: [<id>]; needs: person; the body is the spec; "## Log" with dated
                         entries, or a sibling <id>-<slug>.log.md when long
notes/ adr/ reports/     as today
```

A unit's work is a query (`unit: machines`), not a folder; promoting an idea to a plan changes
`kind:`, never the file or its id. This replaces recommendation 2's `backlog/` with `items/` (one
directory for plans and backlog items). Export to Linear, Jira or GitHub Issues becomes a
mechanical mapping, and fits chorus's planned work-source backends. Cost: one scripted `git mv`
of ~120 plans and the backlog's entries (history kept, links rewritten by id); `chorus list`,
`show` and the report's facts read front matter instead of paths (needed for v2 anyway). Browsing
in a file tree gets flatter: `chorus list --unit <u>`, the ui, and the unit's generated list
replace the folder.

## Decided (the person, 2026-12-15)

Recommendation 0 and v2's rules adopted, to be built tonight. With the lead's recommendations on
section 8: backlog ids random (`b-7k3q`-style, one id space for all items); OKF: borrow `type`,
`generated`, `verified`, not full conformance; reports mark claims from unverified documents rather
than wait for verification; agents keep committing docs to main, one file per item; commit
trailers provisional (`Chorus-Item:`), renamed with the workflow package's name (chorus open
question 6). LGAT's placement stays open.

## Done (2026-12-15)

Built the same night: stack's chorus 0.8.0 and 0.8.1. The spec is stack's
`packages/chorus/FORMAT.md`, and these docs were migrated to it (MIGRATION.md; `chorus lint`
reports them clean). Section 6 below is kept as the proposal; FORMAT.md is the one source of the rules.

| # | State | What was built; what is left (an item each, unit chorus) |
|---|---|---|
| 0 | done | `units/<unit>.md` + `items/<id>-<slug>.md`, kind plan, bug, idea or task; `chorus list --unit`, `units sync`, `new item`; 138 plans and 96 backlog entries migrated |
| R1 | done | `state` (draft, ready, done, dropped) is the only status written by hand. Progress comes from the `Chorus-Item:` trailer and from branches. `chorus lint` flags an item that is done but whose commits are not merged. Left: the other contradictions (commits for a draft item; merged commits and no log) |
| R2 | done | one file per item under `items/` (not `backlog/`, per 0). Left: `anfs report`'s file backend writing items |
| R3 | done | the skill and `chorus brief` say to use `git commit --only -- <paths>` |
| R4 | done | random ids (`anfs-7k3q`, beads-style), kept forever; old names in `aka:`; `chorus lint` flags a renamed id |
| R5 | done | FORMAT.md (format 2) and `chorus lint`. Left: a docs pre-commit hook |
| R6 | partly | `type` and `id` on units and items. Left: notes/ and adr/ |
| R7 | done | decisions are `### D<n>.` headings, and the report finds them. Old numbered decisions stay |
| R8 | not done | ROADMAP and DELIVERABLE are not yet rewritten as references |
| R9 | partly | `chorus new item` writes `generated` when CHORUS_AGENT is set. Left: a `Chorus-Agent` trailer set by the brief |
| R10 | done | the skill is linked from stack (`psm install stack/chorus`; the chorus stack's `skills:`) and points at FORMAT.md |

## 6. Chorus format v2 (proposed spec)

Normative words: MUST, SHOULD, MAY. Every rule marked **[lint]** is checked by `chorus lint`.

### 6.1 Files

```
<source>/
  README.md              the project's docs: what it is, how to read it; names `chorus-format: 2`
  DELIVERABLE.md         optional: milestones (6.7)
  ROADMAP.md             optional: the order (6.7)
  units/<unit>.md        a unit
  units/<unit>/<NN>-<slug>/plan.md     a plan
  units/<unit>/<NN>-<slug>/log.md      its log (6.3); optional until work starts
  units/<unit>/<NN>-<slug>/*.md        supporting docs (review, findings): type: note
  backlog/<id>-<slug>.md               one backlog item each (6.5)
  adr/<prefix>-<NNN>-<slug>.md         decision records (6.6)
  notes/<slug>.md                      evaluations, investigations
  reports/<YYYY-MM-DD>T<HHMM>-<kind>.md   written by chorus report only
```

- A project MAY keep other directories (LGAT's `canon/`, `spec/`); chorus ignores files without
  a chorus `type`. **[lint]** a file under `units/`, `backlog/`, `adr/` without frontmatter is an
  error.
- Generated indexes are not committed. **[lint]** warns on `index.md` under `units/`/`backlog/`.

### 6.2 Common frontmatter

| Field | Type | Req | Rule |
|---|---|---|---|
| `type` | enum `unit, plan, item, adr, note, deliverable, roadmap, report` | yes | OKF's required field **[lint]** |
| `id` | string | yes for unit, plan, item, adr | immutable once committed **[lint: compared with git history]** |
| `title` | string | yes for plan, item, adr | one line, ≤ 100 chars **[lint]** |
| `created` | date `YYYY-MM-DD` | yes for item, plan | |
| `generated` | `{by: actor, at: datetime}` | SHOULD when an agent wrote it | OKF; actor `harness/version`, `human:<id>` |
| `verified` | list of `{by, at}` | MAY | OKF; a person's review |
| `status` | enum `draft, stable, deprecated` (ADR: MADR's) | MAY | OKF's meaning (settledness), **never work state** |
| `tags` | list of strings | MAY | |

Unknown keys are allowed and preserved (OKF). Dates are ISO 8601; datetimes carry an offset.

### 6.3 Units, plans, logs

**Unit** (`units/<unit>.md`): `type: unit`, `id: <unit>` (= file stem), `objective` (one
sentence, ≤ 200 chars **[lint]**), `state` ∈ `idea, active, paused, dropped` (intent only;
"done" is derived: every plan `done` or `dropped`), `milestones: [M7]` (optional). Body: the
case, `## Decisions` (6.6), `## Plans` (prose; the list itself is derived from the directory),
`## Open questions`, `## Completion criteria`.

**Plan** (`plan.md`):

| Field | Type | Req | Rule |
|---|---|---|---|
| `type` | `plan` | yes | |
| `id` | `<unit>/<NN>` | yes | NN = the directory's number; equal to the path **[lint]** |
| `title` | string | yes | |
| `state` | enum `draft, ready, done, dropped` | yes | intent; the only written status **[lint: enum]** |
| `after` | list of plan or item ids | no | must resolve **[lint]** |
| `repos` | list of repo names | no | where its commits are expected |
| `needs` | list of `person` or ids | no | a wait (6.4) |
| `moved_from` | plan id | no | an id it had before a move |

Body sections (SHOULD; **[lint]** warns on a `ready` plan missing one): Context, Overview,
Implementation, Test spec, Verification. Verification lines SHOULD be checkable; EARS phrasing
("When ..., the tool shall ...") is welcome.

**Log** (`log.md`): OKF's shape: **no frontmatter**, `## YYYY-MM-DD` headings newest first,
each entry what was done, deviations, decisions, commits named `repo@sha`. Old logs with
frontmatter are read as before (grandfathered). **[lint]** a new log with frontmatter warns.

### 6.4 Markers (the closed set)

Body markers, exact text, bold or not, at the start of a line or list item; nothing else is a
marker **[lint: an unknown `**Word:**`-style label at line start in an item or plan warns]**:

| Marker | Meaning | Must agree with |
|---|---|---|
| `**Needs the person:**` | a step only the person can take, then the step | `needs: [person]` in frontmatter **[lint both ways]** |
| `**Blocked by:**` | followed by ids | `after:` contains them **[lint]** |
| `**Decided:**` | inline decision in a log or item, one line | a log entry; a unit decision uses 6.6 |

Retired: `**Done**`, `**Done:**`, strikethrough for done, ticked checkboxes for status, the
phrases ("waits for the person", "by hand, before", "the person's step"). Done is `state`.
**[lint]** warns on `~~` and `**Done` in items and plans.

### 6.5 Backlog items

`backlog/<id>-<slug>.md`, `<id>` = `b-` + 4 lowercase base32 characters (random; `chorus note`
allocates and retries on a clash). **[lint]** unique ids; filename starts with the id.

| Field | Type | Req |
|---|---|---|
| `type` | `item` | yes |
| `id` | `b-xxxx` | yes |
| `title` | string | yes |
| `kind` | enum `idea, bug, finding, chore, question` | yes |
| `state` | enum `open, done, dropped` | yes |
| `created` | date | yes |
| `closed` | date | when `state` is done or dropped **[lint]** |
| `unit` | unit id | no |
| `plan` | plan id (where it went, or came from) | no |
| `needs` | list | no |
| `report` | an `anfs report` id (`r-20261022-1`) or URL | for `kind: bug` from anfs report |
| `refs` | list of paths or URLs | no |

The body is the note, free markdown. Done items stay where they are (git is the history; the
view filters); `chorus backlog --archive` MAY move items closed more than 90 days ago to
`backlog/archive/` in one commit. Commits that resolve an item carry `Chorus-Item: b-xxxx`.

### 6.6 Decisions

- **In a unit**, under `## Decisions`: `### D<n>. <title>` (n allocated as max + 1, never
  reused), then a first line `*Decided YYYY-MM-DD by <actor>[ with <actor>]; supersedes D<m>.*`.
  **[lint]** unique, increasing D-numbers; a `supersedes` target exists. Anchor: `records/mwuwe6que9-chorus.md#d20`.
- **An ADR** when a decision crosses units, layers or projects: `adr/<prefix>-NNN-<slug>.md`,
  MADR 4 frontmatter (`type: adr`, `id`, `status: proposed|accepted|rejected|deprecated|
  superseded`, `date`, `decision-makers`, `superseded_by`) and MADR's sections. **[lint]**
  `superseded` requires `superseded_by`.

### 6.7 ROADMAP and DELIVERABLE

- **ROADMAP.md** (`type: roadmap`): `## Now`, `## Next`, `## Later`, each an ordered list whose
  items begin with a link to a plan or unit (`[machines/10](anfs-hps9-retire-ppm-vm.md)`)
  and one line of why. No checkboxes, no done lines, no commit hashes. **[lint]** every link
  resolves; a `done` plan in Now warns.
- **DELIVERABLE.md** (`type: deliverable`): the milestone table with columns `#`, `Milestone`,
  `Done when`, `Units` (ids, comma-separated), `Assessment` (the person's words). **[lint]**
  units resolve.

### 6.8 Status rules (derived, and from what)

| Status | Derived from |
|---|---|
| plan *drafted / ready* | `state` |
| plan *active* | a local or remote branch or job worktree named for the plan (`<unit>-<NN>` or `.job.yml`'s plan), or trailered commits not on the default branch |
| plan *merged* | all commits with `Chorus-Plan: <id>` reachable from their repo's default branch (governed repos and `report.repos`) |
| plan *done* | `state: done`; **[lint]** error if *active* commits are unmerged, warning if no trailered commit and no log |
| plan *stale* | `ready`, no commit for 30 days (a view, not a field) |
| unit progress | counts of its plans by derived status; *done* when all are done or dropped |
| item open/done | `state` |
| waits on the person | `needs: [person]` on open items and non-done plans, with the marker's text |
| milestone | its units' derived status beside the person's Assessment |

Trailers: `Chorus-Plan: <plan id>`, `Chorus-Item: <item id>`, `Chorus-Agent: <harness>/<session>`.
A commit with neither plan nor item trailer is matched by today's heuristics, marked
`inferred: true` in the facts.

### 6.9 Checks (`chorus lint`)

Exit 0 clean, 1 errors, 2 warnings only (with `--strict`, warnings fail). `--json`: one object
per finding `{file, line, rule, severity, message}`. Rules: frontmatter parses; `type` present
and known; required fields per type; enums; ids unique and equal to the path; ids unchanged in
git history (renames of `units/*/*/` refused); `after`, `unit`, `plan`, `supersedes`, ROADMAP
and DELIVERABLE references resolve; marker/field agreement (6.4); retired markers; plan state
against git (6.8); `closed` on closed items; new logs without frontmatter; files outside the
spec ignored. The rules are data (a table in `FORMAT.md` and the linter), so a project MAY
relax one in chorus's project file (`lint: {ignore: [plan-sections]}`).

### 6.10 Working rules (for the skill)

- Commit with `git add -- <your new files>` then `git commit --only -m "<msg>" -- <your paths>`;
  never `-a`, never a commit without paths.
- New findings are new backlog files (`chorus note`), never edits to someone else's item.
- Edit a shared file (a unit's decisions, ROADMAP) in one small commit, right away.
- Put the trailers on every commit of a plan, in every repo.

## 7. Migration

### 7.1 anfs's docs

1. **Today, no tooling** (R3, R10): the `git commit --only` rule in the chorus skill and the
   working agreements; fix the installed skill (link stack's). Stop writing new status prose:
   new plans get `state:`, new findings their own file under `backlog/` by hand.
2. **The spec** (R5): this section as `stack/packages/chorus/FORMAT.md`; method.md trimmed to
   the method and a link; the README's layout points to it. One chorus minor version.
3. **`chorus lint` in warn mode**, run on this repo to get the baseline. Chorus change.
4. **Scripted frontmatter pass**, one commit per directory: add `type`, `id`, `title` (from the
   first heading) to units and plans; map `status:` to `state:` and keep the old sentence as
   `note:` for one release:
   - `complete`, `done*`, `merged`, `built*, merged`, `verified*` → `done`;
   - `draft*` → `draft`; `decided*`, `pending`, empty with no log → `ready`;
   - empty with a log, `built` without "merged", "half done", `partial`, `in_progress` → review
     list for the person (about a dozen).
   Units: plans' states decide; `idea*` → `idea`, `deferred*`/`paused` → `paused`, else `active`.
5. **Split BACKLOG** (R2) in a quiet window (no other agent on the docs): the script turns each
   top-level bullet of `## Toolkit`, `## chorus`, `## Now units`, `## Sources` and each
   `## r-...` section into `backlog/b-xxxx-<slug>.md` (`kind` from the section and content:
   `r-*` → bug, the chorus findings → finding; `state: done` + `closed` from struck-through and
   `**Done**` entries, with the date found in the text or the commit that struck it; the marker
   lines → `needs: [person]`). BACKLOG.md becomes a pointer to `backlog/` and `chorus backlog`.
   `anfs report`'s file backend changes to write an item file (core change).
6. **Report reads v2** (chorus change): items from `backlog/`, waits from `needs`, plan status
   from `state` + trailers, decisions from `### D` headings, DELIVERABLE's `Units` column;
   today's heuristics kept as the fallback for unconverted files.
7. **Trailers** (R1, R9): the adapters export `CHORUS_AGENT_SESSION`; a `prepare-commit-msg`
   hook in governed repos and the docs adds `Chorus-Plan` when the branch or job names a plan,
   and `Chorus-Agent` always. Chorus change (plan 03's git hook is the natural home).
8. **ROADMAP and DELIVERABLE rewrite** (R8), by an agent, reviewed by the person.
9. **Lint blocks** in the docs' pre-commit once the baseline is clean.

Order: 1-3 this week; 4-6 as chorus plan 06-status (it is that plan: "status that cannot
drift"); 7 with 03; 8-9 after. Steps 1, 2, 4 and 8 need no new chorus feature.

### 7.2 A new project

1. `chorus project add <name> --source <docs> --repo ...` (as today).
2. `chorus init <docs>` (new, small): `README.md` with `chorus-format: 2`, `units/`, `backlog/`,
   `adr/`, `notes/`; no ROADMAP or DELIVERABLE until wanted.
3. One line in each governed repo's `AGENTS.md`: "Work is tracked in <docs> (chorus format 2:
   `FORMAT.md`)".
4. `chorus lint` in CI or pre-commit from day one; the trailers hook installed with the adapters.
5. **For LGAT**: its vault keeps its layout and its `status` (settledness, which v2 leaves
   alone); chorus's directories sit beside it (see the question below), and LGAT's
   `decisions/NNNN_title.md` are read as ADRs if they carry `type: adr`. **For cnfs**:
   `doc/adrs` maps to `adr/`; units start empty.

## 8. Open questions

1. **Needs the person:** adopt v2 as drafted (state written, progress derived; one file per
   backlog item; immutable ids), or change any of the four rules first?
2. **Needs the person:** the quiet window for splitting BACKLOG.md (step 7.1.5): when can the
   other agents be kept off the docs for about half an hour?
3. **Needs the person:** item ids: random `b-7k3q` (no clashes, needs a tool or a dice roll), or
   dated `b-20261215-1` (readable, clashes between parallel agents on the same day)? This note
   recommends random.
4. **Needs the person:** where chorus's docs live in LGAT: a `chorus/` (or `_gtd/chorus/`)
   directory inside the vault, or a separate docs repo as anfs has? The vault's rule that
   `_gtd/` "is not truth" fits plans and backlog well.
5. **Needs the person:** OKF: aim for conformance (the docs readable by OKF tooling and Google's
   Knowledge Catalog), or only borrow `type`/`generated`/`verified`? Conformance costs only the
   log change in 6.3.
6. **Needs the person:** should agents' documents carry `generated` and wait for your
   `verified` before a report treats them as fact, or is that ceremony you don't want?
7. **Needs the person:** the docs repo: keep agents committing on main with `--only` and one
   file per item (recommended), or govern it like the code repos (every doc change on a branch
   or job, more ceremony, no collisions at all)?
8. **Needs the person:** the commit trailers: `Chorus-Plan`/`Chorus-Item`/`Chorus-Agent`, or
   shorter neutral names (`Plan:`, `Item:`, `Agent:`) that read better for projects that don't
   know chorus (decision 1)?
