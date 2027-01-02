# Audit: dispatch pipeline, report filed → installed (2026-10-24)

Sources: `~/.local/state/anfsd/runs/*/{run.json,out.log,verify.log}`, `~/.local/state/anfsd/approvals/01a16f9b…/`, `anfs events ls --all`, `anfs agents ls -a|show`, anfs-dev `spaces/space.yml` + `spaces/prompts/report-filed.md` (source checkout `~/.local/share/anfs/sources/anfs-dev`), runtime `go/internal/{supervise,land}`, core `packages/anfs/tests/all`, `docs/BACKLOG.md`, `docs/units/agents/**/*-log.md`. Times are UTC. Read-only; nothing changed.

## TL;DR

r-20261024-3 took 75m38s from filed to installed. The model worked about 2m10s of that (3%). The rest went to tests: the agent spent 18 min on a test file that hangs in the sandbox, and verify spent 20 min on the whole suite while another job was also running tests. Then came human and manual steps: 5.5 min to recover the failed verify by hand, 20 min waiting for approval, and 5.5 min for the install by hand.

The two non-bugs were cheap: r-1 took 2m17s and $0.90, r-2 took 56s and $0.31. A separate triage model would save little time on them. What costs time with non-bugs is what happens after the run: r-1's report stayed open 76 min until the coordinator closed it by hand.

The biggest wins are: (1) verify runs only the packages that changed, reruns failing files once, and takes a host-wide lock on test runs; (2) fix or skip the tests that hang in the sandbox (`agents.bats` 5/12/13 need `/bin/ps`); (3) a short per-package brief replaces "read AGENTS.md", which is 237 KB and every run printed whole; (4) a failed verify, a diverged branch and a "not a bug" verdict become inbox items instead of work for the coordinator; (5) auto-approval by risk, and installing anfsd without a by-hand step.

## 1. Timeline per run

| Run | Report | Filed | Queue wait | Agent (wall / model API) | Verify | Failed→approval req | Approval wait | Merge | Install | Closed | Filed→done |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 83110b1b | r-1 inbox silent (non-bug) | 19:37:53 | 6s | 2m17s / 112s, 25 tool calls, $0.90 | none (0 commits) | – | – | – | – | 20:56:14 by coordinator | 2m24s to verdict; 78m to close |
| 4dea18e3 | r-2 skill `--interval` (already fixed, stale installed copy) | 19:38:37 | 1m46s (behind r-1) | 56s / 46s, 8 calls, $0.31 | none | – | – | – | – | 19:41:49 by coordinator | 2m42s to verdict |
| 50c60644 | r-3 yq warnings (real bug) | 19:40:36 | 50s (behind r-2) | 23m38s / 130s, 35 calls, $0.98 | 19m58s (20:05:09–20:25:07), FAILED 6/834 | 5m33s (coordinator rebased and ran `anfs inbox request` by hand) | 19m58s (20:30:40→20:50:38) | 1s | 5m27s by hand (20:56:05) | 20:56:14 by coordinator | 75m38s |

Breakdown of r-3's 75.6 min: queue 1% · agent 31% (of which model 3%, tests and waiting 24%, tail after its final answer 5%) · verify 26% · manual recovery 7% · approval wait 26% · install by hand 7%.

r-1's verdict ("intended behaviour, a design call") was right: the coordinator then made a design change (`2a25193`, "inbox ls ends with the count on a terminal", 20:19). The report still waited about 76 min to be closed because a run that ends "completed, 0 commits" creates no follow-up for anyone.

r-2's verdict ("already fixed in 3b121f0; psm's installed copy of the skill is stale") was right. The agent could not run the tool itself: it called `./bin/anfs`, got exit 127, and relied on the report's log instead.

Before dispatch, for comparison: r-20261023-1 was filed 17:18 and closed 18:14 (56 min), handled by hand in a session.

## 2. Inside the transcripts

### r-3 (23m38s, 35 tool calls), phases by wall clock

| Phase | Calls | Wall | Share |
| --- | --- | --- | --- |
| Orientation: report, `cat AGENTS.md` (230 KB, output too large, saved to a file), searching for ROADMAP | #1–#6 | 24s | 2% |
| Locating code and reproducing (yq probe) | #7–#13 | 23s | 2% |
| Editing the test, the fix (one perl -pi) | #14–#19 | 32s | 2% |
| Running tests and waiting for them | #20–#34 | 17m53s | 76% |
| Commit | #35 | 15s | 1% |
| Tail: process waits on a background until-loop after the final answer | – | 4m02s | 17% |

The 18 min of tests: `packages/anfsd/tests/agents.bats` tests 5, 12 and 13 fail inside the dispatched run's sandbox (`/bin/ps: Operation not permitted`), and the file then hangs. The agent waited on it with an `until grep … ; do sleep 5; done` that hit the 600s Bash timeout (19:44:59→19:55:03, 10 min of nothing). It then spent about 4 min on a baseline run of HEAD to prove the failures were already there. In verify, which runs outside the sandbox, the same `agents.bats` passed (15 ok, 114s).

Model API time was 130s of 1418s. Everything else was spent waiting on tools.

The run record's `summary` is the agent's last message (an answer to a background-task notification: "The background job that was just stopped…"), not its real summary with the cause. `anfs agents show` therefore shows a person the wrong text.

### r-1 (2m17s, 25 calls)

5 calls on orientation (two of them printed the whole of AGENTS.md, 230 KB each), 7 on finding where `anfs inbox` lives (it is `core/anfsd/.../anfs-inbox`, not `core/anfs` as filed), 2 on reproducing, 10 on tracing (`bash -x`), 1 on wrap-up. About 30% went to orientation and locating code. It read 1.18M cached input tokens, much of it the AGENTS.md dump carried in context.

### r-2 (56s, 8 calls)

5 calls on orientation and locating, 3 on checking. 2 errors: `./bin/anfs` (exit 127) and `diff <(…)` (`/dev/fd` not permitted).

### Mistakes that recur (all three runs)

| Mistake | Where | Cost |
| --- | --- | --- |
| `cat` of the whole core AGENTS.md (237 KB, about 60K tokens, 40 sections; only psm has a package AGENTS.md) | r-1 #1, #2; r-2 #2; r-3 #1 | Output too large, re-read with grep/sed; inflated context for every later turn |
| Searching for "docs' ROADMAP" (`find … -name ROADMAP.md`) | r-1 #3–#5, r-2 #4–#5, r-3 #4–#6 | 2–3 calls each; the path is `~/spaces/anfs-dev/docs/ROADMAP.md` |
| zsh `nomatch` on globs (`packages/*/bin`, `--include=*`, `lib/psm/*.sh`) | r-1 #6, #8; r-2 #7 | Failed calls |
| `mktemp -d` outside the job's TMPDIR (denied by the sandbox) | r-1 #13 | 1 retry |
| `./bin/anfs` (does not exist; the tool is `packages/anfs/home/.local/bin/anfs`, or `anfs` through `anfs work run`) | r-2 #6 | Reproduction skipped |
| `<(…)` process substitution (`/dev/fd` denied) | r-2 #7 | 1 retry |
| `timeout` not on PATH inside `anfs work run` | r-3 #24 | 1 retry |
| `sleep 90` blocked by the harness | r-3 #29 | 1 retry |
| Unbounded until-loop polling a hung test | r-3 #22, #27, #30, #31 | About 10 min, plus the 4 min tail |
| The report's package is wrong (`core/anfs` for code in `core/anfsd`) | r-1 | About 25s of locating |

### Context that, given up front, would have cut this

- A per-package brief (a few KB, generated from `packages/<p>/{package.yml,home/.local/bin,tests}`). Command → file: `anfs inbox|agents|bus` → `packages/anfsd/home/.local/bin/anfs-{inbox,agents,bus}`. Its tests: `packages/anfsd/tests/{inbox,agents,bus,anfsd}.bats`. The exact command: `anfs work run <job> core -- bats packages/anfsd/tests/<f>.bats </dev/null`. The section of AGENTS.md to read (line range), instead of all of it.
- Known failures in the sandbox: `agents.bats` 5, 12 and 13 need `/bin/ps`. Skip them, or run with `-f` so they are not run.
- Shell and sandbox facts: zsh with nomatch (quote globs, or `setopt nonomatch`); `mktemp -d "$TMPDIR/x.XXXXXX"`; no `/dev/fd`; no `timeout`; no `./bin/anfs`; run long commands with `run_in_background` and wait for the notification, never an until-loop; kill background tasks before the final answer.
- The absolute path of ROADMAP, and a ready-to-use isolated-env wrapper (the 06c log's `<iso>`: `env -i`, fresh HOME/XDG/TMPDIR), so the agent does not rewrite one each run (r-1 wrote two repro scripts).
- Known non-bugs and "already fixed" checks: is `git log -S'<symptom>'` already on main, and is the installed copy (psm skills, ppm packages) older than the source? r-2's whole answer was exactly that.

## 3. Pipeline friction

1. **Verify runs the whole repo's suite.** The core rule's `verify: [... packages/anfs/tests/all]` runs 60 files. Alone, that takes 123–136s (six coordinator logs: 811–847 passed, 58–60 files). At 20:05 it took 1194s (9× slower) because a coordinator sub-agent ran the full suite at the same time (BACKLOG "verify: under load"). The 6 failures were all timing tests (`registry.bats` "tab press under 100 ms": 568 ms; `iso.bats` the same; `listen.bats` CPU and window; `report.bats` wait/merge-base). The change touched none of these files. `all` already accepts tool arguments (`all anfsd` runs 4 files), and the stack rule already verifies only the reported package's suite.
2. **No retry and no host-wide test lock.** One timing failure fails the run. Nothing stops a verify and a sub-agent's `tests/all` (or two verifies) from sharing 8 CPUs each.
3. **A failed verify does not reach the inbox.** `anfs-inbox` `_ib_unhandled` keeps only `rejected/*`, held `submitted`, and dismissed `canceled`; `failed/verify` falls to `*) continue`. Only a live coordinator, woken by `run.failed`, recovers it. That took 5m33s by hand: a rebase, then `anfs inbox request` with policy "person (a request)". It also asked for the merge only; the install was done by hand.
4. **A stale base means a manual rebase.** The job was made at `0eb40c8`; main moved to `f98e452` (agents/06c and statusline merged 19:43–19:56) while r-3 ran. Merge is `--ff-only`, and `land/perform.go` expires a diverged branch ("no fast-forward"). Nothing rebases automatically. The merged head `6d5753b` (rebased) was never verified; verify ran `fb6be95`.
5. **Concurrency.** `maintainer: concurrency 1`, `ANFSD_MAX_RUNS` 2. Verify runs inside `execute` (`supervise.go:787` → `complete` → `verify`, before the deferred `release`), so a 20-min verify holds the only maintainer slot. Today's queue waits were small (6s, 106s, 50s), but r-2 waited longer than it ran, and any report filed during r-3 would have waited up to 44 min.
6. **The agent process does not end at `result`.** `claude -p` stayed alive 4 min after its final answer, waiting on a background until-loop. anfsd waits for the process to exit. The run record also took the last message as its summary.
7. **Approval latency.** 19m58s for a 5-file, 32/-29-line change that an agent had already tested. Policy is per step only (`person|auto`), so there is no way to say "auto-merge when verify passed and the diff is tests or docs only". The BACKLOG notes that OS notifications never showed up (osascript suppressed; the person often works from a remote Mac).
8. **Installing anfsd is by hand.** `by_hand: ppm install core/anfsd -y (it restarts anfsd under anfsd: by hand)`. That took 5m27s after the merge. The coordinator ran installs 4 times today (19:49, 19:58, 20:56, 21:22).
9. **Triage and closing.** Non-bugs end as `completed`, 0 commits, with nothing for the person to act on. The coordinator closed r-2 (30s later) and r-1 (76 min later) by hand. A dispatched run cannot close a report (`anfs report close` is denied).
10. **Smaller issues.**
    - `out.log` begins with "Permission mode forced to default — CLAUDE_CODE_SUBPROCESS_ENV_SCRUB is set" even though argv passes `dontAsk`. It is harmless today because Bash is allowed, but it is a surprise waiting to happen.
    - A test event leaked onto the real bus: `2026-10-23T17:46:15Z report.filed r-1 abcde23456 shell:t as maint`.

## 4. Recommendations

| # | Change | Expected saving | Cost |
| --- | --- | --- | --- |
| 1 | **Targeted verify.** Verify the packages touched (`git diff --name-only base..head` → `packages/<p>` → `tests/all <p...>`); the full suite at push, nightly, or by the coordinator at the end of a plan. | r-3: about 20 min → about 1–3 min (4 anfsd files; agents.bats is 114s under load, less alone). About 15–18 min per fix. | A small wrapper script and a one-line change to the rule in `space.yml`. |
| 2 | **Retry failing files once, serially, in verify** (`all --retry-failed`, `-j1`), and tag the timing tests (`# bats test_tags=timing`) so verify skips them or retries them. | Would have turned r-3's failure into a pass. Saves the 5.5 min of manual recovery and the coordinator's attention; about 1–2 min added when it happens. | About 20 lines in `tests/all`, plus tags on about 6 tests. |
| 3 | **A host-wide lock for test runs** (`flock "$XDG_RUNTIME_DIR/anfs-tests.lock"` in `tests/all`), or set `-j` from the load average. | Prevents the 9× slowdown (129s → 1194s). | About 5 lines. Serializes concurrent full suites (fine: each takes about 2 min). |
| 4 | **Make the anfsd tests work in the sandbox.** Skip `agents.bats` 5/12/13 when `ps` is denied, or allow `/bin/ps` in the run's sandbox profile, and set `BATS_TEST_TIMEOUT` (for example 60s) so a file cannot hang. | r-3: about 14 of the 18 test minutes (the 10-min hang and the 4-min baseline). | Small: a `ps` probe in the helper, one env var. |
| 5 | **Per-package agent brief in the prompt** (generated: command → file, tests, the exact test command, the AGENTS.md line range, ROADMAP path, the shell and sandbox facts from §2, known sandbox failures). Drop "Read the AGENTS.md of each repo". | 20–40s and 5–10 calls per run. About half the cached input tokens (r-1: 1.18M). Avoids silent gaps like r-2's skipped reproduction. | About 1 hour for a generator script (`anfs work brief <job> <package>`), plus a change to the prompt. |
| 6 | **Agent hygiene in the prompt:** background long commands and wait for the notification; no until-loops; kill background tasks before the final answer. anfsd ends the run at the stream's `result` event, plus a 10s grace, and keeps the longest or first result as the summary. | The 4 min tail on r-3, the 10 min stuck loop, and the right summary in `anfs agents show`. | Prompt: minutes. Supervisor: a watch on the stream's `result`, about 30 lines in Go. |
| 7 | **A failed verify becomes an inbox item** (`failed/verify` in `_ib_unhandled`), with the verify tail and actions: retry verify, request the merge anyway, redispatch. | 5.5 min of coordinator work. Makes the pipeline work with no coordinator live. | Small: anfs-inbox and a `retry-verify` verb in anfsd. |
| 8 | **Auto-rebase at request time and before the merge, then a targeted re-verify.** When main moved and the rebase is clean, rebase the job branch, re-verify, and update the approved head; a conflict stays a person's item. | Manual rebases while the coordinator is merging plans in parallel (as today). Closes the "merged head never verified" gap. | Medium: about 80 lines in `land`, plus tests. |
| 9 | **Verdicts as inbox items, not just completed runs.** The prompt asks for a last line `verdict: fixed / not-a-bug / already-fixed / needs-decision / dup-of r-X`; anfsd turns not-a-bug or already-fixed into a "close r-X?" approval (or closes it under `close: auto`), and needs-decision into a person item. | r-1: 76 min open → closed at the answer. The coordinator stops chasing. | Small: parse one line from the summary, plus one approval kind. |
| 10 | **A cheap triage pass before the full run (optional).** Haiku or Sonnet with a $0.25 / 2-min budget and read-only tools: dup, already fixed (`git log -S`, installed copy vs source), works as designed. Only "likely bug" gets the Opus run. | Small for today's non-bugs (2m17s and 56s, $1.21 in total). Worth it only once concurrency or volume is the limit; #9 gets most of the value for free. | Medium: a second rule and a chain to the fix rule. |
| 11 | **Release the maintainer slot during verify** (run verify on its own semaphore, under the test lock), and raise maintainer concurrency to 2 once #3 exists. | Up to 20 min less queue wait for a report filed behind a verify. Parallel fixes. | Small in `supervise` (move `complete` after `release`, or a separate verify pool). |
| 12 | **Conditional auto-approval** (`approvals: {merge: {auto_if: [verify_passed, paths: "packages/*/tests/**|*.md", max_lines: 50]}}`). At least auto for docs-only or tests-only, and for "verify passed, one package, a test added". A push notification that reaches the remote Mac (ntfy or Pushover through `ANFSD_NOTIFY_CMD`) for the rest. | r-3: the 20 min approval wait for a risk class the person may choose to auto-approve. Elsewhere, latency limited by the notification. | Medium: policy grammar plus a check in `land`; acceptance at a terminal as today. Notification: config only. |
| 13 | **Install anfsd without a by-hand step:** anfsd performs `ppm install core/anfsd` as a detached step that survives its own restart (launchd/systemd re-exec, or the install writes a "restart pending" marker that anfsd applies on its own), and batches installs in a window. | 5.5 min per anfsd fix. Today's 4 manual installs. | Medium; needs care (anfsd restarting itself). |
| 14 | **Model and effort per rule.** Leave Opus for fixes; Sonnet or low effort for triage. | Model API time was 112s / 46s / 130s. Not the bottleneck. At most about 1 min per run. | A field on the rule (`model:`, `effort:` → claude argv). |

Projection for an r-3-class fix with #1–#8 (person approval kept): queue 0 · agent about 3–5 min · targeted verify about 1–3 min · auto-rebase seconds · approval = the person's latency · install about 1 min. That is about 8–10 min plus approval, against 75.6 min. With #12 for low-risk diffs: about 10 min end to end.

Order to do them: #4, #6 (prompt part), #5 brief → #1, #2, #3 → #7, #9 → #8, #11 → #12, #13. The first group is prompt and test changes only and takes the agent's own time from about 24 min to about 4 min.
