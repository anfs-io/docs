---
plan: workflow/01-report
created_at: "2026-12-15T15:04:52+08:00"
status: done
summary: chorus report (tech, summary, direction), report facts, report check, report list, chorus timer; stack 95f45f6, chorus 0.5.0; the first real tech and summary reports
---

# Log: records/anfs-8xxb-report.md

**Built** in stack/chorus (stack `95f45f6`, chorus 0.4.1 → 0.5.0), on branch `report` in
`~/work/report/stack`, rebased on main (unchanged) and merged `--ff-only`; nothing pushed. The
settled open points are in anfs-8xxb-report.md ("Settled"); the package's README ("Reports") is the reference.

## What there is

- `chorus report <kind>...` (`report new`; `chorus report tech summary`), `report facts [kind]
  [--json]` (`report --facts` is the same), `report list`, `report check <file>`, `chorus timer
  install|remove|status`, and the config group (`chorus.env` documents five `CHORUS_REPORT_*`
  settings; that also fixed `anfs tool check`'s `settings` row, which failed before on
  `CHORUS_AGENT`/`CHORUS_NOW`).
- The code: `~/.local/lib/chorus/report/report.sh` (facts, narrative, checks, delivery), the
  kinds' specs (`common.md`, `tech.md`, `summary.md`, `direction.md`) and the timer's templates
  (`timer/plist`, `service`, `timer`). It moves to the workflow package as a directory.
- `check` and `brief` (every edit, every session start) do not declare the new commands or load
  `config.sh`: the declarations had put check's timing test at 51 ms (budget 50); with the skip,
  44-45 ms, as before.
- `report check` on the hand-written samples: the summary passes; the tech sample names cnfs
  commits (not a governed repo, so not in the facts), `events v1.2.0` and `cli/07` (not in that
  period's facts): the checks work as meant on a report written by hand.

## Checks

- `bats packages/chorus/tests </dev/null`: 113 tests pass (new: `report-facts.bats` 10,
  `report.bats` 13, `report-check.bats` 5, `timer.bats` 4). Every report test uses a temp HOME
  with every XDG variable, fixture repos with commits at set times (`TZ` +08, `CHORUS_NOW`), a
  stub narrative command (no model is called), stub `anfs`, `launchctl`, `systemctl`,
  `notify-send`.
- `anfs tool check packages/chorus`: every row ok (claims and two detail rows skip, as before).

## The real run (read-only on the repos)

- `chorus report facts --since "2026-12-15 13:05 +08"`: core 4, stack 2, anfs-dev 1, docs 9
  commits; 11 version bumps; runtime `missing` (not cloned on this Mac).
- `chorus report tech`, then `chorus report summary --until "2026-12-15 15:02 +08"` (the same
  period), `CHORUS_REPORT_RETRIES=0` (one narrative run each, as approved), Claude Code `claude
  -p`: `records/anfs-b9br6-report-technical-2026-12-15.md` and `records/anfs-qwydf-summary-2026-12-15.md`, both **0
  findings** (`chorus report check` again: none). Recorded in `~/.local/state/chorus/reports.jsonl`:
  the next of each starts at 15 Dec 2026, 15:02 (+08). chorus 0.5.0's own commit (15:02:14) is
  just after the end: the next report has it.
- Read by hand: the tech report is accurate to the facts; the summary has one overstatement the
  checks cannot see ("the AI assistant ... failed on most Macs": the commit says it failed off
  nix). Claim-level checking is a leftover.
- `direction` not run: from 2026-12-08 its facts are 391 commits, 324 version bumps, 128
  documents and 214 events (`report direction -n`): too large a prompt to call cheap. Leftover:
  a direction report's facts by milestone, without the commit bodies.

## The timer

Not loaded on this Mac. To enable it (tech and summary daily at 18:00, a launchd agent):
`chorus timer install` (`--at HH:MM`; `-n` prints the file; `chorus timer status`; `chorus timer
remove`).

## Left (BACKLOG, "chorus report")

See BACKLOG.md's chorus section.

## Second round (2026-12-15, stack ed166f4, chorus 0.5.0 → 0.6.0)

The plan's "Second round". Built on branch `report-2` in `~/work/report-2/stack`, rebased on main
(vsm 0.8.1 and 0.9.0 from `live-fixes`, merged meanwhile), merged `--ff-only` (exit 0); worktree
and branch removed; nothing pushed.

- **direction's facts**: for 2026-12-08 → 15 Dec, 605 KB → 39 KB (`report facts direction -n`:
  412 commits counted, 0 versions, 129 documents, 20 waits). Units named by M8's row: prompts
  (a false hit: "without prompts") and tsm; ppm's 27 commits fall outside every milestone (M4
  names `ppm vm` only in backticks). 121 commits have no unit.
- **The marker**: `**Needs the person:**`; four BACKLOG entries carry it (one already did:
  "no one command brings a machine up"; added: the daily timer, `ppm upgrade stack/chorus`,
  space ids for user and rws). The chorus skill and method.md say how.
- **report.repos**: the project file key, not a setting (per project, as `repos:`). Project
  anfs: cnfs (7 commits in the period) and events (1); `chorus check` there: allowed.
- **Help**: eight commands' details restored; `help.bats` checks every summary.
- Tests: `bats packages/chorus/tests </dev/null`: 131, all pass but check.bats' timing test,
  which failed at 48-59 ms on a machine at load 15; main's check measured the same (50-52 ms in
  the same minutes; 30 runs each, main and the branch alternately: 55-57 ms both). The hot path
  is unchanged (report.repos is read only by report and project show). `anfs tool check`: ok.

## The first direction report

`records/anfs-0zdh2-direction-2026-12-15.md`, `--since "2026-12-08 00:00 +08"`, the default
narrative: one run, one retry (the first draft had 1 finding), 0 findings left; `report check`
again: none. Read by hand: every milestone, no internals, each says what moved since 8 Dec. One
weakness the checks cannot see: it says secrets and machine-file work is "still on unmerged
branches", which is what secrets/02, secrets/03 and machines/01's plan statuses say ("branch ...
not merged"); those branches are no longer in stack, so the statuses are likely stale (BACKLOG).

