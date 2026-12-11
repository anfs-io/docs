---
objective: Chorus is an agent-first project manager — a bridge between wherever a project's work is written down and the agents doing it — so an agent that touches a managed project, from any directory and in any harness, knows it is managed and works its way
status: 01 and 02 merged 2026-12-11; paused while chorus is used on shell-frameworks and docs-cleanup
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

In order:

1. `01-guard` — `stack/chorus`; the project config; `chorus check` and `chorus brief`; `chorus
   skip`; the Claude Code adapter; the git backstop; the skill. The guard needs no status: it
   rules on git alone (the governed repo, its branch). No git hook: that comes with 03.
2. `02-harnesses` — the OpenCode and Pi adapters. (The pointer in each harness's user
   instructions was dropped: the brief at session start does that job.)
3. `03-status` — status that cannot drift (question 2), on the default source; the git
   pre-commit backstop (moved here from 01, 2026-12-11).
4. `04-next-and-note` — `chorus next`, `chorus note`.
5. `05-sources` — the source interface written down from what 01–04 needed; the default format
   specified as one source; a second (GitHub issues or an ovm vault) to prove the interface.
6. `06-jobs` — worktrees as a project's option (decision 8); `anfs work` onto it, or not.
7. `07-statusline` — the active plan, or "no plan", on the person's screen: one file dropped into
   each harness's status line drop-in (`units/harnesses.md`), after that unit.

herdr (`notes/herdr-eval.md`, 2026-12-11): its sidebar is a second place for 07's line, per
workspace, and a herdr workspace with its worktrees is close to 06's job.

Chorus's own adapters move onto the drop-ins when `units/harnesses.md` provides them; its
`settings.json` merging moves to stack/claude.

## Open questions

1. **Chorus and anfs's agent layer** (dispatch, inbox, approvals, the coordinator). Proposed: anfs
   runs agents (where, when, with what access), chorus says what work exists and its state;
   neither depends on the other; either may publish events the other consumes.
2. **Where chorus's own tracking lives.** Here (anfs-dev's docs) until chorus can manage a
   project; then wherever its project config says, like any other.

## Completion Criteria

- An agent in any of the three harnesses, started in any directory, is told the project, its
  source and its rules before its first change to a governed path, and is stopped (or warned, as
  the project says) on a governed repo's main branch.
- A unit's status is never written by hand, and `chorus next` is how a session finds the work.
- Two sources behind one interface, the default format one of them.
