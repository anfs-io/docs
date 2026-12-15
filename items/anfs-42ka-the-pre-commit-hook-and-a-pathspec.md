---
type: item
id: anfs-42ka
title: "The pre-commit hook and a pathspec commit"
kind: idea
state: draft
tags: [toolkit]
created: 2026-10-19
---

# The pre-commit hook and a pathspec commit

**The pre-commit hook and a pathspec commit** (`git commit -- <path>`): the version bump lands
in the commit, but the index keeps the old `package.yml`, so the file shows as staged and
modified. Seen 2026-10-19 in core. The hook should `git add` what it changed only when the
commit is not pathspec-limited, or re-stage after.
