---
type: guide
title: "dev-process: how anfs gets developed"
---

# dev-process: how anfs gets developed

Started 2026-12-11. A handoff for the next agent, and the home for this work until it has a unit
(or whatever replaces units: see 1).

## Why

anfs has grown faster than the way it is developed. The person works in long focused stretches and
gets tired and sloppy at the end of them; agents do the same in long sessions. What survives that is
what is checked mechanically: `settings.bats`, the bash 3.2 parse test, the band pre-commit check.
What lives only in someone's head, in a 262 KB AGENTS.md or in a conversation is what slips:
links left into old paths, install hooks with no remove hook, tools that drift from the conventions,
docs written in whatever directory a session happened to start in.

The goal: one place where work is tracked, a development loop where conventions are checked rather
than remembered, and machines that can be brought in line after big changes without hand repair.

## Files here

| File | What |
|---|---|
| `README.md` | this: the threads, their state, and notes for the next agent |
| `implode-eval.md` | `anfs implode` evaluated; the proposed `ppm doctor [--fix]`, `implode -n`, a remove-symmetry test, a round trip with real packages |
| `tool-dev-efficiency.md` | why writing an anfs tool costs an agent so much; scaffold (`ppm tool new`), validator (`ppm tool validate`), an `anfs-tools` skill, splitting core AGENTS.md |
| `tool-compliance-review.md` | auditing the existing tools against the conventions, made cheap by the validator |

## Thread 1 (first): review the chorus format

The person wants to start here. The format is 18 months old, from when they first worked with
agents; review it before building more on it.

What it was (format 1; replaced on 2026-12-15 by chorus format 2, `../README.md` and
[the review](../notes/doc-structure-review.md)):

- `units/<unit>.md`: frontmatter `objective`, `status`; the unit's case, decisions, completion
  criteria. `units/<unit>/NN-name/plan.md` and `log.md` per plan.
- `ROADMAP.md`: the master checklist, in order, ticked as plans finish. `BACKLOG.md`: ideas not yet
  units. `notes/`: evaluations and investigations. `adr/`: decisions, `<package>-NNN-<title>.md`.
  `reviews/`.
- stack/obsidian's `chorus` command lists units and plans by their frontmatter; ovm manages the
  vaults the docs live in.
- `anfs work` (anfs-dev/dev) runs a job in worktrees of the sources it touches and merges it.

What went wrong in the session that wrote this (2026-12-11), as evidence, not blame:

- The session ran from an unrelated directory, so anfs-dev's instructions were never loaded and
  three anfs docs were written outside this repo.
- ADR anfs-001 (shell bands and events) was written and implemented in seven steps with no unit:
  nothing in `ROADMAP.md` says it exists, what is done or what is left.
- Every commit went straight onto `main` in the installed source checkouts, which are live on the
  machine, not through `anfs work` jobs; two parallel agents' commits interleaved in one index.
- Findings that matter later lived only in the conversation (listed under "Loose ends" below).
- `ROADMAP.md` and the unit files are long prose; status is easy to let drift.

### Direction (2026-12-11, with the person; not yet decided in detail)

Now a unit: [`units/chorus.md`](../units/chorus.md), plan 01 written. What follows is how it got there.

The review turned into this: **chorus becomes its own tool, an agent-first project manager**, as
Jira or GitHub issues are for people, built from skills and hooks for agents. Not a format inside
anfs-dev.

- **Outside the projects it manages.** A project never depends on chorus and does not know it is
  managed: no chorus file in a code repo, no `chorus:` key in `space.yml` (other tools may manage
  spaces too). What chorus knows of a project is in chorus's own config (e.g.
  `~/.config/chorus/projects/<name>.yml`): where its tracker is, which code paths it governs, how
  strict to be (`warn` or `block`).
- **The tracker is git and markdown**, as `anfs-io/docs` already is for anfs: a project ~ the
  tracker repo plus the code it governs, epic ~ unit, issue ~ plan, workflow state ~ the plan's
  `status:`, comments ~ the log, Jira's dev panel ~ which branch or job carries a plan.
- **Any kind of project**: a Ruby engine, a bash tool held to anfs's conventions, anfs core.
  Language and toolkit agnostic.
- **The point is the agent's awareness.** Whatever directory a session starts in, when it touches
  a governed path the agent knows chorus manages that project and works its way: a user-scope
  hook asks `chorus check <path>` (by the path changed, not the starting directory), a skill
  carries the method, a git hook is the backstop; a status line shows the person the active plan
  or "no plan"; a logged way out (`chorus skip "<reason>"`) instead of turning it off.
- **Worktrees are an option per project**, in the project's chorus config: this project works in
  jobs of worktrees, that one does not. `anfs work`'s general half (worktrees of several repos on
  one branch, `.job.yml`, list/show/remove refusing unmerged work) may move up into chorus; its
  anfs half (source aliases, pmm sockets and ssh ports, `ANFS_WORK`) stays anfs-dev's, supplied
  as that project's config. Open.
- **The starting point:** `chorus` today is bash in `stack/packages/obsidian` (`ls`, `show`
  frontmatter, `tests/chorus.bats`); the Ruby chorus is deprecated. It leaves obsidian for its
  own package: **`stack/chorus`** (decided 2026-12-11, to keep it simple; no package requires it),
  `chorus` in `~/.local/bin`.

- **Across harnesses** (decided 2026-12-11): Claude Code, OpenCode and Pi for now, everything in
  `stack/chorus`. The rules live once in `chorus` (`chorus check <path>`, `chorus brief [<dir>]`,
  harness-neutral, bats-tested); per harness a thin adapter that only translates its events (Claude
  Code: shell hooks, SessionStart and PreToolUse; OpenCode and Pi: a plugin), installed only where
  that harness is; the skill through anfs's skill install (every installed harness); a git
  pre-commit hook and a pointer in each harness's user instructions as the floor for any harness.
  Claude Code's `settings.json` is shared the way stack/claude already shares it: each owner merges
  in and takes out only the handlers whose command is its own adapter, keeping everyone else's, so
  chorus writes its own without going through stack/claude. Open: the status line, of which Claude
  Code has one (stack/claude's): a `chorus statusline` segment composed into it, or stack/claude's
  line calling segments of other tools.

- **Two things, one tool** (2026-12-11, after plan 02): chorus manages the installed harnesses
  (not orchestrating them) through a drop-in contract each harness's package provides
  (`units/harnesses.md`), and brings project management into each of them through it. Chorus is
  then paused and used: `units/shell-frameworks.md`, then `units/docs-cleanup.md`.

Open beside the six questions below: where chorus ends and anfs's agent layer (dispatch, inbox,
approvals, coordinator) begins (proposed: anfs runs agents, chorus says what work exists and its
state; neither depends on the other); and why not GitHub issues (proposed: plans are long design
docs, plain files an agent reads cheaply and offline, and enforcement is part of the tool).

Evidence found in the review: the tracking stopped on 2026-10-24 while 149 commits followed in
core, stack and anfs-dev; unit `status:` lines are prose and several read `pending` for merged
work (`machine-images`, `cli`, `dev-source`); `~/.claude/CLAUDE.md` links into a pre-anfs ppm path
and is dangling, so no user-scope instructions load on this Mac.

Questions for the review:

1. What is a unit for, and is the unit/plan/log split still the right grain? Should an ADR always
   have a unit, or can an ADR's Migration section be the plan?
2. Where does status live so it cannot drift: frontmatter only, the ROADMAP checklist, or derived
   (`chorus` reading frontmatter, git log)?
3. How does a session find the current work without reading ROADMAP.md whole? (A short index, or
   `chorus` output an agent can read.)
4. Where do findings go mid-session, cheaply (BACKLOG.md, a unit's log, `anfs report`)?
5. How does `anfs work` fit: is every change a job, or only multi-repo ones? What stops a session
   from committing to the live checkouts?
6. What does an agent read first? (A skill, `docs/AGENTS.md`, a space's CLAUDE.md.)

## Thread 2: make the conventions mechanical ("dev-loop")

A candidate unit, its plans in this order:

1. `ppm doctor [--fix]`: dangling links, links into legacy `~/.local/share/ppm` paths, untracked
   links into the sources, a real directory where a package declares a directory link, tracked
   files no package ships, settings files no tool reads. Implode reuses it as its last sweep.
   (`implode-eval.md`)
2. `ppm tool new` + `ppm tool validate` + the `anfs-tools` skill (`tool-dev-efficiency.md` P1-P3).
3. Split core AGENTS.md into `docs/<topic>.md` with an index (P4).
4. `anfs implode -n`, the remove-symmetry test, the round trip with a user layer and the daily
   stack packages (`implode-eval.md`).
5. The compliance review (`tool-compliance-review.md`).
6. Test selection (below): may come first; it pays off on every change.

### Test selection: which tests run, when, and why

A first-class part of the dev loop, likely its own plan ahead of the tool scaffold. In this session
agents ran whole suites by habit: packages not installed on the machine, Linux-only suites on macOS
(stack's cim hung for an hour and never exited), the slow worktree suites for a one-line change.
That is most of the wall time and a large share of the tokens of a change.

What a test (or suite) should declare, in a form a tool can read (a header comment, bats tags, or a
`tests/` manifest per package):

- **Scope:** what it covers (files, functions, commands), so a change maps to the suites it affects.
- **Platform:** `macos`, `linux`, `any`; skipped with a reason elsewhere, never failing or hanging.
- **Cost:** `fast` (default), `slow` (worktrees, VMs, containers, network), `e2e` (round trips).
- **Needs:** what must be installed or running (podman, nats, Go, a package), checked up front and
  reported as a skip, not discovered as a failure.
- **When:** `commit` (fast, affected), `merge`/`push` (all affected, slow included), `release` or
  `nightly` (e2e, round trips, the whole tree). Each `anfs work` stage and git hook runs its level.
- **Limit:** a per-suite timeout; a hang is a failure with the suite named, never a wait.

What uses it:

- A command (`anfs test [--changed|--level commit|...] [<pkg>...]`, or part of `anfs work`) that
  turns the diff into the suites to run at a level, runs them serially with `</dev/null` and the
  limits, and prints one line per suite with its time.
- The validator checks every suite declares its platform, cost and needs.
- Agents run that command instead of choosing suites; the docs say so in one line, so the choice
  stops costing tokens.

Known today: the three failing core anfs tests, cim (Linux-only, leaves ssh-agents; hung again
2026-12-12, in BACKLOG), anfs-dev's
work/hooks suites (slow: worktrees), runtime's e2e (needs nats-server and Go), the macOS and Linux
round trips (e2e).

## ADR anfs-001: state at handoff

`adr/anfs-001-shell-bands-and-events.md` (Accepted). Steps 1-5 and 7 committed, on `main`, not
pushed, in core, stack, runtime, docs, rjayroach, rws. Step 6 committed too (core `3467454`, stack
`38c7ec7`, cnfs `4eb5db0`, rjayroach `1e3c296`, anfs-dev `d0a540b`): every snippet in a band, rc
loops bands-only, anfs-dev's pre-commit refuses a snippet outside a band. `zconf` now takes the
band (`zconf 20-tools/git`). Step 8, the docs (core AGENTS.md "Shell Integration" and "Callbacks" in
full, `notes/shell-sort.md` marked adopted), is not started. None of it is pushed.

## Loose ends (move to items/, or the unit that takes them)

- This Mac, not relinked in step 6: core/pmm (`~/.ssh/config.d/05-pmm.conf` is a real file from an
  old pmm, `Host happy`; settle it, then `ppm install -f pmm`), and stack/rails (never linked; its
  `alias rg="rails generate"` would hide ripgrep's `rg`). Several packages were relinked with
  `-c` (links only) because their installs are far behind (obsidian 0.1.0, claude, pmm): their
  hooks have not run at current versions.
- stack cim's suite fails on macOS (`ip is required (iproute2)`, `stat -c`) and leaves ssh-agents
  holding bats' descriptors, so bats never exits: a Linux-only suite with no platform skip.

- core anfs tests failing before the anfs-001 work: `iso.bats` ("an older release is outdated"),
  `pcm-local-env.bats` ("a directory with only local.env is no definition"), `runner.bats` ("no test
  line starts with a bare !": `pins.bats` and `login-shell.bats` have them).
- runtime (`anfs-io/runtime`) `anfs_emit` -> `anfs_publish` rename is untested: no Go toolchain or
  nats-server on the machine that made it.
- This Mac: 190 links into pre-anfs `~/.local/share/ppm/...` paths, 40+ dangling (`~/.claude/*`,
  `.config/tmuxinator/*`, `.local/bin/anfs-*-manager`); stack/claude blocked by 7 of them. A job
  for `ppm doctor`.
- This Mac: stack/obsidian installed at 0.1.0 (predates ovm), so its wsm callback is not
  registered; a stale `wsm -> core/pvm` callback (`anfs_callback_unregister wsm core/pvm`).
- This Mac has no anfsd, NATS or UI (`ppm install anfsd`, `pcm up ui`); modern anfs was built and
  tested on another Mac.
- avante's key is in the Private 1Password vault, which service accounts cannot read: it resolves
  only on this Mac, not on remote hosts.
- In this window a parallel agent's commit (core `3467454`) carried another's `registry.bats`
  change: between it and `57ed968` that test expects a column the code doesn't have yet.


## Working agreements (for any agent on anfs)

- Work from `~/spaces/anfs-dev`; read its AGENTS.md. Docs go in this repo (`anfs-dev/docs`), code
  in the sources.
- Commit only what you changed (`git add <paths>`, never `-a`); never push unless asked. The user
  tests by hand before a step counts as done.
- Configs move forward: no history comments ("was", "no longer"), no compatibility shims.
- Never install software by hand: declare it (`package.yml` `brew:`/`system:`) and `ppm install`.
- Shell code: zsh and bash 5.2+ (only the bootstrap set is 3.2). Portable snippets in `sh/` use
  what both shells share (no associative arrays).
- Core naming: `anfs_<module>_<verb>`. In-shell events: `anfs_on`/`anfs_emit`; cross-process:
  `anfs_callback_*`; the durable log: `anfs_publish`.
- Secrets: never print a value; check lengths or `op read ... >/dev/null`. Never read
  `.env`/`.agent_credentials` files.
- Tests: `bats <dir> </dev/null`, serially (GNU parallel is not installed). Run only the suites of
  what you changed, and only for packages installed on this machine
  (`~/.local/state/ppm/installed/<source>/`). Give a suite a time limit; never wait on one. stack's
  cloud-infrastructure-manager suite is not run here: it starts ssh-agents and hung for an hour
  (2026-12-11), costing time and tokens.
