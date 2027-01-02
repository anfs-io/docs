---
type: item
id: anfs-ox8c
title: "Guard against syncing away unpushed work"
kind: task
state: ready
unit_id: orf2d5ge60
name: tunnel
created_at: "2026-12-15T20:04:21+08:00"
generated: {by: claude-code, at: "2026-12-15T20:04:08+08:00"}
---

# Guard against syncing away unpushed work

## Spec

**Why (2026-12-15, the person asked for this item):** on the other Mac, core's fix for r-20261215-2
(b9e6f3f, rebased to 159e43e) was thrown away by `git reset --hard origin/main` after a pull; it
survived only in the reflog and was recovered by hand. The same day, that Mac's docs (50 commits)
and runtime (22 commits, agents/04a-06c, never released) turned out unpushed for weeks. Work on
one machine silently missing from the others is the multi-machine failure mode
(`records/2u8zc245ib-multi-machine.md`, "the rule now": push before you sync).

**What:**
1. **anfs's own sync never drops commits.** `anfs src update` (and anything that resets or
   rebases a source) refuses to move a branch that has commits not on its upstream, naming them
   and the commands (push, or `git branch <name> <sha>` to keep them), unless `--force` is given.
   It never runs `reset --hard`.
2. **Unpushed work is visible.** `anfs src ls`/`show` already show ahead/behind; extend the same
   view to the clones that aren't sources but hold work (the project's docs and runtime: agm's
   governed repos and `report: repos:`), e.g. `anfs src ls --all`, and say "N unpushed" at the
   end of `anfs src update` and in agm's start hook at a session's start.
3. **Agents are told:** the agm skill and core/AGENTS.md: never `git reset --hard` or
   `reset --keep` onto an upstream with unpushed commits; push (or branch) first; a sync that
   would drop commits stops and asks the person.
4. **Later, with the one bus (anfs-l00k):** a host announces unpushed work on the bus, so the
   other host sees "mbp2 has 3 unpushed commits in core" before it pulls.

**Acceptance:** a test where a source's branch has a local commit and its upstream moved:
`anfs src update` keeps the commit (rebases it or stops), never drops it; the agents' rules name
the guard.

## Log

### 2026-12-16

Points 1 and 3 done, 2 in part; 4 (the bus) is later. core@63af426 (anfs 0.32.0), stack@30e9d88
(`chorus` 0.8.2), both merged on this Mac, not pushed.

- **`anfs src update` never drops a commit** (`anfs_repo_update`, core's lib/anfs/repo.sh): fetch,
  then fast-forward; a branch with commits of its own whose upstream moved is rebased only when
  that is clean (`Rebased core: 2 commits of yours onto origin/main (not pushed yet)`), else the
  rebase is aborted, nothing changes, and it stops for that source (exit 1), naming the commits
  and how to keep them: `rebase them by hand, then push: git -C <dir> rebase origin/main; anfs src
  push core`, `or keep them on a branch: git -C <dir> branch unpushed-<sha> <sha>`. The automatic
  update (stale sources) only fast-forwards: nothing rewritten unasked. No `--force`: nothing
  needed one. Nothing in core resets a source (`git pull` was the only sync; anfs move's `reset
  --keep` only undoes its own replay).
- **Unpushed work said**: `src update` ends with `core: 3 unpushed` per source (or `branch wip
  tracks no upstream`), then `Push them: anfs src push <sources>`. `anfs src ls` has AHEAD;
  `wsm repo ls` says `unpushed` in STATUS (the count only in `--json`'s `ahead`).
- **The rule** in core/AGENTS.md ("Syncing a source: never drop a commit", and Development) and the
  `chorus` skill (now the agm skill's).
- Tests: core's `packages/anfs/tests/src-update.bats` (new: the real anfs in a temp HOME, bare
  remotes; clean fast-forward, clean rebase, conflict left as it was with the message, ahead only,
  no upstream, the automatic update, no reset in the code), 7/7; `repo.bats`, `sources.bats`,
  `src-show.bats`, `registry.bats` green.

What is left:
- agm's start hook's "N unpushed" for the governed repos (and its source): not done, not a small
  change. A `git rev-list --count @{u}..HEAD` per repo costs about 15 ms each on this Mac (five
  repos: about the whole 60 ms budget `chorus`'s brief.bats held it to). Cheap form: read HEAD
  and the upstream's ref from the files (loose or packed-refs, the branch's upstream from the
  config) with no fork, and run rev-list only for a repo whose two differ.
- The same view for clones that are not sources (the docs, runtime: `anfs src ls --all`).
- Point 4, with the one bus (anfs-l00k).
