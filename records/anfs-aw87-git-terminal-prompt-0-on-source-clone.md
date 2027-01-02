---
type: item
id: anfs-aw87
title: "GIT_TERMINAL_PROMPT=0 on source clone and update"
kind: bug
state: done
unit_id: shqle1y94k
created_at: "2026-12-17T16:50:04+08:00"
closed_at: "2026-12-24T17:44:26+08:00"
generated: {by: claude-code, at: "2026-12-17T16:49:50+08:00"}
---

# GIT_TERMINAL_PROMPT=0 on source clone and update

## Spec

From the ponytail audit, anfs-gvlp (anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-core.md, finding core 3; filed by the person's go, 2026-12-17). Priority P3. Read the finding in that attachment first.

## Log

### 2026-12-24

- state: ready → done (claude-code): kernel 0a767f7: GIT_TERMINAL_PROMPT=0 on anfs_repo_clone's clone, anfs_repo_update's fetch and _gitsrc_ref_update's tag fetch; test in packages/core/tests/repo.bats (a git wrapper records it)
