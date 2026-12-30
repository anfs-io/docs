---
type: item
id: anfs-vjo8e
title: "gitleaks in every repository's pre-commit hook: staged changes only"
kind: task
state: draft
unit_id: secrets
name: squash
created_at: "2026-12-30T13:57:10+08:00"
generated: {by: claude, at: "2026-12-30T13:57:10+08:00"}
---

# gitleaks in every repository's pre-commit hook: staged changes only

## Why

The person (2026-12-30): gitleaks in every repository's pre-commit hook, so a secret is caught before it is ever in history. talc's moves (anfs-xd0jk) scanned five histories by hand before their first public push (anfs/gitleaks 0.1.0, extensions cb6a6dc; four false positives, each in its repository's `.gitleaksignore`). GitHub's own secret scanning and push protection stay on for the public repositories, server-side.

## Spec

1. The kernel's pre-commit (`distro/lib/anfs/git.sh`, beside the guard and the ownership check) runs `gitleaks git --staged --redact` (or the version's equivalent for staged changes only) when gitleaks is installed; a finding refuses the commit, saying the file, the rule and how to accept a false positive (its fingerprint into `.gitleaksignore`), never the value.
2. gitleaks declared where core's hook needs it (anfs/gitleaks a dependency of the package that installs the hooks), so every machine with the hooks has it; absent, the hook says so once and goes on (no hard dependency on a developer's first run).
3. Fast: staged changes only, a budget in its test (a commit's hook stays under its current time plus 25%).
4. Tests: a staged fake key refused, an ignored fingerprint passes, no gitleaks installed passes with one line.
