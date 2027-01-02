---
type: item
id: anfs-vjo8e
title: "gitleaks in every repository's pre-commit hook: staged changes only"
kind: task
state: done
unit_id: 9s74kxc69o
name: squash
created_at: "2026-12-30T13:57:10+08:00"
closed_at: "2026-12-30T18:23:51+08:00"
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

## Log

### 2026-12-30

- state: draft → done (claude)
- gitleaks's pre-commit piece built in anfs/gitleaks (core may not name it); not linked yet; anfs-dximz for every machine
  Built as anfs/gitleaks's own piece of core's git hook runner, `anfs.d/gitleaks/hooks/pre-commit` (extensions 18b5405), not in core's git.sh: core's layer depends on core only and core never names a stack package (core AGENTS.md, "Layering"; tests/layering.sh takes the stack's package names). The runner already runs every package's piece, so core is unchanged (no kernel suite run: no kernel change).
  - `gitleaks git --pre-commit --staged --redact` (gitleaks 8.30.1), the staged changes only; a finding refuses the commit with each one's file:line, rule and fingerprint, never the value (only those fields read from the JSON report); `.gitleaksignore` and `.gitleaks.toml` read at the repository's root; no gitleaks, or a scan that fails (exit 1, gitleaks' own; findings are 99): one line, the commit goes on. `git config anfs.hook.gitleaks off` turns it off for one repository.
  - Tests: packages/gitleaks/tests/hook.bats, through core's runner in a temp repo with a fake token made at runtime: refused (value never printed), ignored fingerprint passes, history not rescanned, off, no gitleaks, failed scan, a 2s budget. 9/9 ok.
  - Speed: gitleaks itself is about 0.36s (its rules' load, any change); on the extensions repo the whole hook went from about 1.5-1.9s to 1.9-2.2s, so +25% is met only roughly; the test holds an absolute 2s.
  - Spec 2 (every machine has it): not core's to declare; anfs-dximz asks the person which package brings it.
  - Not live yet: the piece's link is made by `ppm install anfs/gitleaks` (a new links: entry), which turns the scan on for every repository here: left for the person's go (anfs-dximz).
