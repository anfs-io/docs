---
type: unit
id: chorus
objective: "Chorus is anfs's opt-in agent layer: at the user scope it manages every installed harness's hooks and tooling, sees every agent session and puts it on the bus, gates changes by the rules of whatever workflow a scope installed, and carries the agent tooling anfs used to ship (dispatch, the inbox and approvals, the coordinator)"
state: active
v1_status: "01 and 02 merged 2026-12-11; revised 2026-12-15 with the person (decisions 12-19: chorus the agent layer, the workflow a separate package, anfs's agent tooling moves in; decision 20: the base and the chorus stack, built 2026-12-15); waits at the end of the roadmap"
---

# chorus

Superseded (anfs-1cmao, anfs-ov2uo, 2026-12-23): chorus is emptied and its name reserved. Its
pieces have owners: the records are dsm's (anfs-hgiui), the guard, skips and a session's start are
agm's lifecycle hooks (`agm help guard`, `agm help hooks`), the reports rsm's, dispatch and notify
anfsd's, the harness adapters anfs/claude's, anfs/opencode's and anfs/pi's, the stack core's
`bus` and `ui` (the agents stack until anfs-mku3m). What follows is history, as written. Its open items are to move to the units of
their owners (agm, dsm; the person's lean of 2026-12-23, question 13 of anfs-1cmao).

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

## Revision (with the person, 2026-12-15): the agent layer, and the workflow apart

Talked through with the person on 2026-12-15, in three steps. A first draft (scopes for chorus,
psm managing all agent tooling, a core with source/method/orchestrator plugins) was replaced the
same day by what follows. Chorus at the user scope sees every harness and every session, which
makes it the capstone of anfs's agent story, closer to the bus than to a workflow. The workflow
anfs-dev uses is a second, separate thing. And the agent tooling anfs built in October
(`units/agents.md`), before chorus meant this, belongs in chorus. `AGENT-NATIVE.md` principle 9
("anfs ships mechanisms; workflows are tenants") already draws that line: it names the risk of
"anfsd accreting workflow opinions until it is chorus again". Chorus is that tenant, by design.

12. **Chorus wraps the harnesses, as pmm wraps machines and ppm wraps brew and mise.** It lives at
    the user scope only. It knows which harnesses are installed (Claude Code, OpenCode, Pi), owns
    their hooks, instructions and status line, and sees every session in every harness. Decision
    10(a) becomes its main job. `units/harnesses.md`'s drop-ins fold into chorus: chorus is the
    one manager of them (as psm is of skills); a package that extends a harness hands its file
    to chorus, never to the harness's config.
13. **One hook dispatcher per harness, with two roles.** *Report:* every harness event (a
    session started, a file edited, a tool run) goes on the bus as an event
    (`io.anfs.agent.*`, the spec's catalog), for any listener. *Gate:* a change is allowed or
    refused at once, by the rules of the workflow installed for the path's scope (decision 9:
    the path changed decides). The bus cannot gate (it is fire-and-forget), so chorus answers
    the gate itself and publishes the rest. 01/02's adapters become this dispatcher.
14. **The workflow is a separate package**: anfs-dev's way of working (units, plans and logs,
    the roadmap and backlog, findings written down, work off the default branch), installed
    globally or for a space. It is skills plus **rules declared as data** (e.g. `protected:
    default-branch`, `plan: required`); it ships no hook code. A skill can advise but not
    enforce, so chorus's gate enforces whatever rules the scope's workflow declares. Where the
    work is written down (the docs format) belongs to the workflow, not to chorus. Its name is
    open (question 6).
15. **psm stays the skills manager** (it wraps the skills CLI), gaining a space scope and a
    record per scope, so a workflow's skills install per space and wsm calls `psm install --by
    space:<id>`. This reverses ../items/anfs-h33f-records.md' decision 5 for skills only, and answers
    ../items/anfs-6jk9-skills.md' open question 2 (its log.md).
16. **anfs keeps the mechanisms; the agent tooling moves into chorus** (opt-in: installed when
    the person lets chorus manage their agents):
    - **Stays anfs:** the event log (`anfs_emit`, `anfs events`, the spool, the spec), callbacks,
      `anfs rpc` and the ui, NATS and anfsd's shipper, recorder and podman follower, space ids and
      the actor fields, `anfs report` (filing a bug is for people too), the lease library
      (`lib/anfs/lease.sh`), `anfs tool`. The `anfs-bug-report` skill stays with anfs.
    - **Moves to chorus:** dispatch (`anfs agents`, anfsd's rules that run agent CLIs,
      `dispatch:`); the inbox and approvals (`anfs inbox`, `land:`, `approvals:`) and their
      notifications (`notify:`); the coordinator (agents/06: the role leases, `wsm listen`, the
      Claude hooks, the prompt hook showing pending items); `anfs interaction` and its skill;
      `anfs work`'s general half: **jobs move to the workflow package** (decided 2026-12-15).
    - **Jobs** (the person, 2026-12-15): a job (several repos' worktrees on one branch, a
      directory per job, status across them, a remove that refuses unmerged work) is a way of
      working, so it is the workflow's, for any space that installs it. Its repos come from the
      space (`repositories:` in `space.yml`, all or some), not anfs source aliases. A space adds
      its own environment and setup to a job by a hook: anfs-dev's supplies today's isolation
      (pmm's socket directory, an ssh port range, TMPDIR) and `ANFS_WORK`; core's hand-over
      (`lib/anfs/work.sh`, a job's copy of an installed tool) stays anfs's, as the way anfs's
      own tools are developed. Jobs and the gate are one idea: a job's worktrees are where the
      rule "off the default branch" sends the work. Today: `anfs work` in anfs-dev's `dev`
      package; moves with plan 04.
    - **How:** anfsd stays one daemon; its dispatcher, inbox and notifier are off unless chorus
      is installed (agents/02d's per-space "dispatcher off" becomes the default). chorus ships
      `anfs-agents` and `anfs-inbox` (anfs already runs a package's `anfs-<name>`), so without
      chorus they are not there. **wsm stops writing a space's `.claude/settings.json`**
      (agents/06): harness settings are chorus's, at the user scope (decision 13).
17. **The line, for now:** no orchestrators (Firstmate, beads) and no other sources (GitHub
    issues, Jira, Linear). They come later as plugins (the orchestrator contract is in
    `notes/orchestrators-eval.md` section 2; Firstmate is packaged, `units/firstmate-foundation.md`),
    and shape nothing now.
18. **Chorus answers its open question 1:** it is anfs's agent layer, the view of every agent
    session on the bus, and the home of dispatch. Not a second bus: it is a tenant of anfs's.
19. **Built at the end of the roadmap**, after pmm, on the VMs (see Plans). agents/02b, 04 and 06
    are merged and installed: the move is real work across core (anfs, wsm), runtime (anfsd) and
    their tests, written as plans here, not done ahead.

Kept: 1 (projects never depend on chorus), 2 (now the workflow's concern; sources deferred), 3-5,
7, 9, 11. Changed: 6 by 13; 8 by 16; 10 by 12.

## Decision 20 (the person, 2026-12-15): the base, and the `chorus` stack for scaling up

20. **The install is a base with no background process, and a `chorus` stack for scaling up.**
    - **The base is `core/system`**: the toolkit (anfs, ppm, pcm, psm, wsm, podman, node,
      varlock, the skills) and nothing that keeps running. `core/ui` left it (core/system 0.2.0);
      `install.sh` installs only the base. This removes the cause of setup/07's "partial" fresh
      install (core/ui mounting a file only core/nats makes).
    - **The `chorus` stack**, `stack/stacks/chorus` (core can name nothing of the stack source):
      `stacks: [core/system]`, core/nats and core/anfsd (the bus, user services), core/ui running,
      and stack/chorus. It is **scaling up**: several machines, agents orchestrated for you; its
      description is written for a person deciding that.
    - **Names:** the chorus *package* (stack/chorus: the tool, the guard, the brief, the
      adapters) and the workflow package (decision 14, open question 6) install light, with no
      bus. The chorus *stack* is the bus. "Install chorus" means the stack.
    - **Nothing in the base needs the bus.** Every tool writes its events to the per-space log
      files; installed later, anfsd ships the history already on disk (verified 2026-12-15: a
      month file with no cursor is read from its start, runtime `internal/spool`). `anfs report
      wait` follows the files, as before; it needs no bus path, since on a host the files are
      never behind the bus and the recorder writes what others publish into them.
    - **The bus's commands are not in the base** (the person, 2026-12-15, replacing "exit 69
      checks"): `anfs bus`, `anfs agents`, `anfs inbox` are core/anfsd's `anfs-<name>`
      executables (anfs's existing package-command mechanism: anfs execs `~/.local/bin/anfs-<name>`
      for a name it does not declare, and its help lists them under "From packages"), so they
      appear only once the chorus stack (or core/anfsd) is installed; on the base `anfs bus` is an
      unknown command and `anfs --help` names none. The bus's library moved with them:
      `lib/anfs/bus.sh` is core/nats's `~/.local/lib/anfs.d/nats/bus.sh`. Left in the base, as
      optional paths: `anfs events validate` (it runs anfsd's validator: 69 without it, `next:
      ppm install core/anfsd`), `anfs report`'s render-unless-anfsd. Not the ui: it depends on the bus
      (below).
      - **`anfs events validate` stays in the base** (decided 2026-12-15, the small-1215 batch;
        anfs 0.30.0): it checks the base's own files (every tool writes them, bus or not), by the
        base's scopes and specs (events.sh, wsm), and needs anfsd's *binary*, not the bus; and a
        package cannot add a verb to the base's `events` group (a declared command wins over
        `anfs-<name>`), so moving it would split `events ls` from `validate` under a new name.
        Its hint no longer says `anfs install chorus`: core's code names no stack of another
        source (the chorus stack is the stack source's), so it names the package that ships the
        validator, `ppm install core/anfsd`; core/anfsd's `anfs bus|agents|inbox` say `ppm
        install -r core/nats` when bus.sh is missing. core's `system.bats` holds core's code to
        no `anfs install chorus`. Revisit if a second validator command appears.
      Dispatch, the inbox and approvals move to stack/chorus with plan 05 (decision 16), not now.
    - **The dashboard depends on the bus** (the person, 2026-12-15, replacing "runs without the
      bus"): core/ui's `container.yml` declares `depends: [nats, anfsd]`, as a package declares
      `depends:`, and pcm (0.14) has ppm install them before the ui starts (`ppm install
      --if-missing --by container:core/ui`), so installing the ui by any route (`pcm up ui`, `pcm
      install`, the chorus stack) brings the bus, and `pcm remove ui` lets go of it. The ui never
      tells anyone to install something: its reader-password mount is required again (pcm 0.13's
      optional `x-pcm.mounts` `source:` is gone: only the ui used it, and a mount that silently
      disappears hides a broken dependency); a missing or unreadable password is "Bus broken"
      (core/nats is broken or half-installed: `ppm install -r core/nats`), and an unreachable bus
      is an ordinary error ("cannot connect to <url> (is it running? anfs bus status)"). The base
      still runs nothing: the ui is not in it, and `pcm up ui` there is scaling up by hand.
    - **Reports need no bus**: they belong to the workflow package (decision 14), not to chorus's
      agent layer; the plan moved from `chorus/09-report` to `units/workflow.md`'s `01-report`.
    - **Later:** onboarding may ask whether to scale up (BACKLOG).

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

01 and 02 are built and stand: their guard's rules become the workflow's first declared rules,
their adapters the dispatcher (decision 13). The rest, revised 2026-12-15:

1. `01-guard` — done 2026-12-11.
2. `02-harnesses` — done 2026-12-11.
3. `03-harness-layer` — chorus as the harnesses' manager: the dispatcher's two roles (gate,
   report), `io.anfs.agent.*` events, the drop-ins folded in from `units/harnesses.md`.
4. `04-workflow` — the workflow package (decision 14): its skills, its rules as data, the gate
   enforcing them per scope, and jobs (decision 16, from anfs-dev's `anfs work`). Needs psm's space scope first (decision 15, a resources plan).
5. `05-agent-tooling` — dispatch, the inbox and approvals, the coordinator and `anfs
   interaction` move from core and anfsd into chorus (decision 16); wsm stops writing harness
   settings.
6. `06-status` — status that cannot drift (question 2), the workflow's; the git pre-commit
   backstop.
7. `07-next-and-note` — `chorus next`, `chorus note`.
8. `08-statusline` — the active plan on the person's screen, per harness (herdr's sidebar too,
   `notes/herdr-eval.md`).

9. ~~`09-report`~~ moved 2026-12-15 (decision 20) to the workflow package: `units/workflow.md`,
   plan `01-report`. Reports read git, the docs and the event log files, run by a timer; no bus.

Later, not planned (decision 17): orchestrators, other sources.

## Open questions

1. ~~Chorus and anfs's agent layer~~: answered 2026-12-15, decision 18.
2. **Where chorus's own tracking lives.** Here (anfs-dev's docs) until chorus can manage a
   project; then wherever its project config says, like any other.
3. **Where a space's choice of workflow is written**: chorus's config keyed by the space
   (decision 1 as it is), or a `space.yml` stanza (AGENT-NATIVE.md's "slots", the wsm-spaces
   review's stanzas).
4. **The workflow's rules as data**: their vocabulary, and what the gate does with a rule it
   does not know.
5. **The events chorus publishes**: which harness events, how much of each (a prompt? a file's
   path, never its content), and the privacy rule for them.
6. **The workflow's name.** The person's to choose. Its unit is `units/workflow.md` until then.
7. **Jobs and the harnesses' own worktrees** (Claude Code's worktree isolation for a session or a
   subagent, herdr's workspaces): the workflow's jobs should be the multi-repo layer those sit
   in, not a third mechanism beside them. For plan 04.
8. **Several machines** (`notes/multi-machine.md`, 2026-12-15): jobs as branches pushed to the
   remote with a claim every machine sees; the bus across machines (NATS leaf nodes over the
   tailnet, tsm's network); claims as JetStream key-value leases (today's `wsm lease` is one
   machine's files); herdr the cockpit (seeing and driving), chorus the coordinator behind it.
   For plans 03-05.

## Completion Criteria

- An agent in any of the three harnesses, started in any directory, is told the project, its
  workflow and its rules before its first change to a governed path, and is stopped (or warned,
  as the rules say) where they say.
- Every session in every harness is visible on the bus as it happens.
- A space can install its own workflow; elsewhere the user scope's applies.
- Without chorus, anfs has no agent commands (`anfs agents`, `anfs inbox`) and anfsd runs no
  agents; with it, they work as they did.
- A unit's status is never written by hand, and `chorus next` is how a session finds the work.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-5dab](../items/anfs-5dab-chorus-0-14-fixes-from-cnfs-s-conversion.md) task, ready: chorus 0.14 fixes from cnfs's conversion (appwork's feedback)
- [anfs-939eo](../items/anfs-939eo-chorus-index-awk-over-every-path-hits.md) bug, ready: chorus index: awk over every path hits ARG_MAX past ~8k files (links, tasks, needs lost)
- [anfs-krd7m](../items/anfs-krd7m-the-answer-panel-s-select-shows-blank.md) bug, ready: The answer panel's select shows blank options: a block's it shadowed the choice
- [anfs-wfuad](../items/anfs-wfuad-supersedes-items-and-docs-say-what-they.md) plan, ready: supersedes: items and docs say what they replace, lint holds both ends, the ui links them
- [anfs-yka2u](../items/anfs-yka2u-cnfs-run-wsm-migrate-and-dsm-migrate-on.md) task, ready: cnfs: run wsm migrate and dsm migrate on its spaces and docs stores (dsm 0.1.0, chorus 0.34.0)
- [anfs-2nyqr](../items/anfs-2nyqr-dsm-show-3-4-s-notice-list-1-9-s.md) plan, ready: dsm show (3.4 s), notice list (1.9 s), questions (0.6 s): read from the index and the store cache
- [anfs-2tsy](../items/anfs-2tsy-an-agent-s-refused-for-now-open.md) idea, draft: An agent's `chorus skip`: refused for now, open
- [anfs-kb4x](../items/anfs-kb4x-nothing-parses-a-package-s-before-ppm.md) idea, draft: Nothing parses a package's `package.yml` before ppm does
- [anfs-1z1y](../items/anfs-1z1y-ppm-does-nothing-when-the-package-s.md) bug, draft: ppm: `remove` does nothing when the package's directory is gone from its source
- [anfs-lqyu](../items/anfs-lqyu-what-the-first-managed-unit-showed.md) idea, draft: What the first managed unit showed
- [anfs-3u7q](../items/anfs-3u7q-chorus-lint-the-other-contradictions-r1.md) idea, draft: chorus lint: the other contradictions R1 names (commits for a draft item; merged, no log)
- [anfs-81u2](../items/anfs-81u2-the-base-and-the-stack-what-is-left.md) task, draft: The base and the `chorus` stack: what is left
- [anfs-941c](../items/anfs-941c-chorus-export-import-tool-adapters-for.md) idea, draft: chorus export|import <tool>: adapters for beads, spec-kit, Backlog.md, Linear
- [anfs-9lut](../items/anfs-9lut-export-items-to-beads-and-linear-format.md) idea, draft: Export items to beads and Linear (FORMAT.md 6's mapping)
- [anfs-bu4y](../items/anfs-bu4y-install-the-github-issue-forms-chorus.md) task, draft: Install the GitHub issue forms (chorus format github) into the governed repos
- [anfs-ibu0](../items/anfs-ibu0-chorus-report-facts-the-migration-s-day.md) idea, draft: chorus report facts: the migration's day lists every item as added
- [anfs-j0ud](../items/anfs-j0ud-chorus-report-what-is-left.md) task, draft: chorus report: what is left
- [anfs-z66h](../items/anfs-z66h-chorus-import-gh-issue-an-issue-filed.md) idea, draft: chorus import gh <issue>: an issue filed with the forms becomes an item (issue:)
- [anfs-01el](../items/anfs-01el-chorus-list-an-updated-date-the-item.md) idea, draft: chorus list: an updated date (the item file's last commit), for the ui's Updated column
- [anfs-8qa9](../items/anfs-8qa9-what-to-take-from-swamp-club-evaluated.md) idea, draft: What to take from swamp-club (evaluated 2026-12-16)
- [anfs-kk68](../items/anfs-kk68-wayfinder-matt-pocock-s-skills-and.md) idea, draft: Wayfinder (Matt Pocock's skills) and chorus: integrate, take inspiration, import
- [anfs-m2a6](../items/anfs-m2a6-review-the-agent-workflow-end-to-end.md) plan, draft: Review: the agent workflow end to end (chorus and the bus)
- [anfs-mwz3](../items/anfs-mwz3-evaluate-orca-orca-dev-vs-anfs-gaps-lift.md) plan, draft: Evaluate: Orca (orca.dev) vs anfs (gaps, lift, incorporate)
- [anfs-s148](../items/anfs-s148-ideas-lifted-from-the-chorus-projects.md) plan, draft: Ideas lifted from the Chorus projects survey (identity, sessions, wakes, messages, verdicts, waits)
- [anfs-2p1d5](../items/anfs-2p1d5-search-page-polish-no-sort-select-on-the.md) task, draft: Search page polish: no Sort select on the phone when no column sorts; doc paths wrap in Ref
- [anfs-ds7iv](../items/anfs-ds7iv-a-notice-s-document-is-a-backlink-of.md) task, draft: A notice's document is a backlink of that document; the ui's document page lists its references
- [anfs-e79i2](../items/anfs-e79i2-register-question-asked-and-question.md) task, draft: Register question.asked and question.answered in anfs-io/events' type registry
- [anfs-g87qk](../items/anfs-g87qk-org-splits-a-moved-item-keeps-its-id-an.md) idea, draft: Org splits: a moved item keeps its id; an item's commits in repos another store governs
- [anfs-ha6fp](../items/anfs-ha6fp-evaluate-chorus-vs-spec-kit-backlog-md.md) plan, draft: Evaluate: chorus vs Spec Kit, Backlog.md, beads, Linear, again (gaps, compatibility, deps)
- [anfs-hzhgq](../items/anfs-hzhgq-q-a-the-second-pass-context-on-every.md) plan, draft: Q&A, the second pass: context on every question, discuss wakes the asker, a UX rethink
- [anfs-l8leg](../items/anfs-l8leg-session-summaries-closing-an-item.md) plan, draft: Session summaries: closing an item records its decisions and rejected options, harness-neutral
- [anfs-sezza](../items/anfs-sezza-start-on-a-ready-item-the-ui-s-button.md) plan, draft: Start on a ready item: the ui's button wakes the coordinating session, as an approval typed in chat
- [anfs-xgekb](../items/anfs-xgekb-register-notice-event-types-in-anfs-io.md) task, draft: Register notice.* event types in anfs-io/events' type registry
- [anfs-2h75h](../items/anfs-2h75h-chorus-reports-defined-by-each-space.md) plan, draft: chorus reports defined by each space: audience, schedule, prompt, and reach into its subspaces
- [anfs-eoeiy](../items/anfs-eoeiy-chorus-search-check-the-code-repos-only.md) task, draft: chorus search: check the code repos only when commits are read; a prefix index if needed
- [anfs-gc63c](../items/anfs-gc63c-check-bats-timing-a-governed-check-is-50.md) bug, draft: check.bats timing: a governed check is ~50 ms on a loaded Mac, the 50 ms limit fails on main too
- [anfs-pvkbg](../items/anfs-pvkbg-extension-keys-x-tool-which-anfs-files.md) idea, draft: space.yml's top-level keys are resources, each read by one tool (not x-<tool>, not tool names)
- [anfs-0km6l](../items/anfs-0km6l-epics-tagged-bundles-of-items-across.md) idea, draft: Epics: tagged bundles of items across units, tiled in the ui; first, christmas-2026
- [anfs-1cmao](../items/anfs-1cmao-revisit-the-workflow-once-agm-lands-the.md) idea, draft: Revisit the workflow once agm lands: the guard, skip, reports, the skill
- [anfs-z0xaj](../items/anfs-z0xaj-dsm-notice-reads-from-the-index-and-the.md) task, draft: dsm notice reads from the index and the store finder's cached tree, not wsm each read
- [anfs-ijkp](../items/anfs-ijkp-says-manages-no-project-when-one-is.md) idea, done: `ppm install stack/chorus` says "manages no project" when one is declared
- [anfs-ko1r](../items/anfs-ko1r-guard.md) plan, done: the guard: chorus knows its projects, and an agent is told before it changes one
- [anfs-bl0i](../items/anfs-bl0i-harnesses.md) plan, done: OpenCode and Pi: the same guard and brief in two more harnesses
- [anfs-ng2d](../items/anfs-ng2d-core-agents-md-s-development-section.md) task, done: core AGENTS.md's Development section still describes chorus format 1 (plan.md, log.md)
- [anfs-aami](../items/anfs-aami-chorus-drop-project-import-and-the-0-10.md) plan, done: chorus: drop project import and the 0.10 projects/ warning
- [anfs-daqw](../items/anfs-daqw-a-chorus-project-is-defined-in-its-docs.md) plan, done: A chorus project is defined in its docs repo, not a hand-written file per machine
- [anfs-krnm](../items/anfs-krnm-format-2-for-a-second-project-what-cnfs.md) idea, done: Format 2 for a second project: what cnfs's feature lists need
- [anfs-dlj3o](../items/anfs-dlj3o-check-bats-the-cache-found-again-fails.md) bug, done: check.bats: 'the cache: found again' fails on main (no #w user.list line)
- [anfs-km1rx](../items/anfs-km1rx-chorus-docs-still-name-chorusui-paths.md) task, done: chorus docs still name ChorusUi::Paths and ROUTE_* (gone, anfs-n5llj); ui needs core/ui 0.16
- [anfs-v19zc](../items/anfs-v19zc-chorus-documents-one-typed-class-beside.md) plan, done: Chorus documents: one typed class beside work (ADRs, standards, reviews, research), a format 2.1
- [anfs-xvz2x](../items/anfs-xvz2x-chorus-ui-links-a-ui-base-url-setting.md) task, done: chorus: ui links (a ui base URL setting, show --url, json url) and the report-as-item skill rule
- [anfs-3smkn](../items/anfs-3smkn-chorus-index-a-source-no-store-owns.md) bug, done: chorus index: a source no store owns fails (index.sh:77 ${#FMT_SRC##*/}: bad substitution)
- [anfs-49apq](../items/anfs-49apq-org-step-1-docs-store-ids-repository.md) plan, done: Org step 1: docs-store ids, repository roles in space.yml, chorus reads spaces (no projects)
- [anfs-4gg9e](../items/anfs-4gg9e-chorus-repo-resolves-the-source-through.md) bug, done: chorus --repo resolves the source through wsm repo list: 0.6 s of every ui read
- [anfs-4ysxi](../items/anfs-4ysxi-a-register-role-naming-a-repository-that.md) idea, done: dsm: a register that is only a register (notices, no items) is a store
- [anfs-7xlta](../items/anfs-7xlta-check-bats-the-cache-test-fails-on-main.md) bug, done: check.bats: the cache test fails on main (no #w line for ~/.config/anfs/user.list in projects.tsv)
- [anfs-adru2](../items/anfs-adru2-deferred-a-sqlite-index-for-the-ui-s.md) plan, done: A SQLite index of a source (items, Q&A, events, commits, docs); git stays the single truth
- [anfs-h6hz7](../items/anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md) idea, done: Benchmark chorus search: the SQLite FTS5 index against ripgrep, for speed and query flexibility
- [anfs-hgiui](../items/anfs-hgiui-split-chorus-the-records-into-core-items.md) plan, done: Split chorus: records become dsm in core; notify and dispatch are core; chorus keeps the workflow
- [anfs-hw0r8](../items/anfs-hw0r8-org-step-2-the-hierarchy-stores-up-the.md) plan, done: Org step 2: the hierarchy: stores up the tree, inherited reads, search and orientation
- [anfs-ivt4w](../items/anfs-ivt4w-org-step-3-references-across-stores.md) plan, done: Org step 3: references across stores: {store, id}, prefix resolution, backlinks
- [anfs-k5trr](../items/anfs-k5trr-chorus-search-snippets-for-the-top-rows.md) plan, done: chorus search: snippets for the top rows, ids and title: indexed, a --grep mode (rg)
- [anfs-kkeka](../items/anfs-kkeka-org-step-5-an-lgat-shaped-fixture-that.md) task, done: Org step 5: an LGAT-shaped fixture that proves steps 1-4 end to end
- [anfs-nvjor](../items/anfs-nvjor-q-a-beside-the-document-a-sidecar-per.md) plan, done: Q&A beside the document: a sidecar per item, chorus ask/answer/wait, the ui's answer panel and inbox
- [anfs-r06oj](../items/anfs-r06oj-chorus-search-events-ignore-or-and-not-a.md) bug, done: chorus search: events ignore OR and NOT (a NOT b returns the events with both)
- [anfs-rbv2c](../items/anfs-rbv2c-the-derived-ready-queue-blocked-from.md) plan, done: The derived ready queue: blocked from after:, chorus next, graph view, cycle lint, cross-store after
- [anfs-rre5u](../items/anfs-rre5u-chorus-say-store-not-project-in-check.md) idea, done: chorus: say store, not project, in check and skip (--project to --store, 'a repo project X governs')
- [anfs-tbopc](../items/anfs-tbopc-chorus-search-the-one-phrase-hint-is.md) bug, done: chorus search: the one-phrase hint is quadratic in the output (25 s at 768 rows, 2.5 s at 200)
- [anfs-yntw1](../items/anfs-yntw1-search-and-orientation-chorus-search.md) plan, done: Search and orientation: chorus search over the index, the ui's search, an orient skill
- [anfs-zil8n](../items/anfs-zil8n-org-step-4-the-register-notices-with.md) plan, done: Org step 4: the register: notices with RACI, in force, responses through Q&A
- [anfs-lpqdz](../items/anfs-lpqdz-dsm-a-profile-script-for-its-reads-then.md) plan, done: dsm: a profile script for its reads, then dsm list's JSON made by SQLite (json_object), not bash
- [anfs-wcj6](../items/anfs-wcj6-chorus-md-the-structure-of-a-chorus.md) task, dropped: CHORUS.md: the structure of a chorus (chorus id, identity, several choruses on a tailnet)
- [anfs-yrz1](../items/anfs-yrz1-naming-chorus-is-every-agent-on-every.md) task, dropped: Naming: chorus is every agent on every machine; a section is a machine, a voice an agent
- [anfs-dmmqr](../items/anfs-dmmqr-digests-chorus-digest-writes-a-periodic.md) plan, dropped: Digests: chorus digest writes a periodic roll-up per unit and space, an agent's starting point
<!-- /dsm:items -->
