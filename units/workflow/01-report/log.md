---
plan: workflow/01-report
date: 2026-12-15
status: done
summary: chorus report (tech, summary, direction), report facts, report check, report list, chorus timer; stack 95f45f6, chorus 0.5.0; the first real tech and summary reports
---

# Log: workflow/01-report

**Built** in stack/chorus (stack `95f45f6`, chorus 0.4.1 → 0.5.0), on branch `report` in
`~/work/report/stack`, rebased on main (unchanged) and merged `--ff-only`; nothing pushed. The
settled open points are in plan.md ("Settled"); the package's README ("Reports") is the reference.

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
  -p`: `reports/2026-12-15T1502-tech.md` and `reports/2026-12-15T1502-summary.md`, both **0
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
