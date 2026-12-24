---
type: item
id: anfs-8xxb
title: "the report (was chorus/09-report)"
kind: plan
state: done
unit: workflow
alias: [workflow/01]
objective: "the workflow package's report writes what was done over a stated period, for three readers (the person, a project or product manager, the CEO), from facts gathered without AI, run by hand or daily"
v1_status: "built 2026-12-15 (stack 95f45f6, chorus 0.5.0, as chorus report until the workflow package exists); open points settled below; first real reports written (reports/2026-12-15T1502-tech.md, -summary.md); second round built 2026-12-15 (chorus 0.6.0: direction's facts, the waits marker, report.repos, help) and the first direction report written; the daily timer not loaded (the person: chorus timer install); see log.md. Was chorus/09-report (chorus decision 20)"
---

# Plan 01: the report (was chorus/09-report)

**The workflow package's** (chorus decision 14; its name is chorus open question 6, so the command
is written `report` below, `chorus report` until then). **No bus, no daemon** (chorus decision 20):
it reads git (the project's repos), the docs (units, plans, ROADMAP, BACKLOG) and the event log
files (`~/.local/state/anfs/events/`, `anfs events ls`), and runs by hand or from a user timer
(launchd, systemd). It installs with the workflow package on the base; the chorus stack is not
needed.

The person, 2026-12-15: "we do a lot every day and I don't have a summary at the end": a report
run by hand or daily, technical for them, plain for a project or product manager, and one for the
CEO on direction and progress toward the deliverable.

## The three reports

| Report | Reader | Cadence | Measured against | Spec |
|---|---|---|---|---|
| `tech` | the person | daily, or on demand | commits, plans, backlog | `reports/2026-12-15-tech.md` (the person: "the format is great", with Next) |
| `summary` | project or product manager | daily | the same facts, as outcomes | `reports/2026-12-15-summary.md` |
| `direction` | CEO | weekly, or per milestone | `DELIVERABLE.md`'s milestones | to write from DELIVERABLE.md's "How the direction report uses this" |

## The period (the person, 2026-12-15)

Every report's first line under its title: `**Period: <start> → <end> (<tz>)**`. The start is the
end of the previous report of the same kind (recorded in STATE), so no gap and no overlap; the
first run asks (or `--since`); `--since`/`--until` for any range. The file name carries the end:
`reports/<YYYY-MM-DD>T<HHMM>-<kind>.md`.

## How

1. **Facts, no AI** (`chorus report --facts --json`): for the period, across the project's repos
   (chorus's project config) and its docs:
   - commits per repo, grouped by unit or plan (from the message and paths), version bumps;
   - plans whose status changed; ROADMAP lines ticked; BACKLOG entries added and done;
   - decisions recorded ("Decided (the person, ...)" sections added);
   - notes and reviews added;
   - notable events from anfs's log (installs, `site.*`, reports filed and closed);
   - **what waits on the person** (BACKLOG and plans: "waits for the person", "the person's step");
   - for `direction`: each milestone's units and their status.
2. **The narrative**: an agent run turns the facts into the report, stating nothing the facts do
   not hold; each item links to its plan, log or commit (tech).
3. **Checks**: the summary and direction reports name no tool, host, address or path (a "no
   internals" check over the text, against the facts' identifiers); every claim traces to a fact.
4. **Delivery**: the files in the docs' `reports/`; an OS notification; optionally the summary
   published as a shareable page. Daily by a user timer (launchd, systemd), never a daemon; with
   the chorus stack, dispatch may run it instead (optional).

## Open (as drafted)

1. Sources: this machine's checkouts only, or also what other machines pushed (remotes, after
   `notes/multi-machine.md`)?
2. Which harness writes the narrative headless, and its budget.
3. The summary's cadence: daily, or weekly as `direction`?
4. DELIVERABLE.md's questions, before `direction` is built.

## Settled (2026-12-15, built: stack 95f45f6, chorus 0.5.0)

Built in stack/chorus as `chorus report`, until the workflow package exists (its name is chorus
open question 6): the code is `~/.local/lib/chorus/report/report.sh` with the kinds' specs and the
timer's templates beside it, sourced only by the report and timer commands, so it moves as a
directory. The package's README ("Reports") is the reference; `chorus help reports` the summary.

1. **Sources: this machine's checkouts.** The project's governed repos (chorus's project file,
   each by its git common directory: the default branch's commits by committer time, version
   bumps in `package.yml`/`stack.yml`, local branches not merged) and its source (the docs: their
   diff over the period). The event log through `anfs events ls --all --since`. No remotes, no
   bus: what another machine has not pushed and pulled here is not seen. A governed repo that is
   not here (runtime) is a source `missing`.
2. **The narrative: a headless harness run**, a setting: `CHORUS_REPORT_NARRATIVE` (default
   `claude -p --safe-mode --tools "" --no-session-persistence`: no CLAUDE.md, hooks or tools), run
   by `sh` in an empty directory, the prompt on stdin (the rules, the kind's spec, the newest
   report of the kind as the format's example, the facts as JSON), the body on stdout; chorus
   writes the title and the Period line itself and cleans the body. `CHORUS_REPORT_TIMEOUT` (900
   s). The budget: one run per report, plus `CHORUS_REPORT_RETRIES` (1) when a check finds
   something. Tests stub the command (`tests/report.bats`): no test calls a model. Nothing done in
   the period: no run, no file, the state kept.
3. **Checks** (`chorus report check <file>`, run after every narrative): summary and direction
   name no code, path, URL, IP address, `.local`-style host, commit, version, plan (`unit/NN`), or
   one of the facts' identifiers (the repos', the bumped packages', the events' subjects', anfs,
   chorus, git, this host) as a lowercase word, less `CHORUS_REPORT_PLAIN_WORDS` (core, stack,
   docs, ...); a product's name as written (Bitwarden) passes. Every kind: each commit hash named
   is a commit of the period, each version and plan named is in the facts. Direction: no
   percentages, every milestone named. A finding left after the retries is a warning, the report
   is written and recorded, exit 1. What is not checked: that each sentence's claim follows from
   the facts (a judge pass, later).
4. **Delivery: files, and an OS notification** with `--notify` (osascript, notify-send). `chorus
   timer install [--at 18:00]` writes and loads a launchd agent or a systemd user timer running
   `chorus report new tech summary --notify --project anfs` daily; **not loaded on this Mac**:
   the person's command is `chorus timer install`. `direction` stays by hand (weekly, or at a
   milestone).
5. The summary's cadence (open 3): daily, as the person said. DELIVERABLE.md's questions (open 4):
   answered there (agreed 2026-12-15).

The period's start, from STATE (`$XDG_STATE_HOME/chorus/reports.jsonl`), and the file name
(`reports/<YYYY-MM-DD>THHMM-<kind>.md`) are as above. `-n`, `--json`, `report list`, `report
facts`, `-f` (the same end again is 73), 64 for the first report with no `--since`.

## Second round (2026-12-15, chorus 0.6.0)

The leftovers of the first build (BACKLOG, "chorus report: what is left"), asked by the lead:

1. **direction's facts, trimmed** (`chorus report facts direction`): what direction needs and
   nothing else. Per milestone, the units and plans its row names (a plan by `unit/NN`, a range
   `unit/NN-MM` as each; a unit by a plan of it, by its name in the milestone's name, or by its
   name anywhere in the row outside backticks), each with its status at the end (a plan's log
   too), their status changes in the period, and the commits counted by unit or plan, never
   their subjects. A unit's commits go to the milestones that name it most closely (a plan of it,
   else its name in the milestone's name, else anywhere), a plan's to those naming the plan; a
   commit with no plan counts for the unit its package is named after. Also: commits counted
   outside every milestone and with no unit; ROADMAP ticks; the person's decisions ("(the
   person" in the decision's heading); DELIVERABLE.md added, changed (its lines) or unchanged;
   what waits on the person; the identifiers the no-internals check refuses. No commit list,
   version, branch, event item or document list. The kind's spec (`report/direction.md`) says
   what each key is. Then one real run, 2026-12-08 00:00 +08 → now.
2. **What waits on the person, by a marker**: the label `**Needs the person:**` (exact; bold or
   not), on an entry's line or a line under it, in BACKLOG, ROADMAP or a plan, is a wait
   (`marked: true`, listed first). The phrases stay as the fallback (`marked: false`), with "by
   hand, before/when/after" added; text in quotes or backticks is not read for either (a document
   that names the convention), and `**Done:` ends an entry as `**Done**` does. Written in the
   chorus skill (SKILL.md, "Working") and its method.md ("What waits on the person"). The few
   BACKLOG entries that wait on the person today carry it; the rest are not rewritten.
3. **Extra repos for the reports**: a key in the project file, `report: {repos: [<dir>, ...]}`
   (default none), not a setting: it is per project, as `repos:` is. Read-only and never governed
   (`check` allows their default branch); read only by `report` and `project show` (one yq), so
   the hot path (check, brief) never reads it. Each is a source with `governed: false`; one not
   there is `missing`; a value that is not a list is a warning and none is read. Project anfs:
   `~/.local/share/anfs/sources/cnfs` and `~/spaces/anfs-dev/events`.
4. **The older commands' help**: a blank line after each multi-line summary's first line (check,
   brief, project list/show/add, skip new/list, hooks status), and the first lines under 72
   characters (list, show, hooks status); `help.bats` holds both rules for every command.

Tests: `report-direction.bats`, `report-waits.bats`, `report-repos.bats`, `help.bats` (temp HOME
with every XDG variable, the stub narrative: no model).

## Next (the person, 2026-12-15)

- **GitHub issues and other stats in the facts**: open and closed issues and PRs on the project's
  repos (through `gh`, when logged in; skipped with a note when not), `anfs report` reports filed and
  closed (file and GitHub), test suite counts if cheap. "Needs you" lists open reports.
- **Generic, per project**: nothing in the report is anfs's. It works for any project chorus
  manages whose docs follow chorus's format (units, BACKLOG, ROADMAP; DELIVERABLE.md for
  `direction`), e.g. cnfs or LGAT once registered (`chorus project add`). Check the specs (tech.md,
  summary.md, direction.md) for anfs wording, and test with a second fixture project.
