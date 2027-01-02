---
type: item
id: anfs-dzje
title: "One gh-token helper that follows fnox's prefix rule (GH__GH_TOKEN)"
kind: bug
state: done
unit_id: 9s74kxc69o
created_at: "2026-12-17T16:50:04+08:00"
closed_at: "2026-12-24T17:58:38+08:00"
generated: {by: claude-code, at: "2026-12-17T16:49:51+08:00"}
---

# One gh-token helper that follows fnox's prefix rule (GH__GH_TOKEN)

## Spec

From the ponytail audit, anfs-gvlp (anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-stack.md, finding stack 3; filed by the person's go, 2026-12-17). Priority P3. Read the finding in that attachment first.

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-24: done in extensions 70905dd (git 0.7.0). One helper, `git_gh_env`, a ppm extension of
  anfs/git (`~/.local/lib/ppm.d/git/gh.sh`, `links:` in its package.yml), which `install.sh` and
  `git-account` source from the package (beside them, so a job's checkout runs its own). It
  resolves through anfs/fnox's own wrapper: in a bash of its own it sources `fnox.sh` and runs
  `fnox_wrap gh GH_TOKEN` on a `gh` function that prints what the wrapper exports, so
  `GH__GH_TOKEN` wins over `GH_TOKEN` within a scope and the nearer scope first, as the shell's
  `gh`. `packages/git/tests/gh-token.bats` (7 cases, a stub fnox, gh never run). fnox's
  `wraps.bats` rule against `fnox_wrap` outside fnox now scans the shell's files (its subject),
  not every `.sh`.
