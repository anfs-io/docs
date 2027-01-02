---
type: item
id: anfs-j0ud
title: "chorus report: what is left"
kind: task
state: dropped
unit_id: mwuwe6que9
needs: person
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-24T02:43:10+08:00"
---

# chorus report: what is left

**chorus report: what is left** (anfs-8xxb-report.md, built 2026-12-15: stack 95f45f6, chorus
0.5.0; its log.md; the second round: chorus 0.6.0, below):
- **The daily timer waits for the person**: `chorus timer install` (18:00, tech and summary).
  Untested: Claude Code's login from a launchd agent (`claude -p` with no terminal); the first
  timed run's `~/.local/state/chorus/timer.log` will say.
  **Needs the person:** `chorus timer install`.
- **`ppm upgrade stack/chorus`** (or `ppm install stack/chorus`): ppm still records 0.2.2 and has
  not linked `~/.config/chorus/chorus.env` (the code runs through the package's links already).
  **Needs the person:** `ppm upgrade stack/chorus` (agents do not run ppm on the live machine).
- **direction's facts are too large for a week** (done) Done (chorus 0.6.0, records/anfs-8xxb-report.md
  "Second round"): trimmed to the milestones (600 KB → 40 KB for 2026-12-08 → 15 Dec).
- **Claims are checked mechanically only** (commits, versions, plans, internals): the first real
  summary overstated one cause ("failed on most Macs"). A judge pass (a second, cheap model run
  over facts and report) is the next step, if wanted.
- **What waits on the person is phrase-matched** (done) Done (chorus 0.6.0): the marker
  `**Needs the person:**` (the chorus skill, method.md), the phrases as a fallback.
- **Sources are this machine's governed repos and the docs** (done) Done (chorus 0.6.0): a
  project file's `report: {repos: [...]}`, read-only; project anfs reads cnfs and events.
  runtime is still not cloned here (a source `missing`).
- **Stale plan statuses mislead direction** (2026-12-15, the first direction report): secrets/02,
  secrets/03 and machines/01 say "branch ... not merged", but no such branch is left in stack;
  the report repeated it ("still on unmerged branches"). Bring those statuses up to date; a
  check that a status's "not merged" branch exists would catch it.
- **direction's unit matching takes plain words**: M8's "without prompts" names the prompts
  unit. Harmless (3 commits); a milestone's units could be listed in ../DELIVERABLE.md if it grows.
- **cli.sh has no nested groups** (`report timer install` dispatches `cmd_report_timer`), so the
  timer is `chorus timer`; when the workflow package exists it is that package's.
- **chorus's older multi-line command summaries lose their details** (done) Done (chorus
  0.6.0): a blank line after each first line; `help.bats` holds the rule.

## Log

### 2026-12-24

- state: draft → dropped (claude-code): obsolete: the reports are rsm's; its schedules run under anfsd (anfs-qn379) and the judge is anfs-esvxe's (anfs-ov2uo)
