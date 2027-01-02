---
type: item
id: anfs-rcld0
title: "A context manager per space: reports become one output of it"
kind: idea
state: draft
tags: [christmas-2026]
name: dial
created_at: "2026-12-23T05:16:12+08:00"
generated: {by: claude-code, at: "2026-12-23T05:16:12+08:00"}
---

# A context manager per space: reports become one output of it

The person's idea (2026-12-23): the reports command is really building context over time; a
report (activity summarised, how things are going, sent up the chain when configured: marketing
to the CEO) is one way it does it. As context builds in a space (e.g. LGAT's technical space,
which writes Solana programs), it could recommend skills: "you are doing Solana contracts"
(the Solana Foundation publishes skills), or "build a skill for marketing outreach". Perhaps the
reports manager becomes a context manager, reporting one of the things it does.

Claude's view (proposed, not decided): context is the asset; a report is one view of it.
- Inputs: the space's document store (items, decisions, documents), git activity across its repos,
  events on the bus, what its repos are made of (languages, dependencies, frameworks: an
  Anchor.toml and Solana crates say LGAT technical writes Solana programs).
- Outputs: (1) reports, up the chain when configured; (2) the space's context file (anfs-3cypa:
  the reports own it); (3) a feed that grows more relevant (anfs-3cypa); (4) skill
  recommendations: an existing skill found through psm's search (anfs-bk802), or a skill to
  draft in the workbench (anfs-euh1y); (5) glossary candidates: terms that keep appearing,
  proposed for the glossary (anfs-ix0ql).
- Recommendations are proposals, never actions: an item or a notice for the person in that
  space's store; installing goes through space.yml and psm.
- It answers part of the workflow revisit (anfs-1cmao): reports (rsm's) become one function of
  the context manager.
Open: its name and short command; core or an extension; how often it runs and what it costs (an
agent per space: agm's, anfs-1msga, with a budget); how a recommendation is accepted or declined
(and remembered, so it is not proposed again).
Related: anfs-2h75h (reports defined by each space), records/cqcsqv8hpd-workflow.md (plan 01-report).

The person (2026-12-23), more: perhaps `scm` (space context manager), not committed; the names of
the tool and its resources frame the thinking, so they matter. Walking back a little: reports
may stay first-class, and context be first-class too, interoperating like the other tools; or
context be only a skill. The distinction between a skill and a tool: how formalised the process
should be.

Claude (proposed, not decided): agreed on the test, made sharper: a tool when it owns state
(files with a schema, records with a lifecycle), runs unattended (a timer, events), is called by
others (tools, RPC, the ui: a contract), and must be repeatable and auditable; a skill is the
judgement an agent applies in a session. Good pairs are both (dsm and its skill, pcm and
pcm-containers, anfs tool and anfs-tool). Context passes all four (a file per space, a schedule,
read by the feed, ui and reports, recommendations with a lifecycle): a tool, its noticing a skill
its agent uses. Reports pass too (definitions, dated outputs, delivery up the chain): first-class.
Two resources interoperating (reports read the context; the context manager takes reports as an
input), as one tool or two: the naming question. `scm` reads as source control management to
most developers; the name goes through the glossary's process (anfs-ix0ql).

**Decided:** (the person, 2026-12-23)
1. The context manager is `cxm`.
2. Reports stay a first-class resource, alongside the new contexts; the two interoperate like the other tools (reports read a space's context; cxm takes reports as one input).

**Decided:** (the person, 2026-12-23) where a space's context lives:
1. Next to the space's space.yml, in its source (as AGENTS.md is today: wsm links it into the
   space), not in a contexts/ resource folder, which would be ambiguous.
2. AGENTS.md is written by people (the space's rules); cxm never edits it, and proposes a missing
   rule as an item. It points to CONTEXT.md in one line.
3. CONTEXT.md is written by cxm: the space's current summary (what it is, what is active, what was
   decided lately), short, replaced each time, not appended. It is a view of cxm's records in the
   space's document store; the definition of what cxm gathers is a resource (space.yml).
cxm commits CONTEXT.md with the --commit convention (anfs-cgaui); pushing stays the person's go.

**Decided:** (the person, 2026-12-23, the open questions)
1. cxm is in the kernel (its judgement runs as an agm agent through a harness, which the kernel
   does not name).
2. It runs on a configurable schedule declared in space.yml, within agm's budget.
3. How a recommendation is accepted, declined and remembered: deferred.

## Design (Claude, 2026-12-23)

Proposed, not decided, apart from the person's three answers above (the kernel, an agm agent;
a schedule in space.yml within agm's budget; recommendations deferred), folded in here. Read
against kernel f155b0c (rsm, dsm FORMAT 2.9 and 2.12, commit.sh, cli.sh's grants, wsm's
space.schema.yml), extensions' `chorus` (the brief, now agm's start hook), the anfs space's space.yml,
and the agm branches (not merged: `packages/agm` is not in kernel main).

### The split

Two halves, joined by records and one event, never by a call from one into the other.

| | The mechanism: cxm | The judgement: an agent |
| --- | --- | --- |
| What | gathers inputs, writes records, renders and commits CONTEXT.md | summarises (what the space is, what matters now), notices (later: a skill worth drafting, a term that keeps appearing, a rule AGENTS.md lacks) |
| Where | kernel, `packages/cxm` (depends: anfs, dsm), decided | an agm agent (decided), its definition in extensions (`extensions/agents/context-keeper/agent.yml`: a harness, a model, its budget), and a `cxm` skill in kernel/skills (harness-neutral: how to summarise and notice) |
| Cost | no tokens: git, yq and dsm's library; seconds a space | agm's budget for the agent (decided), only when the facts changed |
| Without the other | complete: a counted CONTEXT.md | nothing to do |

The join: `cxm gather` writes a record and emits `context.gathered` (subject the record, the
space's id); an agent whose definition wakes on it reads `cxm show --json`, writes its summary
with `cxm summary set`, then runs `cxm render`.
cxm names no agent, harness or model; the space's definition names its agent (`agent:`), and agm
starts it. This keeps the layering rule (the kernel never names extensions or a harness).
Not rsm's way (`RSM_NARRATIVE`, a command line cxm would wait on): the person chose an agm
agent, so its spend is agm's budget and its runs are agm's to show.

### The inputs (what `cxm gather` reads)

1. The space's document store, through dsm's library: open items by state, unit and `needs: person`;
   items done and dropped in the window; decisions (`dsm decision`, unit `D<n>`, the Decided
   lines' items) in the window; documents by type (standards, guides, ADRs); notices in force.
2. Git activity across the space's repos (wsm's repositories, its `source:` entries, the store):
   commits in the window per repo, trailered or not, items touched, authors, branches unmerged.
   rsm's facts.sh gathers the same (`_rs_repos`, `_rs_repo_facts`, `_rs_trailers`); one gatherer
   for both, in dsm's library (question 1).
3. Bus events in the window, counted by type (`wsm event ls --space --since --json`): report,
   run, error and alert types, configurable.
4. Repo composition: at each repo's default-branch HEAD, `git ls-files` only (no checkout, no
   network): languages by extension, manifests by name, dependencies read from them, and the
   topics the detectors give. A detector is data: a manifest or a dependency, and the topics it
   means (`Anchor.toml` or the `anchor-lang` crate: solana, anchor; a Gemfile with `rails`:
   rails; `go.mod`; `package.json`; `mix.exs`; `compose.yml` with `x-pcm`: pcm; `package.yml`: an
   anfs package). cxm ships a generic table (`~/.local/share/cxm/detectors.yml`); a package adds
   its own in `~/.config/cxm/detectors.d/<pkg>.yml` (extensions' solana package ships solana's).
5. Reports: the latest record of each rsm entry the definition names (front matter only: window,
   counts, findings, scores), through `dsm doc --type report --json`.
6. Child spaces: their latest context record's front matter (a rollup's input), when the definition
   says so.

The window: from the last record's `window.to` (its time and each repo's commit, as rsm does) to
now; the first, `since:` (default 14d).

### The record type: `context`

A dsm document type (FORMAT 2.9.1 gains the row, as rsm's `report` and vrm's `release`: dsm owns
the type, its fields are cxm's and lint leaves them alone). In the space's document store:
`context/<YYYY-MM-DD>THHMM.md`, standalone, generated, never edited by hand; `cxm summary set`
is the one rewrite (its body, by the agent, before the next gather).

```yaml
type: context
title: Context of anfs
description: "anfs: 41 open (5 for the person), 3 repos active, shell, ruby, go"
date: "2026-12-23"
generated: {by: cxm, at: "2026-12-23T09:00:00+08:00"}
space: anfs                       # the space's path; its id below
space_id: tkj76y3nfx
store: anfs/docs
definition: {source: anfs/anfs, path: spaces/space.yml, commit: 9a6a3d6}
window:
  from: {at: "...", commits: {kernel: f155b0c, docs: 99412c6}}
  to: {at: "...", commits: {kernel: ..., docs: ...}}
digest: sha256:...                # of the facts: unchanged facts write no record
facts:
  store: {open: 41, needs_person: 5, done: [anfs-cgaui], dropped: [], added: [anfs-rcld0],
          decisions: [anfs-x11ls, anfs-1msga], documents: {standard: 6, guide: 4}, notices: 2}
  activity: {kernel: {commits: 9, trailered: 9, items: [anfs-cgaui]}, docs: {commits: 12}}
  events: {report.created: 1, run.failed: 0, error.created: 3}
  composition: {languages: {shell: 61, ruby: 22, go: 12}, manifests: [package.yml, Gemfile, go.mod],
                topics: [anfs-package, roda, phlex]}
  reports: [{path: reports/2026-12-22T1800-weekly.md, findings: 2, coverage: 0.94}]
  subspaces: [{space: anfs/marketing, record: context/2026-12-23T0900.md}]
summary: {by: cxm}                # or {by: "agent:anfs/context-keeper", at: "...", run: <agm run id>}
```

The body: the summary, in the sections CONTEXT.md shows. Written by cxm (counted: lists, no
prose) until an agent sets it. A gather whose digest equals the last record's writes nothing and
emits nothing, so a quiet space costs one commit a change, not one a day. Records are never
pruned: git is cheap and a record is small (question 2).

### CONTEXT.md

Rendered by `cxm render` from the latest record into the space's directory in its source, beside
space.yml (`anfs/spaces/CONTEXT.md`, `anfs/spaces/marketing/CONTEXT.md`); wsm links it into the
space as it links every file there. Short (at most `max_lines`, default 60), replaced whole:

1. A first line: written by cxm from `<store>/context/<record>`; not edited by hand.
2. What this space is: the agent's summary; without one, AGENTS.md's first paragraph, read only.
3. Active: the units and items with commits in the window, what waits on the person.
4. Decided lately: the decisions of the window, each one line and its id.
5. Made of: languages, frameworks, the topics.
6. How work is done here: the static half of agm's start brief (anfs-1cmao decision 3): the docs
   store and its path, the trailer, the governed repos, the stores above and the register. The
   per-repo half (this branch, the guard's verdict, a live skip) depends on where a session
   starts, so it stays in agm's session-start hook, which prints it and points at CONTEXT.md
   (question 4).
7. Above: the parent space's CONTEXT.md, one line, when there is one.

Written only when it differs from the file there, and then committed with commit.sh (`render`
is declared `--writes-source`; `--commit`, or `ANFS_COMMIT=auto`), never pushed.

### Recommendations (deferred, a note)

Deferred by the person: no recommend commands, records or events in the first build. What the
design leaves room for, and nothing more:
- The facts already hold what a recommendation would rest on (composition's topics, the
  window's terms), so a later `cxm recommend` reads records, not the repos again.
- The idea's shape, for when it comes back: a recommendation is a record with a stable key (what
  it is about: `skill:<repo>/<skill>`, `glossary:<term>`, `rule:<slug>`), its evidence (a record
  and the facts in it), and a state; a decline is remembered by its key; an accept becomes an
  item, never an action (no install, no edit of AGENTS.md). Who may accept and decline (the
  person, from the ui, never an agent) needs a grant cli.sh does not have yet (read, write,
  terminal).
- Its inputs then: the sources' skills by topic, psm search once anfs-bk802 lands, the workbench
  (anfs-euh1y), the glossary (anfs-ix0ql).

### The definition: `context:` in space.yml

The schedule is declared here (decided); the agent's spend is agm's budget, set on its agent
definition or the space's `agents:` entry, never a second budget in cxm (decided). One per space,
so a key, not a list, owned by cxm (`x-anfs-owner: cxm` in wsm's schema; cxm's
own schema checks it, `cxm validate`). It cascades as the coordinator does (anfs-1msga): cxm's
defaults, then the organisation's root space.yml, then each ancestor, then the space; a space
with no `context:` anywhere up the tree has no context and costs nothing.

```yaml
context:
  schedule: daily 06:00    # decided: a configurable schedule; none: only by hand or on: events
  on: [source.updated, report.created, notice.final]   # events that make it due
  min_interval: 1h         # debounce: due no more often than this
  since: 14d               # the first window
  store: {decisions: true, documents: [standard, guide, adr], notices: true}
  repos: all               # or a list of the space's repos
  events: [report.created, run.failed, error.created, telemetry.alert]
  composition: true
  reports: [weekly]        # rsm entries read
  subspaces: summary       # none | summary
  render: {max_lines: 60}
  agent: anfs/context-keeper   # agm's; absent: the mechanism alone, no tokens
```

### The commands

| Command | Grant | What |
| --- | --- | --- |
| `cxm list\|ls [-a]` | read | the spaces with a context, scoped by directory: `SPACE LAST AGE SUMMARY DUE` |
| `cxm show [space]` | read | the latest record: definition, facts, summary (`--json`: what the agent reads) |
| `cxm path [space] [--record]` | read | CONTEXT.md's path, or the latest record's; `cxm cd` in the shell snippet |
| `cxm new [space] [--commit]` | write, source | adds a `context:` section with the defaults to the space.yml (`--writes-source`); says the AGENTS.md line to add, never adds it |
| `cxm validate [space]` | read | the definition against cxm's schema |
| `cxm gather [space...] [-a] [--due] [-n]` | write | the facts, a record when they changed, `context.gathered`; `--due` only the spaces whose `schedule`/`on`/`min_interval` say so (what a timer runs); `-n --json` the facts, writing nothing |
| `cxm render [space] [-n] [--commit]` | write, source | CONTEXT.md from the latest record, when it differs |
| `cxm summary set [space] <file\|->` | write | the agent's summary into the latest record's body (`summary.by` its `ANFS_AS`) |
| `cxm history [space]` | read | the records: `RECORD WINDOW DIGEST SUMMARY_BY` |
| `cxm config list\|set` | | `CXM_*` settings (the detectors' extra dirs, defaults) |

Exit codes as AGENTS.md lists (64, 69 no dsm, 73 a record of the same time exists). Store writes
are commits by design, as dsm's are (one commit a record); source writes go through commit.sh.

### RPC

Every command declared with its grant (`meta: {rpc: true}`, `cxm.*` methods): list, show, path,
validate and history under the read grant; gather, render and summary set under write (what the
agent and the ui call); `new` writes into a source. Nothing in the first build is the person's
alone, so cli.sh's three grants suffice.

### When it runs

- On demand: `cxm gather && cxm render`, by a person or the coordinator.
- On its schedule (decided: declared in space.yml) and on events: the entry point is `cxm gather
  --due -a` (it decides what is due from each definition's `schedule`, `on` and `min_interval`
  and its last record, so whatever calls it can be dumb and frequent). Nothing in anfs runs a
  command on a timer today (rsm's `schedule:` waits for "anfsd's
  rules"): which runner calls it is question 3.
- The agent: woken by `context.gathered` through agm, so it runs only when the facts changed, at
  most `min_interval` apart, within agm's budget (agm refuses a start past it).

### Interoperating with rsm

Through the store, never a package dependency either way:
- rsm reads the context: `reads:` gains `context` (the latest record's front matter in the
  narrative's facts, so a report knows what the space is and does without the agent rereading
  the store).
- cxm reads reports: `context.reports:` names rsm entries; their latest record's front matter.
- The gathering both do (window, repos, trailers, events) moves into one library (question 1).

### Events

`context.gathered`, `context.rendered` (noun.verbed, the space's subject; registered in events'
REGISTRY.md). cxm registers its record type (`context`) with the kinds register when it lands
(anfs-x11ls, "Where a tool's data lives" 2); it owns no resource kind in the sources.

### The ui (later)

After the CLI and its tests, a plugin over `cxm.*` only: the space page's Records section gets a
Context subsection (anfs-1cmao point 2): CONTEXT.md rendered, the record's facts, its history,
and a gather-now button (`cxm.gather`, write). Recommendations get their list when they come back.

### Build order (phase B)

1. `anfs tool new cxm` in kernel; the definition, `validate`, `new`, `list`, `show`, `path`.
2. `gather` (store, activity, events, composition with the detectors, reports, child spaces), the
   record, the digest; `history`.
3. `render` and commit.sh; the brief's static half.
4. FORMAT 2.9.1's row in dsm; wsm's schema entry; the events registered.
5. After agm merges: the agent definition, the `cxm` skill, `summary set` exercised end to end
   with a stub harness.
6. The ui plugin.
Recommendations are not in it (deferred).

### Questions for the person

1. One gatherer of a window's activity (repos, trailers, events) for cxm and rsm: moved out of
   rsm's facts.sh into dsm's library (lean: dsm already owns a store's repos), or cxm calls
   `rsm facts --json`?
2. Records: a new record only when the digest changes, never pruned (git keeps them)?
3. The schedule's runner (the schedule itself is decided: in space.yml): anfsd's rules gain a
   time trigger and a command action (lean; rsm's schedules get it too), a user timer from cxm's
   package running `cxm gather --due -a`, or by hand until then? The schedule's syntax: `daily
   HH:MM`, `weekly <day> HH:MM`, `every <n>h` (lean), or cron?
4. The brief: its static half in CONTEXT.md, its per-repo half (branch, guard verdict, skip) in
   agm's session-start hook with a pointer to CONTEXT.md?
5. The definition as `context:` (one per space) cascading from the organisation's root space.yml
   like the coordinator, and the detectors as data that packages extend
   (`~/.config/cxm/detectors.d/`)?
6. The first spaces with an agent named: anfs, and lgat/tech for the Solana case?

**Decided:** (the person, 2026-12-23, the design's question 1) the activity gatherer stays in rsm,
and cxm uses it; dsm is the document store manager (storing, retrieving, linting) and does not
learn what happened lately. Claude's note (proposed, not confirmed by the person): the code depends one way only,
cxm → rsm (cxm calls rsm's command, e.g. an activity read with --json, never its internals); rsm
never calls cxm and reads CONTEXT.md as a document.

**Decided:** (the person, 2026-12-23, the design's questions 2 to 4; 5 and 6 deferred)
2. Every cxm run is recorded in the event log (when it ran, for auditing); a new context record
   and a new CONTEXT.md are written only when something changed; git holds the history.
3. anfsd runs the schedule (already a launchd service on macOS, the one process on Linux too).
4. The live half of the brief is agm's session-start hook. It does not make rsm or cxm write
   anything in case an agent starts: at session start it reads a well-established set of
   documents and state, e.g. CONTEXT.md, the latest report, the repos' state, and the most
   recent active items (by date; e.g. the top five). Which set exactly is for the build.

## Build (Claude, 2026-12-23): the deterministic half

Merged into main, not pushed: kernel 647486d..badb01a (5 commits, on 1f4c5f1),
events d2e9943. Nothing was run against the real spaces; no space has a `context:`; no agent.
- rsm: `rsm activity [--since] [--until] [--repos]` (`--grant read`, `--json`): the space's
  window with no entry and no reconcile, what cxm reads (the gatherer stays in rsm, decided).
- dsm: the document type `context` (`context/`, dated, its fields cxm's, `[lint: untyped]`
  there); FORMAT.md 2.9.1, 2.9.2, 2.9.4, 2.9.5 and 11.
- wsm: `context:` in space.schema.yml (`x-anfs-owner: cxm`); columns.yml gains DUE and SCHEDULE.
- cxm (`packages/cxm`, from `anfs tool new`, `meta: {rpc: true}`, depends anfs, dsm, rsm):
  `list`, `show`, `path`, `validate`, `new`, `gather [--due] [-a] [-n]`, `render`, `summary
  show|set`, `history`, `config`; `cxm help contexts`. The definition is the space's own
  `context:` only (5 deferred: no cascade); the detectors one data file in the package
  (`~/.local/lib/cxm/detectors.yml`). A record only when the digest of the facts changed (cxm's
  own commits, records and CONTEXT.md, are not counted as activity, or nothing would ever be
  unchanged); every run is `context.gathered` (`changed`); a written CONTEXT.md is
  `context.rendered`. Kernel AGENTS.md "cxm: contexts"; events' REGISTRY "Contexts (core: cxm)".
- Tests: cxm.bats 12 (temp HOME, rsm's and dsm's helpers, fixture repos), rsm 24 (activity
  added), dsm docs.bats 9, wsm validate.bats 13: all pass. `anfs tool check cxm`: everything ok
  but `columns` (it reads the installed columns.yml, which gains DUE and SCHEDULE with this merge:
  green after `anfs source update`). Seen, not mine: registry.bats 40 and 41 (dsm counts' headers,
  dsm counts' and tsm serve apply's summaries) and layering.bats 8 fail as on main.
- Not built here: anfsd's runner for the schedule (anfs-qn379, proposed: anfsd runs a package's
  declared scheduled command, `cxm gather --due -a --commit`); the session reads (decided in
  anfs-1msga: `agents: hooks: start: {read: [CONTEXT.md, ...]}`, agm's runner;
  cxm has no hook code); the agent (an agm definition waking on `context.gathered` with
  `changed: true`, writing `cxm summary set`) and the `cxm` skill; the ui plugin.
- For the start hook: CONTEXT.md is at `cxm path <space>` (beside space.yml in the source, linked
  into the space); `cxm show --json` has the facts (`facts.store.recent`: the five newest open
  items; `needs_person`; `activity.items`; `reports`: the latest of each entry).

The schedule and the agent (anfs-qn379, 2026-12-23): anfsd runs cxm's declared job
(`cxm gather --due -a --commit`, every 15m); extensions `agents/context-keeper` writes the summary
on `context.gathered` with `changed: true`; the kernel skill `cxm`. No space enabled (question 6).
