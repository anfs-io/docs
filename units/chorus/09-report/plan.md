---
objective: chorus report writes what was done over a stated period, for three readers (the person, a project or product manager, the CEO), from facts gathered without AI, run by hand or daily
status: draft 2026-12-15 (asked by the person); spec = the samples in reports/ and DELIVERABLE.md; not tied to the chorus revision's order: it works on today's docs and git
---

# Plan 09: chorus report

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
   published as a shareable page. Daily by a user timer (launchd, systemd) until chorus's dispatch
   takes it over.

## Open

1. Sources: this machine's checkouts only, or also what other machines pushed (remotes, after
   `notes/multi-machine.md`)?
2. Which harness writes the narrative headless, and its budget.
3. The summary's cadence: daily, or weekly as `direction`?
4. DELIVERABLE.md's questions, before `direction` is built.
