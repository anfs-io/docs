# Log: outcomes (every run's outcome is handled, and the person is not the bottleneck)

2026-10-24. Job `outcomes`, plan [outcomes.md](anfs-dxxz-every-run-s-outcome-is-handled-and-the.md) (dev-speed decision 5); repos runtime, core, anfs-dev, docs; branch `outcomes`, not pushed.

## What was built

- **The verdict** (runtime `internal/supervise/verdict.go`): the last `VERDICT: fixed | already-fixed | not-a-bug | needs-decision` line of the run's final answer (markdown around it allowed; the reason after `:`/`-`/`—`, or the next non-empty line) into the record's `verdict` and `verdict_reason`. No line: `fixed` with commits, `needs-decision` without. A `land:` rule's footer now asks for the line too, and anfs-dev's `prompts/report-filed.md` spells out the four (and, per the person's addition, asks for every test run with its time and `tests/all`'s last line verbatim).
- **The table** (runtime `internal/supervise/outcome.go`), for a run of a rule with `land:` whose harness exited 0:
  - fixed with commits: `verify:`, then the approvals, as before.
  - verify failed the first time: `run.failed reason=verify`, then one redispatch by anfsd (`redispatch_by: anfsd`, through the dispatcher's new `RedispatchNow`, `again`), the check's last 40 lines in the new run's prompt; the new run continues in the job (a redispatched run inherits `job_made` from the rule's last run of the event, so `anfs work new` is not refused). The record: `outcome: redispatched`, `next` the new run.
  - verify failed again: the rule had its automatic redispatch for that event (any record of it by `anfsd`): `outcome: inbox`. Never a second, so no loop.
  - already-fixed, not-a-bug (no commits): the lander's `CloseReport`: `anfs report close <id> --reason "<verdict>: <reason>"` as anfsd (its environment, events on), with `--commit <full sha> --source <source>` when the reason names a commit on the main of a source among the job's repos. `outcome: closed`.
  - needs-decision, a close that failed, a commit named that is not on a source's main, a verdict the commits contradict (commits and not fixed; fixed and none), no verdict and no commits: completed, `outcome: inbox` with `outcome_detail` the why.
  - Every outcome emits the notice `run.resolved` (data `rule`, `outcome`, `verdict`, `reason`, `report`, `next`, `detail`); `run.completed` carries `verdict`, `verdict_reason`, `outcome`.
- **The inbox**: `Record.Unhandled` is the one test (anfsd's dismissal, `anfsd inbox answer ... dismiss`, `summary.json`); core's `_ib_unhandled` mirrors it. An outcome item is STEP `dispatch`, WHAT `report.filed r-7 for fix-core-report (verify failed again: exit 3: ...)`, status `failed` or `decide`; `show` has the verdict, summary and `verify.log`'s tail; `redispatch --note TEXT` (`--again`, the same job) and `dismiss` work on it.
- **`--note`**: `anfs agents redispatch --note` writes the request's `note`; the dispatcher appends `Redispatched by <by>, with a note: <note>` to the prompt. `anfs inbox redispatch --note` passes it.
- **Reports**: `anfs report close <id> --reason T` with no commit closes with no fix (`Status: closed: <reason> (<date>)`; GitHub: a `Closed: <reason>` comment and `gh issue close --reason "not planned"`); `status` says `closed` (exit 1) and `wait` returns 1 at once. A reason after a commit: `Status: fixed in <src> <sha>: <reason> (<date>)`. `anfs report reopen <id> [--reason]`: `Status: open`, `report.reopened` (rendered like a close; GitHub: `gh issue reopen` and a comment). A dispatched agent may not run `anfs report reopen` (harness `Denied`, as close).
- **Notices**: `run.resolved` is in `ANFS_LEASE_WAKE` (the coordinator wakes on it), `ANFS_EVENT_TYPES` (with `report.reopened`), and notify's default (`notify:` unset: `approval.requested`, `run.resolved`): `anfs-dev: r-1 closed (not-a-bug)`, `r-1 redispatched (verify failed)`, `r-1 waits on you (verify failed)` (the message `anfs inbox` for the inbox ones). `wsm listen` shows `rule fix-core-report: closed r-1 (not-a-bug): closed r-1`.
- **Docs**: plan 04 section 3a's "Not here" and decision 5, its `redispatch` row; core AGENTS.md (Dispatch: the outcomes table; the inbox; events; leases; `anfs report`); runtime README and AGENTS.md; COMMANDS.md.

## Decisions

1. **Commits decide the path when the verdict disagrees**: commits with a verdict other than fixed, or fixed with none, go to the inbox (the person decides), never closed or landed on the agent's word alone.
2. **A named commit must be on a job source's main** for already-fixed to close with it; one that is not is the person's (inbox), not a close without the commit.
3. **"Counted on the report" is per rule and event**: the records of the event are the count (a record whose `redispatch_by` is `anfsd`); a person's redispatch after that still gets no automatic one.
4. **The verdict applies to rules with `land:` only** (the ones whose runs anfsd lands); a rule without `land:` completes as before.
5. **One notice type for every outcome**, `run.resolved` with `outcome`, the inbox ones included, so the notify sink pops what waits in the inbox and the coordinator has one type to read. The plan's "a notice is not an inbox item" holds: the item is the run record, the event only says it.
6. **An interrupted verify** (anfsd stopped during it) goes to the inbox at once, not to the automatic redispatch (at start the rules are not loaded yet).
7. **A redispatched run inherits its job** when the rule's last run of the event made it: needed for the automatic redispatch (the agent continues on its commits) and right for the person's redispatch of an outcome item.

## Commits (branch outcomes, not pushed)

| Repo | Commit | What |
| --- | --- | --- |
| runtime | `08c1eca` | a redispatch request's `note`; `RedispatchNow` |
| runtime | `12d4b34` | `run.resolved` in notify's default; its text |
| runtime | `1be82d5` | the verdict, the outcomes, `CloseReport`, `Record.Unhandled`, the footer; tests; README, AGENTS.md |
| runtime | `0a7ed7e` | `anfs report reopen` denied to runs; golden files |
| runtime | `803763a`, `028924a` | the outcome test: the footer's verdict line; atomic count |
| core | `a018bf3` | `anfs report close --reason`, `reopen`; report.bats |
| core | `0ff8602` | `anfs inbox` outcome items, `redispatch --note`; `anfs agents redispatch --note`; wake set, event types; `wsm listen`; AGENTS.md; inbox.bats, agents.bats, listen.bats |
| anfs-dev | `82f34e8` | the prompt: the verdict line, the test runs' last lines |
| anfs-dev | `15f9422` | space.bats: the prompt says so |
| docs | (this) | plan 04's 3a and decision 5, COMMANDS.md, this log |

Versions bump at push time (pre-push hook): none by hand.

## Tests

All under `anfs work run outcomes <repo> -- ... </dev/null`.

- **runtime** (`go test ./...`, and `-race` once: all pass; gofmt and vet clean). New: supervise `TestParseVerdict` (the line, markdown, the reason on the next line, the last wins, `CommitOf`); land `TestOutcomeFixedLands` (the verdict on the record, no notice, the footer's line), `TestOutcomeVerifyFailsTwice` (one redispatch, the tail in the prompt, the job reused with both runs' commits, the second failure in the inbox, dismissed), `TestOutcomeClosed` (already-fixed with a commit on main: `--commit/--source`, as anfsd; not-a-bug; a commit not on main: inbox; a failing close: inbox), `TestOutcomeInbox` (needs-decision, no verdict, fixed with no commits, not-a-bug with commits); dispatch `TestRedispatchNow` (the note in the prompt, refused while a run is unended); notify `TestResolvedText`; changed: cmd/anfsd (`TestRunDispatches`: `run.resolved` on the bus; dismiss takes outcome items), summary, space and notify defaults. The fake harness's answer is set per test (`$FAKE_CTL/result-line`).
- **core**: report.bats (40: close `--reason`, reopen, GitHub's `Closed:` and not planned), inbox.bats and agents.bats (24 together: outcome items, `--note`), listen.bats (17: `run.resolved` lines), events/lease/claude-settings/claude-hook unchanged and passing. `packages/anfs/tests/all` once at the end: `859 passed, 0 failed, 61 files (pmm and pcm off), 8 at a time, 102s`.
- **anfs-dev**: space.bats 5 (the prompt's verdict and test-run lines).
- No real anfsd, bus, harness, podman or notifier; no report closed outside temp state.

## By hand, after merge (no migration code)

1. Fast-forward `main` to `outcomes` in runtime, core, anfs-dev and docs.
2. Rebuild anfsd: `cd ~/spaces/anfs-dev/runtime/go && go build -o ~/.local/share/anfsd/dev/anfsd ./cmd/anfsd`, then `anfs bus restart anfsd`. Records written before have no `verdict` or `outcome`: an old `failed (verify)` stays out of the inbox (redispatch it with `anfs agents redispatch <event> fix-core-report --again` if wanted).
3. `anfs src update core`, then `ppm install core/anfs core/wsm core/anfsd` (report.sh, events.sh, lease.sh, wsm listen, anfs-inbox, anfs-agents); reinstall with ppm's force flag if it says they are current.
4. A space with an explicit `notify:` list gets `run.resolved` only if it adds it; anfs-dev has none, so it gets the default.
5. The running coordinator's listener takes the new wake set when it re-arms (its next turn).

## Leftovers

- anfs-io/events (not in this job): register `run.resolved` (data above) and `report.reopened` (data `reason`) in REGISTRY.md, and re-vendor into runtime's `cloudevent/testdata/spec`.
- A run that failed otherwise (exit, timeout, orphaned) still only has its `run.failed` and `retries:`; not in the inbox (plan 3a's narrowed "Not here").
- The ui's inbox (04b) shows outcome items as unhandled work by the same records; a "note" field on its redispatch is not built.
- The verify tail in the prompt is 40 lines; a suite that prints its failures earlier (bats) may need more. Tune after a real run.
