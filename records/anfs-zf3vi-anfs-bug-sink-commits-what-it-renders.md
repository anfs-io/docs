---
type: item
id: anfs-zf3vi
title: "anfs bug __sink commits what it renders (commit.sh), so anfsd's report sink only delivers"
kind: task
state: draft
unit_id: rrj1q1u17g
blocked_by_ids: [anfs-k3ehi]
name: dodo
created_at: "2026-12-24T02:38:11+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:08+08:00"}
---

# anfs bug __sink commits what it renders (commit.sh), so anfsd's report sink only delivers

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 6 (the sink's half) and the migration's step 11.3,
following the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: `anfs bug __sink` commits the report it renders (core's commit.sh), so anfsd's report sink
only delivers the event to the command; then the sink moves onto the handler contract.

Why: anfsd keeps a job only when it moves an event or calls a declared command.

## Log

### 2026-12-24

- Store half reversed (anfs-860hm Q4): kernel 398dd63b (__sink renders no document store's item, another host's event is nothing), runtime d52c5b7 (a hub's sink no longer hands other hosts' report.* to __sink; Sink.Role gone). The plain file's render and __sink --commit stay

- Built (claude-code, 2026-12-24), merged to main, not pushed: kernel 41a5e5a3 (`anfs bug __sink
  --commit`: what it rendered, the report file or a document store's item, committed by core's
  commit.sh, that one path, its hooks run; anfsd's message and trailers kept, `Dsm-Item:` and
  `Generated-By: anfsd report sink`; a plain file git does not track left, said; a refused commit
  is exit 1, so anfsd delivers it again and that try commits it; the stdout line stays, what the
  commit says goes to stderr; AGENTS.md's report paragraph), runtime f504cda (the sink runs
  `__sink --commit` and only delivers; `internal/sink/commit.go` and its in-memory pending
  changes gone; README, AGENTS.md, CHANGELOG). Until anfsd is rebuilt the running one calls
  `__sink` without `--commit` and still commits from the stdout line, so nothing is lost between.
  Tests: `packages/core/tests/report.bats` 53/53 after the rebase (two new: an item committed
  alone, once, refused mid-merge and committed by the next try; a plain file tracked, untracked
  and in no repository; one run before had `new -n` fail once, then 53/53 twice and 3/3 alone:
  a flake, not this change's path); runtime `go test ./internal/sink/ ./cmd/anfsd/` ok. The sink
  onto the handler contract is anfs-9h15d's.
