# Log: post-merge (the full suite on main after each merge, on this Mac)

2026-10-24. Job `post-merge`, plan [post-merge.md](post-merge.md); repos runtime, core, anfs-dev, docs; branch `post-merge`, not pushed.

## What was built

- **`post_merge:`** in `space.yml` (runtime `internal/space/postmerge.go`): `{<source>: [argv...]}`; the program a clean relative path inside the checkout or a program on anfsd's PATH; no templates. Invalid is none, the reason in `anfsd rules --json`'s `post_merge_error` (each row also carries the space's `post_merge`). anfs-dev's: `post_merge: {core: [packages/anfs/tests/all, --slow, --rerun, --no-timing]}`; stack is left out (no full-suite runner).
- **The trigger**: every `source.updated` the dispatcher's consumer already receives (it is always in its filter) is handed to the runner (`Dispatcher.SourceUpdated`). That covers both the merge anfsd lands (the lander emits `source.updated` per moved source) and a pull by `anfs src update`; a `git merge --ff-only` by hand in the live checkout emits nothing and is not seen (no polling). The commit is the event's `to`; it must be on the source's `refs/heads/main` and have no `result.json` yet.
- **The runner** (runtime `internal/postmerge`): outside the land lock (its own mutex and goroutine per source); at most one running and one queued per source, a newer commit replacing the queued one; normal priority (no nice); 1 h timeout (SIGTERM to the process group, SIGKILL 10 s later).
- **The checkout**: `git clone -q --shared --no-checkout <live source> /tmp/anfsd-pm-XXXX/<source>`, then `git checkout -q --detach <commit>`; the whole scratch directory removed after. Never the live working tree, never `git worktree add` (chosen over `git archive` so the suite runs in a git checkout: `tests/all`'s history records `head`, and suites that call git work). `/tmp`, not macOS's long `$TMPDIR`, so unix sockets under the suite's TMPDIR stay short.
- **The isolation**: HOME, every `XDG_*` (CONFIG, DATA, STATE, CACHE, RUNTIME) and TMPDIR under the scratch directory; of anfsd's environment only PATH, USER, LOGNAME, SHELL, LANG/LANGUAGE/LC_*, TZ, TERM (so no `ANFS_*`, `WSM_*`, `ANFSD_*`, `PPM_*`, other `*_HOME`, tokens or `SSH_AUTH_SOCK`); git asking nobody (no prompt, credential helpers reset); stdin `/dev/null`; its own session. Two things are shared with the host on purpose: the scratch `$XDG_CACHE_HOME/anfs` is a symlink to the host's (`tests/all`'s one-full-run lock, so it waits for the person's full run and vice versa, and the file times that order the next run), and the runner's history lines (`$XDG_STATE_HOME/anfs/tests/<YYYY-MM>.jsonl` in the scratch state) are appended to the host's file after the run, one write per line.
- **The files**: `~/.local/state/anfsd/post-merge/<source>/<commit>/output.log` and `result.json`; `<source>/status.json` (running, queued, last); `<source>/reports.json` (the reports filed, their tests and the commits that failed them).
- **Pass**: `tests.passed` (decision 1) into the configuring space, subject the source, actor `anfsd`, data `commit`, `summary` (the runner's `N passed, N failed, ...` line verbatim), `log`, `trigger`.
- **Fail**: `tests.failed` (data also `detail`, `report`, `first`, `files`, `tests`, `noted`). The failing files and tests come from the runner's history lines (`kind: test`, `ok: false`; `kind: file`, `failed > 0`), else from its `== <file>` sections and `not ok` lines (a flaky file's first run left out). With failing files: `anfs report new --json -y --title "core main fails at <short>: <first file> (N tests)" --body-file - --package core/<pkg of the first failing file>` as anfsd (`ANFS_ACTOR=anfsd`, its environment, events on), the body the commit, the trigger, the summary line, the failing tests (50 at most) and the log's path; so `fix-core-report` dispatches it. A later failure in which any test of an earlier report fails again, while `anfs report status <id> --json` says `open`, is `anfs report note <id> --body-file -` on it (`noted=true`) instead of a new report. A failure with no failing file (an exit 64 from an unknown option, a timeout, a checkout that failed) files nothing: `tests.failed` with `detail` only.
- **A stop**: anfsd's stop kills the run, writes no result and leaves `running` in `status.json`; the next start queues it again (and what was queued).
- **Two spaces naming one source**: the first by space id is in force; the other is logged at each load.
- **`anfs report note <id> --body-file F|-`** (core `lib/anfs/report.sh`): a file report's record gets `### Note (<date>)` and the text at its end, `report.noted` into the file's space, and the file's section is rewritten from the record (the render's new `noted` kind; the sink prints `rendered ... noted noted`, so anfsd's commit says `r-… noted`); GitHub: `gh issue comment --body-file` and `report.noted` in the host scope. Any state (anfsd checks open itself). `ANFS_EVENT_TYPES` gains `report.noted`, `tests.passed`, `tests.failed`.
- **`anfs bus status`**: a `post-merge <source>` row per `status.json`: `ok` (the last pass: commit, end, summary), `failed` (summary or detail, the report, `(noted)`), `running` (the commit, since, the last, what is queued); `failed` and `running` are soft (decision 3), an unreadable file is a fail. No row until anfsd has run a suite.
- **The ui**: it lists no runs (its pages are the overview, jobs and events; it reads the bus, not anfsd's files), so it shows the `tests.*` events in its event list and nothing more: a leftover.
- **Docs**: runtime README and AGENTS.md (layout, the rule "never the live checkout in a post-merge run"); core AGENTS.md (`space.yml`'s keys, the Dispatch yaml and its validation, the bullet "The full suite after a merge", the events, `anfs report note`, the sink's `noted`, the bus status row and anfsd's STATE); core `packages/anfs/README.md`; anfs-dev AGENTS.md and the space.yml comment; COMMANDS.md.

## Decisions

1. **`tests.passed` and `tests.failed`**, not a `run.resolved`-style notice: a post-merge run is no dispatch run (no rule, no record in `runs/`), and a pair of types reads plainly in `wsm events ls --type tests.*`. Neither is in the default wake set or notify's default: a failure wakes the coordinator through its `report.filed`.
2. **`--no-timing` in anfs-dev's argv** (beyond the plan's `--slow --rerun`): the timing tests are CPU and latency budgets; in the background, beside the person's work, a miss would file a report about the machine, not the code. Drop it from `space.yml` to include them.
3. **A failing suite does not fail `anfs bus status`'s exit**: it is about the bus's health; the report carries the failure into dispatch and the inbox.
4. **"The same tests"** is any overlap of the failing tests (file and name) with an open report a post-merge run filed; reports filed by others are not matched.
5. **Isolation stronger than `verify:`'s**: `verify:` runs with the run's allow-list and the real HOME, relying on each suite's per-test temp HOME; the post-merge run gets a temp HOME and redirected XDG paths itself, sharing only the runner's cache directory (by a link) and its history (appended afterwards).
6. **One trigger, `source.updated`**, for anfsd's own merges and for pulls: no direct call from `land.merge`; NATS down delays the run until the event is shipped and delivered.

## Commits (branch post-merge, not pushed)

| Repo | Commit | What |
| --- | --- | --- |
| runtime | `6a52286` | `post_merge:` parsed and validated; `anfsd rules --json` `post_merge`, `post_merge_error` |
| runtime | `716c4e6` | `internal/postmerge`: the runner, the checkout, the environment, the events, the reports; tests; the fake anfs's `report new`, `note`, `status` |
| runtime | `8b2a676` | the dispatcher's `SourceUpdated`; `anfsd run` wires it; `TestRunPostMerge` |
| runtime | `18e7c79` | README, AGENTS.md |
| core | `4ba8678` | `anfs report note`; the render's `noted`; event types; report.bats |
| core | `ba0053b` | `anfs bus status`'s post-merge row; bus.bats |
| core | `a52ce91` | AGENTS.md |
| core | `1ae77fd` | report.bats: the group's help lists `note` (found by the trial run below) |
| anfs-dev | `7b534fb` | `post_merge:` in space.yml; space.bats; AGENTS.md |
| docs | (this) | COMMANDS.md, this log |

Versions bump at push time (pre-push hook): none by hand.

## Tests

Every run was `anfs work run post-merge <repo> -- <iso> <cmd> </dev/null`, `<iso>` a script in my scratchpad (`pm/iso`): `env -i`, a fresh HOME and XDG_CONFIG/DATA/STATE/RUNTIME and TMPDIR under a new directory in the job's TMPDIR (`/tmp/anfs-work-501-3`), XDG_CACHE_HOME one directory there kept across runs, so every `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME` derive from them; PATH a directory of links (bats, yq, jq, git, bash, zsh, python3, nats-server, nats, go, gofmt) plus `/usr/bin:/bin:/usr/sbin:/sbin`; USER, LOGNAME, LANG; for Go a GOCACHE in the job's TMPDIR, the real module cache read-only, `GOPROXY=off`. `ANFS_WORK` never set. No claude, harness, podman, notifier or service run; nothing installed; anfsd only built to temp files.

- **runtime**: `go test ./...` passes, and `go test -race ./...` once at the end: all 16 packages `ok` (cmd/anfsd 42.3 s, land 27.0 s, supervise 21.3 s, postmerge 7.6 s); gofmt and vet clean. New: postmerge `TestPassed` (the checkout's HEAD the commit, its cwd under the scratch dir, HOME/XDG_*/TMPDIR there, none of `ANFS_STATE_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME`, `GH_TOKEN`, `ANFS_RUN`, `ANFS_WORK` passed, the scratch dir removed, the live checkout clean with no worktree, the history appended to the host's, the cache shared, the same commit not run twice), `TestFailedFilesThenNotes` (new with `--package core/pcm` and the body; the actor anfsd; a later overlap noted; closed: a new report; another test: a new report; reports.json), `TestFailedWithNoTestsFilesNothing`, `TestQueue` (one running, the newest queued, the replaced commit never run), `TestNothingToRun`, `TestSpaces`, `TestInterrupted` (requeued at the next start), `TestTimeout`, `TestParse`; space `TestPostMerge`; dispatch `TestSourceUpdatedHook`; cmd/anfsd `TestRunPostMerge` (anfsd run, embedded NATS, a `source.updated` in the host spool: `tests.passed` on the bus, `result.json`, `rules --json`).
- **A trial on the real suite** (a temporary test, not committed): the runner on a clone of this job's core (`a52ce91`) with `[packages/anfs/tests/all, --rerun, --no-timing]`, under `<iso>`: the whole suite ran in the scratch checkout with its temp HOME, `879 passed, 1 failed, 62 files (pmm and pcm off), 8 at a time, 150s`; the one failure was mine (report.bats 1: the help's sub-command list now has `note`), fixed in `1ae77fd`. The report step said `anfs is not on the PATH` (the iso PATH has no anfs), as expected.
- **core**: report.bats 42/42 (2 new: note on a file report and the sink; note's refusals and GitHub), bus.bats 17/17 (1 new). `packages/anfs/tests/all` once at the end: `888 passed, 0 failed, 62 files (pmm and pcm off), 8 at a time, 113s`. `tests/all` has no `--slow` yet in this branch (job `slow-tag` adds it).
- **anfs-dev**: space.bats 6/6 (1 new: `post_merge:` valid, core's argv, no stack), with an anfsd built from this job's runtime.

## By hand, after merge (no migration code)

1. Merge `slow-tag` first, or together: anfs-dev's `post_merge:` passes `--slow`, which `tests/all` refuses (exit 64) until slow-tag lands; until then each post-merge run ends `tests.failed` with `detail: exit 64: all: unknown option --slow` and files nothing.
2. Fast-forward `main` to `post-merge` in runtime, core, anfs-dev and docs.
3. Rebuild anfsd: `cd ~/spaces/anfs-dev/runtime/go && go build -o ~/.local/share/anfsd/dev/anfsd ./cmd/anfsd`, then `anfs bus restart anfsd`.
4. `anfs src update core anfs-dev`, then `ppm install core/anfs core/anfsd` (report.sh, events.sh, anfs-bus); reinstall with ppm's force flag if it says they are current. The `source.updated` of that update is itself the first post-merge run of core's main, once anfsd has the new space.yml (it reloads on the same event; if the run does not start, `anfs bus reload` and the next update will).
5. Check: `anfs bus status` shows `post-merge core` (running, then ok or failed); `~/.local/state/anfsd/post-merge/core/<commit>/output.log`.

## Leftovers

- anfs-io/events (not in this job): register `tests.passed`, `tests.failed` (data above) and `report.noted` (no data) in REGISTRY.md, and re-vendor into runtime's `cloudevent/testdata/spec`.
- The ui shows `tests.*` only as events; a post-merge panel waits until it lists runs.
- A by-hand `git merge` in a live checkout emits no `source.updated`, so it is not seen; `anfs src update` after it is not either (HEAD already moved: no event). A hook in the sources (post-merge) emitting it would close that.
- The stack source: no full-suite runner; add `post_merge.stack` once it has one.
- Found, not changed: anfs-dev's space.yml says the timing tests are left out of `verify:` under anfsd (`ANFS_RUN`), but `verify:` runs with `prepare`'s environment, which has no `ANFS_RUN` (only the harness's start sets it): verify runs the timing tests. Add `--no-timing` to the verify argv or set `ANFS_RUN` in verify's env.
- My scratchpad's shared `iso` script (another job's, from 16:11) was overwritten by mistake at the start of this job; it was rewritten from phase2-log's description (env -i, a fresh HOME and every XDG_* and TMPDIR, PATH `isobin` and the system's); mine is `pm/iso`.
