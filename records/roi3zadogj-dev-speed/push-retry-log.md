# Push once more after a bump: log

2026-10-24. Job `push-retry`, decision 2 of [bumps-log.md](bumps-log.md). Repos core and docs, each on branch `push-retry`. Not pushed.

## Commits

- core `97e3af5` repo.sh: a push refused with `bumped: push again` is pushed once more, once (code, help, AGENTS.md, both READMEs, tests).
- docs: COMMANDS (both pushes) and this log.

## Design

- One place: `anfs_repo_push` in `lib/anfs/repo.sh`, which `anfs src push` and `wsm repo push` both go through (`anfs_repo_push_cli`).
- It records HEAD, pushes, and when the push failed with a line exactly `error: bumped: push again` and HEAD is no longer the recorded commit, sets `ANFS_REPO_RETRIED=true`, recounts `ANFS_REPO_AHEAD` (the bump commit included) and pushes once more. Never a third push: a second failure is parsed as any failure.
- The line without a new commit (HEAD unmoved) is not retried.
- Rows: `pushed N (after version bump)`, or `rejected (after version bump)` with the second push's error line. `-n` never pushes, so never retries.
- The error-line parsing moved into `_anfs_repo_push_err`, unchanged.

## Tests

- push.bats: two new tests (a bump then a push that goes; a hook that bumps every time is one retry then rejected; the line with no commit is no retry), each with a stub `.git/hooks/pre-push` counting its calls and a local bare remote. Its setup now redirects every `XDG_*` (`XDG_RUNTIME_DIR` too), `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME` into the test dir instead of unsetting them; `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` as before.
- wsm manage.bats: one new test, `wsm repo push` through a stub hook (sets `GIT_CONFIG_GLOBAL`/`GIT_CONFIG_NOSYSTEM` itself; helper.bash does not).
- core `packages/anfs/tests/all` (pmm and pcm off): 858 passed, 0 failed, 61 files, 100 s.

## By hand

1. Merge (ff) core and docs. Nothing to install beyond core's source at main (`repo.sh` is linked from it).

## Decisions needed

None. Possible follow-up: wsm's helper.bash could set `GIT_CONFIG_GLOBAL`/`GIT_CONFIG_NOSYSTEM` for every test, as push.bats does.
