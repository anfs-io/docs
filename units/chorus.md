---
objective: Chorus is an agent-first project manager — a bridge between wherever a project's work is written down and the agents doing it — so an agent that touches a managed project, from any directory and in any harness, knows it is managed and works its way
status: 01 and 02 merged 2026-12-11; revised 2026-12-15 with the person (scopes; a core with plugin backends: decisions 12-16); waits at the end of the roadmap
---

# chorus

From the review of the chorus format (`dev-process/README.md`, Thread 1, 2026-12-11). The format
was a way of writing units, plans and a roadmap by hand inside anfs-dev; the tracking stopped on
2026-10-24 while 149 commits followed in core, stack and anfs-dev, because writing status was a
step apart from the work, and nothing noticed when it was skipped. This unit makes chorus a tool.

## What chorus is

As Jira, GitHub issues or Linear are for people: what work exists, its state, and who is on it.
Agent-first means three things the others are not:

- **It meets the agent where it works.** Hooks in the harness and in git ask chorus before a
  change lands in a managed project; a skill carries the method. The agent is told, at the moment
  it matters, which project it is in and what the project's way of working asks of it.
- **It guides the person as much as the agent.** The same checks hold when the person is tired;
  the way past them is deliberate and recorded, never a switch turned off and forgotten.
- **Cheap to read.** What an agent needs at the start of a session is one short command's output,
  not a 28 KB roadmap.

## Decisions (with the person, 2026-12-11)

1. **Chorus manages projects; projects do not know it.** No chorus file in a code repo, no
   `chorus:` key in `space.yml`; a project never depends on chorus. Other tools may manage the same
   projects and spaces. What chorus knows of a project is in chorus's own config.
2. **Independent of the document source.** Where a project's work is written down is a *source*:
   chorus's own format (markdown files in git), an ovm vault, GitHub issues, Jira, Linear. Chorus's
   place is the bridge between a source and what the agent is executing and how. It ships one
   source, its **default format** (below); others are adapters behind the same interface, added
   when a project needs one. Nothing in chorus's checks, briefs or hooks reads a source's files
   directly: they ask the source.
3. **The default format** is what anfs-dev's docs are today, tidied: a unit (`units/<unit>.md`:
   objective, status, the case, decisions, completion criteria), its plans
   (`units/<unit>/NN-name/plan.md`, the log at its end or beside it), a roadmap (the order), a
   backlog (what is not yet a unit), ADRs, notes. Its starting point is `stack/skills/methodology.md`
   (the old chorus's method) and `docs/README.md` here. It is a default, not the model: the
   interface is the model.
4. **Any kind of project**: a Ruby engine, a bash tool held to anfs's conventions, anfs core.
   Chorus assumes git and nothing about the language or the toolkit.
5. **Ships as `stack/chorus`**, `chorus` in `~/.local/bin`, bash on core's libraries like any anfs
   tool. No package requires it. The script moves out of `stack/obsidian`, where it lists
   frontmatter today; chorus does not depend on ovm (an ovm vault may be a source).
6. **Across harnesses: Claude Code, OpenCode and Pi** for now, everything in `stack/chorus`. The
   rules live once, in `chorus` (`chorus check`, `chorus brief`); per harness a thin adapter that
   only translates the harness's events into those calls, installed only where that harness is
   installed; the skill through psm (every installed harness); a git pre-commit hook as the floor
   for any harness and for the person.
7. **Claude Code's `settings.json` is shared** the way stack/claude already shares it: each owner
   merges in and takes out only the handlers whose command is its own adapter, keeping everyone
   else's. Chorus writes its own; it does not go through stack/claude.
8. **How work is isolated is the project's choice**, in chorus's config for it: work on a branch,
   or in jobs of worktrees. `anfs work`'s general half (worktrees of several repos on one branch,
   `.job.yml`, `remove` refusing unmerged work) may move up into chorus as that option; its anfs
   half (source aliases, pmm sockets and ssh ports, `ANFS_WORK`) stays anfs-dev's.
9. **Protection is by the path changed**, not the directory a session started in: the session of
   2026-12-11 that started in an unrelated directory would have been stopped at its first edit.

10. **Two things, one tool** (2026-12-11, after 02). (a) **It manages the harnesses and agents**
    installed on the machine, not orchestrating them: which there are, their versions, whether
    chorus's own pieces load (`chorus hooks status --probe`). It relies on each harness's package
    to make the harness manageable: a drop-in contract (`units/harnesses.md`) that any package
    can drop files into, chorus being one such package and the person's own layer another. (b) **It
    brings project management** (units, plans, the guard, the brief) into every installed harness
    through those drop-ins.
11. **Harness versions are pinned to a major** (2026-12-11): stack/opencode `2`, stack/pi `1`
    (mise resolves the latest of the major). An adapter declares the range it was tested with;
    `hooks status` says `untested` outside it.

## Revision (with the person, 2026-12-15): scopes and plugin backends

As specified above, chorus is a layer at the user scope with one workflow for every agent in
every space. The person, 2026-12-15: skills install globally or to a space, and chorus could be as
flexible (it contains skills; its hooks and other agent tooling should follow one rule at either
scope); and the workflow is what a user or space buys into, but where documents and tickets live,
and how the work is carried out, should be backends, as vsm's are.

12. **Chorus installs at the user scope or a space's.** What a scope buys into (a source, a
    method, an orchestrator, and their skills and rules) is chosen per scope: the user scope is
    the default for every path, a space's choice wins for paths under that space. A space's
    install is claimed `--by space:<id>`, as the tools' claims are (cli/07 4b). Decision 1 holds:
    projects never depend on chorus; where a space's choice is written is open question 3.
13. **Hooks stay at the user scope: one thin dispatcher per harness.** On each event it works out
    the scope from the path changed (decision 9) and runs that scope's method, or nothing. Not a
    space-level harness config: `.claude/settings.json` in a space loads only for a session
    started under it, the case decision 9 exists for (2026-12-11). 01/02's adapters become this
    dispatcher.
14. **One manager of agent tooling at both scopes: psm.** Skills, hooks, commands, MCP servers and
    instructions are one kind of resource; psm grows from the skills manager into their manager,
    with a space scope and a record per scope. This reverses resources/05-records' decision 5 ("a
    space's skills stay out of psm's record"), answers resources/03-skills' open question 2 (its log.md), and
    lets wsm call `psm install --by space:<id>` (BACKLOG, 2026-12-15). At the user scope psm
    places files through the harness packages' drop-ins (`units/harnesses.md`); chorus ships
    tooling and is psm's client, never a second manager of it.
15. **A small core plus three plugin contracts, like vsm.** The core: the scope from a path, the
    hook dispatch, the contracts, each scope's choice. The plugins, each with a default:
    - **source**: where work is written down. Default: the format these docs use (units, plans,
      logs, roadmap, backlog, ADRs), now one plugin among others (GitHub issues, Jira, Linear).
      Decision 2, with the default format no longer special.
    - **method**: how an agent works: the brief, the rules `chorus check` enforces (off the
      default branch, a plan before the change, findings to the backlog), the skill. Default:
      today's.
    - **orchestrator**: who carries the work out. Default: none (the one agent in the session).
      A crew, such as Firstmate (one agent you talk to, workers in worktrees), is another. Its
      contract starts from `notes/orchestrators-eval.md` section 2, already written, with
      Firstmate packaged by `units/firstmate-foundation.md`. Method and orchestrator are separate
      plugins so that any method combines with any orchestrator; decision 8 (how work is
      isolated) and plan 06's jobs move to the orchestrator.
16. **Contracts written now; a second plugin only when a need appears.** The defaults ship first;
    a second source (GitHub issues) or orchestrator (Firstmate) proves its contract when it is
    wanted, as Bitwarden proves vsm's (vsm/05).

Kept: 1 (refined by 12), 3-5, 7, 9, 11. Refined: 2 by 15; 6's adapters by 13; 8 by 15; 10(a)
narrows to chorus's own pieces (open question 4).

## The review's six questions, as they stand

| # | Question | Answer |
| --- | --- | --- |
| 1 | The unit/plan/log grain; ADRs | The default format keeps unit and plan; whether the log joins the plan, and an ADR's Migration as its plans, are settled in the plan on the format (05) |
| 2 | Where status lives so it cannot drift | Plan 03: one field per plan from a fixed set, a unit's derived, set by what the work does (a branch made, merged), not written by hand |
| 3 | Finding the current work | Plan 04: `chorus next` |
| 4 | Findings mid-session | Plan 04: `chorus note`; tool bugs stay `anfs report`'s |
| 5 | `anfs work`; committing to the live checkouts | Decision 8; plan 01's check refuses edits on a governed repo's main branch |
| 6 | What an agent reads first | Plan 01: the brief at session start and at the first governed edit; the skill |

## Plans

01 and 02 are built and stand: their guard becomes the default method, their adapters the
dispatcher (decision 13). The rest, revised 2026-12-15:

1. `01-guard` — done 2026-12-11.
2. `02-harnesses` — done 2026-12-11.
3. `03-scopes-and-contracts` — the core: the scope from a path, the dispatcher, the three
   contracts written down, today's behaviour moved into the default source and method. Needs
   psm's space scope first (decision 14; a resources plan to write).
4. `04-status` (was 03) — status that cannot drift (question 2), through the source contract; the
   git pre-commit backstop.
5. `05-next-and-note` (was 04) — `chorus next`, `chorus note`.
6. `06-sources` (was 05) — a second source, when one is needed (decision 16).
7. `07-orchestrators` (was 06-jobs) — the orchestrator contract from `notes/orchestrators-eval.md`;
   the single-agent default; jobs of worktrees (`anfs work`'s general half); Firstmate as the
   second, when wanted.
8. `08-statusline` (was 07) — the active plan on the person's screen, per harness.

Outside chorus, before 03: **psm's space scope** (decision 14): a record per scope, `--by
space:<id>`, wsm calling psm for a space's skills, hooks and the other tooling as psm resources.

herdr (`notes/herdr-eval.md`, 2026-12-11): its sidebar is a second place for 08's line, per
workspace, and a herdr workspace with its worktrees is close to 07's jobs.

## Open questions

1. **Chorus and anfs's agent layer** (dispatch, inbox, approvals, the coordinator). Proposed: anfs
   runs agents (where, when, with what access), chorus says what work exists and its state;
   neither depends on the other; either may publish events the other consumes.
2. **Where chorus's own tracking lives.** Here (anfs-dev's docs) until chorus can manage a
   project; then wherever its project config says, like any other.

3. **Where a space's choice is written** (decision 12): in chorus's own config keyed by the space
   (decision 1 as it is), or a `space.yml` stanza (the wsm-spaces review's stanzas).
4. **What is left of decision 10(a)** once psm manages agent tooling: likely `chorus doctor` for
   its own pieces only (`hooks status --probe`), the harnesses' versions being their packages'.
5. **The method's brief and the instructions drop-in** (`units/harnesses.md`): one mechanism or
   two.

Open question 1 now meets the orchestrator contract (decision 15): anfs runs agents, an
orchestrator plugin is how chorus hands work to whatever runs them.

## Completion Criteria

- An agent in any of the three harnesses, started in any directory, is told the project, its
  source and its rules before its first change to a governed path, and is stopped (or warned, as
  the project says) on a governed repo's main branch.
- A unit's status is never written by hand, and `chorus next` is how a session finds the work.
- Two sources behind one interface, the default format one of them.
- A space can choose its own source, method or orchestrator, and an agent changing a path under
  it works by that space's choice; elsewhere, by the user scope's.
