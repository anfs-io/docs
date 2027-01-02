---
type: document
kind: note
id: roi3zadogj
name: dev-speed
title: "What will make development go faster"
created_at: "2026-12-15T19:55:45+08:00"
---

# What will make development go faster

2026-10-24, for the person: "what will make development go faster", and the time from a ticket filed to it being implemented. Three read-only audits ran in parallel; their full findings, with file:line evidence and measurements, are in [dev-speed/tests.md](roi3zadogj-dev-speed/tests.md), [dev-speed/pipeline.md](roi3zadogj-dev-speed/pipeline.md) and [dev-speed/code.md](roi3zadogj-dev-speed/code.md). This page is the synthesis and a proposed order of work.

## The short version

- **The suite is fast; we run it slowly.** Core's full suite takes about 2 minutes in a normal shell. Under anfsd it took 20. anfsd's launchd service is `ProcessType=Background` (`core/packages/anfs/home/.local/lib/anfs/service.sh:77`), and everything it starts inherits that: `verify:`, bats, git, yq all run on the efficiency cores with throttled I/O. Reproduced with `taskpolicy -b`: 134 s became 18 min 42 s, and 6 timing tests failed. This one line explains today's failed verify for r-20261024-3.
- **The model is a small part of the time.** r-20261024-3 took 75 min from report to install; the model worked about 2 min of it (3%). The rest was a test file hanging in the sandbox (18 min), verify (20 min), my by-hand rebase and request (5.5 min), waiting for the person's approval (20 min) and the by-hand anfsd install (5.5 min).
- **Agents read too much before they start.** Core's AGENTS.md is 2790 lines (238 KB, about 60k tokens) and roughly doubles each week; `CLAUDE.md` imports it into every session, and the dispatch prompt asks agents to read it in full. Every run so far printed it whole at least once.
- **Your observation is right, and cheap to act on.** The runner already takes a package (`tests/all <pkg>`); the libraries' `source` lines give a dependency map, so selecting tests from `git diff` is a small script. Expected: a ppm-only change ~20 s, anfsd ~15 s, wsm ~35–45 s.

Projected for an r-3-sized fix once phases 1 and 2 are done: about 8–10 minutes plus the person's approval, against 75 today.

## Where the time went: r-20261024-3

| Stage | Time | Why |
| --- | --- | --- |
| Queue | 50 s | One run at a time; r-2 ahead |
| Agent | 23 m 38 s | `agents.bats` 12 and 13 fail under any run (its setup keeps `ANFS_RUN`, which `anfs-agents redispatch` refuses), test 5 races; the file hung; the agent polled for 10 min, then spent 4 min proving the failures were on HEAD; it stayed alive 4 min after its answer for a leftover background loop |
| Verify | 20 m | The full 60-file suite in background priority, while a sub-agent ran the full suite too; 6 timing failures in files the fix never touched |
| Rebase and request | 5 m 30 s | By hand: merge is ff-only and main had moved; the rebased commit merged was never verified |
| Approval | 20 m | The person away; the macOS notification never showed |
| Install | 5 m 30 s | anfsd's install is always a by-hand step |

The two non-bugs (r-1, r-2) reached the right verdict in 2 m 17 s and 56 s, but r-1 then stayed open 76 min: a run that ends with no commits creates nothing for anyone to act on.

## Proposed order of work

Each phase is a job of its own, small enough to merge in an afternoon. Savings are per dispatched fix unless noted.

### Phase 1: stop paying for nothing (quick wins, about 1 hour of work)

1. **Run verify in the foreground.** Drop `ProcessType=Background` from anfsd's service, or start `verify:` (and runs) with normal priority (`taskpolicy -B`/`setpriority`, `nice 0` on Linux). Saves ~16 min; most load flakes go with it. Highest value of everything here.
2. **Fix the tests that always fail in a run.** `agents.bats` setup unsets `ANFS_RUN` and the other run variables; `isolation.bats` checks that every helper does; test 5 and `rpc.bats:166` poll instead of sleeping a fixed 0.2 s. Saves the 14–18 min hang.
3. **A per-test timeout** (bats `BATS_TEST_TIMEOUT`) so a hanging file fails in seconds, not minutes.
4. **Order the runner's files by their last measured time,** not by size: `listen.bats` (~100 s, mostly sleeps) starts last today and sets the end. 134 s → ~101 s.
5. **Fix the stale facts** agents trip on: "the full run is about 30 s" (AGENTS.md:2707, ROADMAP.md), the docs space named `anfs`, `log.md` vs `<sub>-log.md`, `space.yml:30`'s per-space hooks.

### Phase 2: run only what the change touches (your observation)

6. **`tests/all --changed [base]`**: map `git diff base..HEAD` to test files from the scripts' own `source`/`_need_lib` lines, built at run time (no hand-kept map to rot):
   - `bash.sh`, `paths.sh` and the libraries nearly every tool loads (`work`, `log`, `cli`, `table`, `callbacks`, `sources`, `repo`): everything.
   - A narrower library: the tests of the tools that load it, plus a smoke set (system, cd, stacks, settings, rpc, work, isolation).
   - A tool: its tests, other test files that call it, and the smoke set.
   - Anything it can't map: everything.
7. **`verify:` uses it, and reruns a failing file once** before failing the run (the rerun is reported, so a real flake stays visible). The full suite still runs at merge time on main, in the foreground, and nightly.
8. **A `timing` tag** (bats 1.14 `file_tags`, `--filter-tags`) for the CPU-budget and "under 100 ms" tests: run locally and nightly, skipped in dispatched runs, where the machine's load is not the code's fault.
9. **One full suite at a time on the host** (a lock in the runner): two agents' full runs at once made each 9× slower today.

### Phase 3: agents start faster

10. **`anfs work run` isolates HOME and every `XDG_*` itself.** Every job wrote its own wrapper; getting it wrong caused the 05b incident (live NATS config overwritten). This also removes a paragraph from every prompt.
11. **AGENTS.md becomes an index** of about 300 lines, with a per-package quick reference (entry files, tests, the exact test command, gotchas); the details move into each package's own AGENTS.md, read only when that package is touched. It is also the hottest merge spot: 64 of core's 178 commits this week touched it.
12. **A per-package brief in the dispatch prompt** (generated: command → file, tests, the test command, the sandbox facts: no `timeout`, `mktemp` only under TMPDIR, no `/dev/fd`, wait for background commands instead of polling, the tool is on PATH, not `./bin/anfs`). Saves 5–10 calls and about half the tokens per run.
13. **Version bumps at push time, not commit time.** Twelve logs say "already bumped in this unpushed series"; the one case that matters (main pushed before a rebase) is a by-hand trap. Drop wsm's second version (`WSM_VERSION`).
14. **Split wsm (3545 lines) into `lib/wsm/*.sh`** along its section markers, as pcm, pmm and ppm already are. About 30k fewer tokens per wsm job. Not a rewrite; Go for `wsm listen` and leases is plausible but not now.

### Phase 4: the pipeline carries itself

15. **Every run's outcome reaches the inbox.** A failed verify (redispatch or dismiss) and the agent's verdict when it made no change ("not a bug", "already fixed", "needs a decision": close or decide). Removes my by-hand recovery and closing. This is the open question from inbox-feedback; the audits say yes.
16. **Rebase and re-verify before merge**, in anfsd, when main has moved: no by-hand rebase, and what is merged is what was verified.
17. **Free the run slot during verify**, or allow two runs when they touch different packages.
18. **Conditional auto-approval**: `approvals:` rules like "merge: auto when verify passed and only tests/docs changed". The person's policy to set; the mechanism is small.
19. **The anfsd install without a by-hand step** (anfsd restarting itself after its own package's install).
20. **Notifications that reach the person** where they are (the remote Mac or the phone): see BACKLOG's "Are OS notifications worth it?".

### Not worth it yet

- A cheap triage model before the full run, or per-rule model choice: model time was 46–130 s per run; item 15 gets most of triage's value for free.
- A Go rewrite of the bash tools.

## Decisions for the person

1. Phase 1 now (I'd start with items 1–3 as one job): yes?
2. Phase 2's rule "the full suite runs at merge and nightly, verify runs the changed set": yes?
3. AGENTS.md as an index plus per-package files (item 11): a large docs move across core; yes, and when (it collides with every open job)?
4. Version bumps at push time (item 13): yes?
5. Item 15 (every outcome in the inbox) changes plan 04 §3a: yes?
6. Item 18: which steps may be auto, and on what conditions?
7. BACKLOG.md: anfsd's report sink rewrites it and never commits (361 lines uncommitted now). Gitignore it and treat the records in STATE as the truth, or have the sink commit its own rewrite?

## Decided 2026-10-24

- 6: **held** until there is a way to rank the scope of a change (a risk score from the diff: packages, libs vs tools, tests/docs only).
- 7: **the report sink commits its own rewrite** (path-limited, never pushes): job `sink-commit`.
- 1: **yes**: job `speed-1` ([dev-speed/phase1.md](roi3zadogj-dev-speed/phase1.md)).
- 2: **yes**: verify runs the changed set; the full suite runs at merge time on main and nightly. Phase 2 starts after `speed-1` merges (both change `tests/all`).
- 3: **yes**: AGENTS.md becomes an index plus per-package files, done when no other core job is open (it touches every package).
- 4: **yes**: version bumps at push time, not commit time; wsm's second version goes.
- 5: **yes, but the person must not become the bottleneck**: the inbox gets only what needs them. A failed verify redispatches once by itself with the failure attached, and goes to the inbox only if the second run fails too; "already fixed" and "not a bug" close by themselves with a notice (reopenable); "needs a decision" goes to the inbox. Job `outcomes`.
- After phase 1: the per-test timeout's default goes to 60 s; `anfs src push` and `wsm repo push` push once more after `bumped: push again`, once only (no loop); wsm stays 0.14.0 and a branch not checked out is refused, not bumped.
- After phase 2: a `slow` tag (wsm's listen sleeps and other tests over ~10 s), skipped in local and dispatched runs unless the change touches them; the full suite (with `slow`) runs on this Mac after each merge in the background, a failure files a report; the test history keeps 12 months. CI/CD waits for the person's private GitLab (ROADMAP, features); the GitHub repos are public.
