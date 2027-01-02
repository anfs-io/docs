---
type: item
id: anfs-42ka
title: "The pre-commit hook and a pathspec commit"
kind: idea
state: draft
unit_id: cqcsqv8hpd
tags: [toolkit]
name: brooch
created_at: "2026-10-19T14:00:00+08:00"
---

# The pre-commit hook and a pathspec commit

**The pre-commit hook and a pathspec commit** (`git commit -- <path>`): a manifest the hook
creates (or gives `version: 0.1.0`) lands in the commit, but the index keeps the old one, so the
file shows as staged and modified. Seen 2026-10-19 in core with the version bump, which is at push
time now (bumps), so only a new resource's manifest is left. The hook should `git add` what it
changed only when the commit is not pathspec-limited, or re-stage after.
