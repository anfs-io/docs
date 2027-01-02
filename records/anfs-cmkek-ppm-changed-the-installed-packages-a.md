---
type: item
id: anfs-cmkek
title: "ppm changed: the installed packages a commit range touches, for the install after a merge"
kind: task
state: draft
unit_id: 6uto690puj
blocked_by_ids: [anfs-k3ehi]
name: warbler
created_at: "2026-12-24T02:38:11+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:06+08:00"}
---

# ppm changed: the installed packages a commit range touches, for the install after a merge

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 5 (§3, landing) and the migration's step 11.3, following
the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: `ppm changed <repo> <base>..<head>` lists the installed packages a commit range touches,
so the coordinator installs what a merge changed; anfsd and nats flagged by hand (they need a
restart, not only an install).

Why: anfsd's landing decides today what to install after a merge; that is a tool's question.

Asked (answered below): anfsd's lander (runtime `go/internal/land/git.go`, `installs`) flags two
more things after a merge that are not packages, so `ppm changed` leaves them out: a
`containers/<name>/` change (`pcm down` and `pcm up` by hand) and a change to anfsd's own source
(`go/`, rebuild and restart anfsd). Once anfsd's landing goes (anfs-0y7yr), nothing says them.
Recommendation: containers are pcm's question, `pcm changed <repo> <base>..<head>` in the same
shape (a task in unit pcm); anfsd's rebuild is one line in the runtime's AGENTS.md, which the
coordinator reads, and no tool.

## Log

### 2026-12-24

- anfsd's lander asks the tools (runtime 80414f7): installs runs ppm git diff --json for a source's packages (install; by hand from by_hand:, anfs/anfsd and anfs/nats; gone: ppm remove) and pcm git diff --json for its running containers (down and up; down), by hand; a tool that cannot answer is said by hand. Its own tracker reading and containers/ and go/ flags gone, PpmInstalled with them (config too). go/: the runtime's AGENTS.md rule (go build -o ~/.local/share/anfsd/dev/anfsd ./cmd/anfsd, anfs bus restart anfsd). testfake: ppm answers git diff, a fake pcm. go test ./... passes. Live after anfsd is rebuilt and restarted (the person's).
- ppm changed is ppm git diff (kernel a73fc66d: same rows and meaning; callers moved: the bug-fix skill, extensions 230dd9a); pcm git diff BASE..HEAD [--json] lists the running containers a range changed, down and up (kernel e8d9fdcb). Left: anfsd's lander (runtime go/internal/land/git.go installs) still flags containers/ itself; switching it to pcm git diff is the runtime's change.

- Built (claude-code, 2026-12-24): `ppm changed <repo> <base>..<head>`, kernel 3b7f03b4
  (`distro/lib/ppm/changed.sh`, `packages/ppm/tests/changed.bats`, README). The range is what
  `<head>` changes since its merge base; `<repo>` a source (`anfs/kernel`, or an organisation for
  its default source) or a directory in its clone or a job's worktree. Each installed package is
  `install`, `by hand` or `gone`; `--json` adds `source` and `files`; `--grant read`. By hand is
  the package's own declaration, `meta: {install: {by_hand: <why>}}`, on anfs/anfsd and anfs/nats,
  not names in ppm. The SDK's generated `ppm.rb` gets the method when it is next regenerated.

**Decided:** (the person, 2026-12-25) containers through the git group: `pcm git diff BASE..HEAD` (anfs-0iq1y), the containers a range changed and what each needs (down and up); no separate `pcm changed`. anfsd's rebuild: one line in the runtime's AGENTS.md.
