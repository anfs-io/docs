---
plan: records/roi3zadogj-dev-speed (decision 7, option b)
job: sink-commit
created_at: "2026-10-24T14:00:00+08:00"
---

# Log: the report sink commits its own write

## What

- The person chose option (b) of dev-speed decision 7: anfsd's report sink commits its rewrite of the report file (`docs/BACKLOG.md` in anfs-dev), so the file no longer sits dirty and nobody hand-commits "BACKLOG: ...".
- **core** (`lib/anfs/report.sh`): `_anfs_report_render` sets `_R_CHANGED` when it wrote the file; `anfs report __sink` then prints one line on stdout: `rendered<TAB><file><TAB><id><TAB>filed|closed<TAB><title, or the Status value>`. Nothing when the render was a no-op.
- **runtime** (`go/internal/sink/commit.go`): after a successful render (and the ack), anfsd reads those lines and commits the file: `git -C <top> commit --only --no-verify --quiet -F - -- <rel>`.
- Message: `BACKLOG: r-20261024-3 fixed in core abc1234 (anfsd)` or `BACKLOG: r-20261024-3 filed: <title> (anfsd)` (the name is the file's basename without extension; the date and titles over 60 characters trimmed), then a `Generated-By: anfsd report sink` trailer. Several changes (after a skip) give `BACKLOG: r-1 filed, r-2 fixed (anfsd)` with a body listing each.
- Skips, one log line each: in no work tree or not tracked (dropped); mid rebase (`rebase-merge`, `rebase-apply`), merge, cherry-pick, revert or bisect, a detached HEAD, `index.lock`, or a failing `git commit` (kept: the next write's commit includes them and names them). At most 50 kept per file.
- Nothing to commit (`git status --porcelain -- <rel>` empty): nothing done.
- Docs: runtime README (the report sink paragraph) and AGENTS.md (layout row); core AGENTS.md (the "file is a view" bullet, one sentence on the line and the commit).

## Decisions

- **Where the commit lives: anfsd, not core.** The ask was anfsd's sink and Go tests; anfsd did not know the file, so `__sink` now says what it wrote on stdout (the narrowest contract: core keeps the render, the file and the lock; anfsd keeps git). `new`/`close` rendering themselves while anfsd is down do not commit; the next sink commit of that file takes their lines along (path-limited commits take the whole file as it stands).
- **`--no-verify`.** The anfs-dev pre-commit hook (`ppm-hooks/pre-commit`, a global `core.hooksPath`) bumps resource versions and refuses a commit when any resource in the repo lacks its manifest (`check_manifests` runs over `git ls-files`, not just the commit). For a one-path report commit there is nothing to bump, and the repo-wide check could refuse anfsd's commit for an unrelated reason, every write, forever; the hook is also arbitrary code run inside the daemon. `--no-verify` skips pre-commit and commit-msg; prepare-commit-msg and post-commit still run (none are installed here).
- **git's environment.** Fixed argv, no shell, 30 s per call (`Sink.GitTimeout`), `GIT_TERMINAL_PROMPT=0`, `GIT_OPTIONAL_LOCKS=0` (the status check never takes index.lock), `GIT_EDITOR=true`, and `GIT_DIR`/`GIT_WORK_TREE`/`GIT_INDEX_FILE`/... removed so nothing points git elsewhere. The repo's own identity (user.name/email from git config); no attribution trailer, the `Generated-By` one instead.
- **Untracked files are not added.** A report file git doesn't track (or ignores) is the person's opt-out: option (a) of decision 7 still works by gitignoring it.
- **Busy checks read the git dir** (`--absolute-git-dir`, so a linked worktree's own `MERGE_HEAD`/`index.lock` are the ones looked at). A lock that appears between the check and the commit makes `git commit` fail: kept like any other skip.
- **Coalescing:** only what skips leave behind. Renders are one at a time (MaxAckPending 1) and a commit takes milliseconds, so a burst gives one commit per report; a debounce timer would add state for no clear gain.
- **The ack comes before the commit**: a commit failure never redelivers the event (the render is done and idempotent).

## Tests

- runtime `go test ./...` (via `anfs work run sink-commit runtime`): ok. New in `internal/sink/commit_test.go` (temp HOME, `GIT_CONFIG_GLOBAL`/`GIT_CONFIG_SYSTEM` temp files, every `XDG_*`, `ANFS_STATE_HOME` and `ANFSD_STATE_HOME` redirected; the global config's hooksPath holds a pre-commit that always fails):
  - path-limited: only `docs/BACKLOG.md` in HEAD; another modified file still modified, another staged file still staged with its content; message and identity; a second call with nothing new makes no commit.
  - skips (rebase, merge, cherry-pick, detached, index.lock): no commit, one log line; after the condition clears, the next write commits both with a message naming each.
  - a file in no work tree and an untracked file in one: one line, nothing kept, nothing added.
  - `ParseRendered` and `Message` (trimmed titles, the date dropped).
  - through the bus: the fake `anfs report __sink` prints a rendered line (`$FAKE_CTL/sink-out`), the commit lands.
- core `report.bats`: 38 ok; the __sink render test now checks `__sink`'s rendered line (first run only, filed and closed).

## Commits (branch sink-commit, not pushed)

| Repo | Commit | What |
|---|---|---|
| runtime | `16bd5cf` | commit.go, sink.go's Render/Handle, tests, fake-anfs's sink-out, README, AGENTS.md |
| core | `55a52dd` | `__sink`'s rendered line, report.bats, AGENTS.md (anfs stays 0.2.19: already bumped since its last push) |
| docs | this commit | this log |

## By hand after merge

1. Rebuild anfsd from runtime (ANFSD_BIN) and restart it, and update core (`anfs src update core`; lib/anfs is linked, live at once). Order: core first or together; an older `__sink` prints nothing, so a newer anfsd just never commits, and an older anfsd ignores the new stdout.
2. The 361 uncommitted BACKLOG.md lines: no step needed. The first sink write after (1) commits the whole file, those lines included, under that report's message. To give them their own commit, commit them by hand before the next report is filed or closed (`git -C ~/spaces/anfs-dev/docs commit -m "BACKLOG: renders since f14dd9c" -- BACKLOG.md`).
3. The release pin (`core/packages/anfsd/pins.yml`) can follow with the next runtime release.

## Open questions

- A person's uncommitted hand edit to the report file (a pre-record section's Status line) is swept into anfsd's next commit under anfsd's message. Acceptable for a view file? The alternative (refusing when the diff has hunks outside the rendered section) costs real code.
- A repo with `commit.gpgsign` would need its signer at commit time (a pinentry prompt could hang until the 30 s timeout, then the commit is kept for the next write). Not the case on this machine; say if it should pass `-c commit.gpgsign=false`.
- Should the coordinator's prompts stop telling agents to hand-commit BACKLOG.md? Not touched here (prompts are anfs-dev's, outside this job).
