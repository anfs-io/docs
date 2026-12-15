# A `slow` tag, a quicker listen.bats, and 12 months of test history

2026-10-24, the person's yes. Job `slow-tag`, repos core, docs. Evidence: [tests.md](tests.md) §4 and §7, [phase2-log.md](phase2-log.md).

- **`slow` tag:** bats `test_tags=slow` on `wsm/tests/listen.bats`'s backoff test and its two idle-CPU tests, and on any other test measured over ~10 s in the foreground (measure; list them in the log). `tests/all` skips `slow` by default; `--slow` runs them; a `--changed` run includes a `slow` test when the change touches the code it tests (for listen.bats: wsm's listen and lease code; say how the map knows). The idle-CPU tests keep the `timing` tag too.
- **Faster listen.bats without losing what it checks:** the backoff test follows the fake clock (`ANFS_LEASE_NOW`-style) instead of 11 × `sleep 1.6`; the idle-CPU tests shrink to 2 s + 7 s (the budget scaled) and move to `listen-idle.bats` so they run in parallel; the rest wait on conditions instead of fixed sleeps, and a test-only setting shortens the 3 s window where the test is not about the window itself.
- **History pruning:** `tests/all` removes `anfs/tests/<YYYY-MM>.jsonl` files older than 12 months (`ANFS_TESTS_KEEP_MONTHS`, default 12).
- AGENTS.md's Testing section; the log `slow-log.md` beside this file with times before and after (the summary line verbatim, and listen.bats alone).
