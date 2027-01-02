---
plan: agents/04-inbox (feedback after the first real approval)
job: inbox-feedback
created_at: "2026-10-24T14:00:00+08:00"
---

# Log: inbox feedback, the outcome of an answer and the coordinator's wake

## What happened

The person ran `anfs inbox approve <id>` for a merge; anfsd fast-forwarded at once, but the CLI printed only `<id>: approve, anfsd told`, so the person saw no work done and had to ask whether it merged.

The space's coordinator was never woken: the approval came from `anfs inbox request` (host scope, no run), so its `approval.*` events were in the host's log, which no space's listener reads; and the default wake set had no type that says what came of an answer (`approval.done`/`.failed`), so even a space-scoped request would have woken it only for `approval.requested`.

## What was built

### 1. `anfs inbox approve` and `refuse` report the outcome

**runtime** (`internal/land`, `cmd/anfsd`):

- The approval record (`approval.json`, written atomically as before: temp file and rename) gains what its answer led to: `closed` (the report close's outcome: `closed r-1`, or what failed), `next_id` (the approval requested after it, the run's next step), `skipped` (the run's steps skipped after it, with why), `settled` (the time anfsd finished acting on the answer).
- `settled` is saved last: after the step is performed and the next step requested or the run ended (done), or after the run's end is recorded (failed, refused, expired). A `--through` chain settles the first approval after its later steps. The result string in `approval.done` is unchanged.
- `anfsd inbox answer ... --wait SECONDS`: when anfsd runs (its pid file names a live process), after SIGUSR1 it reads the record every 200 ms until `settled`, then prints per step what happened, following `next_id`:
  - `merged core f98e452..6d5753b (fast-forward)` per repo; `installed core/pcm` per package; `pushed core main (abc1234)`; `policy of anfs-dev in force: ...`
  - `closed r-1` (or the close's failure); `by hand: ppm install core/anfsd -y (it restarts anfsd under anfsd: by hand)` per by-hand line; `install: skipped (the merge changes no installed package)`
  - `<step> failed: <detail>` and `log: <approvals>/<id>/step.log`; `<step> expired (<reason>): <detail>`; `refused <step> <id8>: <reason>`
  - `next: install core/pcm waits for you: anfs inbox show <id8>; anfs inbox approve <id8>` (with `(at a terminal, the id typed back)` for a push or a policy)
  - the run's end: `run <id8> completed (landed merge,install)`, `run <id8> failed`, `run <id8> canceled`
- Exit 1 when a step failed or expired (or the run ended failed); 0 otherwise.
- Past the wait: `still running after 60s: <step> <id8> (anfs inbox show <id8>; anfs bus logs anfsd; its log: .../step.log)`, exit 0.
- A progress line (`anfs inbox: anfsd is on merge 1234abcd (3s)`) on stderr only when stderr is a terminal, cleared before the result. `-y` and piped output: the same lines, no progress. `--json`: `{"id","answer","status":"settled|running","failed","lines"}`.
- anfsd not running, or `--wait 0`: as before (`recorded: anfsd is not running, it acts on it at its start`).

**core** (`packages/anfsd/home/.local/bin/anfs-inbox`): `approve` and `refuse` pass `--wait 60` (`--wait S`, 0 does not wait; a non-number is 64); what anfsd prints and its exit pass through. `dismiss` does not wait. Help, AGENTS.md, the package README.

### 2. The coordinator wakes on approval outcomes

**core**:

- `ANFS_LEASE_WAKE` (lease.sh: the default when a space's `coordinator:` names no `wake`) gains `approval.done`, `approval.failed`, `approval.expired`, `approval.refused`. wsm's help, the hook's brief, AGENTS.md.
- `wsm listen`'s batch shows an approval line as its step and outcome: `merge: core=f98e452..6d5753b [job fix-1]`, `install (install): ppm install core/pcm -y: boom`, `merge (moved): ...` (it read `what`/`title`, which approval events never carry).
- `anfs inbox request` asked at or below a space's directory passes that space to anfsd (`--space <id> --space-path <path>`), so the request and every `approval.*` event after it are in the space's log; elsewhere it is the host's, as before.

**runtime**: `anfsd inbox request ... --space ID [--space-path P]` records the request in that space (`space`, `space_id`; its events' scope and `spacepath`); the id is checked (`cloudevent.ValidSpaceID`). A request is still always the person's.

**docs**: plan 06's documented default wake set and its open question 6's answer; plan 04's `approve` and `request` rows.

No new event type: the four are 04a's.

### The verify-failure check (`run.failed reason=verify` in `anfs inbox`)

Checked: it does not show. `anfs inbox` lists approvals and unhandled dispatch work only: `_ib_unhandled` takes a rule's newest record per event when it is `rejected` (stale, loop, queue, rate) or `submitted` and held; anfsd's dismissal accepts only those states (`land.dismissals`, `anfsd inbox answer ... dismiss`). Plan 04's section 3a says so on purpose ("Not here: a run that failed ... Both can be added when roles bring notices"), and its open question 5 was decided that way. So it is not within 04a's design and was not added; see open question 1.

## Decisions

1. **The outcome is read from the record, not from logs or events**: `settled` is the one field the CLI waits for, written last, so a reader never sees a done merge whose next step is not yet requested. The facts it prints are fields already in the record (`repos[].result`, `packages`, `by_hand`, `reason`, `detail`) plus the four new ones.
2. **The wait lives in `anfsd inbox answer`** (Go, which owns the record's types), not in the bash: the bash passes `--wait 60`, the binary prints. One place to keep in step with the record.
3. **Timeout exits 0**: the step has not failed; the line says it is still running and how to check. A script that must know polls `anfs inbox show`.
4. **Expired counts as failed for the exit** (nothing landed); refused does not (the person chose it).
5. **The wake set: done, failed, expired, refused; not given.** `approval.given` is always followed by done, failed or expired within the step (the news), so it would only add a line, or a second wake when a step outlasts the 5 s window (`ppm install`). Refused stays: for a request (no run) nothing else says it was refused; for a run, `run.canceled` says it too. For a run-based step, `approval.failed` and `run.failed` (already in the set) arrive in the same window: one batch, two lines, accepted as the price of covering requests, which have no `run.*`. When a merge is done and install follows, `approval.done` and `approval.requested` arrive together: the coordinator can say "merged X, install waits".
6. **A request takes the space at `.`** (the space the session asking is in), not the job's: a job has no space (04a decision 8), and the asker's space is where the coordinator that wants to hear the outcome is. A request made outside any space stays `host`, which no coordinator listens to: accepted.
7. **The holder's own events never wake it** (06a): an answer given with `-y` by the coordinator session is not echoed back, but `approval.done` (actor `anfsd`) is, so it hears the result even if it stopped waiting.

## Commits (branch inbox-feedback, not pushed)

| Repo | Commit | What |
| --- | --- | --- |
| runtime | `a62c8d8` | the record's `closed`, `next_id`, `skipped`, `settled`; `anfsd inbox answer --wait`; tests; README, AGENTS.md |
| runtime | `b3d92bb` | `anfsd inbox request --space ID [--space-path P]`; tests; README, usage |
| core | `3476efd` | `anfs inbox approve|refuse --wait` (60 s default); inbox.bats; help, AGENTS.md, README |
| core | `6e94922` | the default wake set, listen's approval lines, the brief; `anfs inbox request` from a space; listen.bats, inbox.bats; AGENTS.md |
| docs | (this) | plan 06's default wake set, plan 04's rows, this log |

**Versions**: anfs 0.2.19, wsm 0.1.13 and core/anfsd 0.3.3 were already bumped in this unpushed series; the pre-commit hook said so and did not bump again. runtime has no version in the tree (a release tag).

## Tests

All under `anfs work run inbox-feedback <repo> -- ... </dev/null`.

- **runtime** (`go test ./...`, gofmt and vet clean): all packages pass. New or changed: land (`TestMergeThenInstall`: `next_id`, `settled`, the merge's `repos[].result`, the install's `closed`; `TestAutoAndSkippedInstall`: `skipped`, `closed`; `TestRefused`: settled; `TestRequestManual`: a request from a space, its events' scope and `spacepath`), cmd/anfsd (`TestInboxAnswerWait`: a stand-in anfsd ignoring SIGUSR1 and the records written as anfsd would: merged then next with its id and the by-hand line; an install failing (exit 1, the log, the run's end) in `--json`; still running past `--wait 1`; refused and the run canceled; anfsd down: no wait. `TestInboxRequest`: a bad `--space` is 64; the request's events in the space's log).
- **core**: `inbox.bats` 8 (the `--wait 60` argv on every answer, `--wait 0`, a bad value, the outcome and exit passed through, a request from below a space's directory passes its id and path, one outside passes none); `listen.bats` (new: the four types wake, `approval.given` does not, each line's step and outcome); `claude-settings.bats`, `claude-hook.bats`, `lease.bats` unchanged and passing (the five touched files together: 70 passing); `packages/anfs/tests/all` once at the end: **848 passed, 0 failed**, 60 files (pmm and pcm off), 135 s.
- No real anfsd, bus, ppm, harness or notification; no merge outside temp repositories.

## By hand, after merge (no migration code)

1. Fast-forward `main` to `inbox-feedback` in runtime, core and docs.
2. Rebuild anfsd from source (`cd ~/spaces/anfs-dev/runtime/go && go build -o ~/.local/share/anfsd/dev/anfsd ./cmd/anfsd`, as 04a's step 2) and `anfs bus restart anfsd`: the lander writes the new fields from then on; records answered before carry no `settled`, so `--wait` on them is never needed (they are not waiting).
3. `anfs src update core`, then `ppm install core/anfs core/wsm core/anfsd` (lease.sh's wake set, wsm listen, the hook's brief, anfs-inbox). The versions did not change in this series (0.2.19, 0.1.13, 0.3.3): if ppm says they are current, reinstall with its force flag.
4. The running coordinator session's listener keeps the old wake set until it re-arms (its next turn's Stop hook starts a new `wsm listen`, which reads lease.sh again): nothing to do, or end and restart the session.
5. Next time: `anfs inbox request merge --job <job>` from `~/spaces/anfs-dev` (not from the job's directory, which is in no space), then `anfs inbox approve <id>` prints `merged ...` and the coordinator wakes with `approval.done`.

## Open questions

1. **A run whose verify fails is not in `anfs inbox`.** It is in `anfs agents ls` (`failed (verify)`) and wakes the coordinator (`run.failed`), but the person has no inbox item to redispatch or dismiss. Plan 04 section 3a excludes failed runs until roles bring notices, so it was not added here. **Recommendation:** add it as a small follow-up if the person wants it: `_ib_unhandled` takes `failed/verify` as STEP `dispatch` (WHAT `report.filed r-… for fix-core-report (verify: exit 3: ...)`), `show` tails `verify.log`, `dismiss` accepts `failed` with `reason=verify` in both checks, `redispatch` uses `--again`; one plan line changes (3a's "Not here").
2. **`anfs inbox request` from a job's own directory** (`~/work/<job>/core`) is in no space and stays host-scoped. **Recommendation:** accept; sessions ask from their space's root. The alternative is `--space SPEC` on `anfs inbox request`.
3. **A run-based failure wakes with two lines** (`approval.failed` and `run.failed`). **Recommendation:** accept (one batch); revisit if the coordinator's batches read as noisy.
