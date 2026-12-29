---
type: item
id: anfs-dj40
title: "runtime clone: main cannot fast-forward to the rebased anfsd-050; stale v0.4.0 tag"
kind: task
state: draft
unit_id: remote-agents
needs: person
name: golf
created_at: "2026-12-15T19:46:31+08:00"
generated: {by: claude-code, at: "2026-12-15T19:45:43+08:00"}
---

# runtime clone: main cannot fast-forward to the rebased anfsd-050; stale v0.4.0 tag

Found 2026-12-15 while preparing runtime v0.5.0 ([anfs-l00k](anfs-l00k-one-bus.md)).

The three local commits of `~/spaces/anfs-dev/runtime` (391ec66, b70d6b7, 6d2b098) were rebased
onto GitHub's main (98479ee) on the branch `anfsd-050` (worktree `~/work/anfsd-050/runtime`),
with the notify guard and CHANGELOG.md on top. A rebase rewrites them, so the clone's main
(6d2b098) is not an ancestor of the branch: `git merge --ff-only anfsd-050` exits 128 and main is
unchanged. `git range-diff` shows the same three commits (b70d6b7 with the conflicts resolved, both
one-bus commits with the trailer `Chorus-Item: anfs-l00k`), so nothing of main is lost by moving it.

The local tag `v0.4.0` points at e9f3196, the first tag; GitHub's v0.4.0 is the re-tag at 0cef342.

**Needs the person:** move main to the branch and refresh the tag, in `~/spaces/anfs-dev/runtime`
on main:

1. `git reset --keep anfsd-050`, then `git worktree remove ~/work/anfsd-050/runtime` and
   `git branch -d anfsd-050`.
2. `git fetch --force https://github.com/anfs-io/runtime refs/tags/v0.4.0:refs/tags/v0.4.0`.
