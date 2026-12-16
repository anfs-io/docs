---
type: item
id: anfs-u4nx
title: "anfs work rm refuses a job over Claude Code's empty .claude/.cc-writes"
kind: bug
state: ready
unit: dev-source
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T08:18:28+08:00"}
---

# anfs work rm refuses a job over Claude Code's empty .claude/.cc-writes

## Spec

Sapphire 2026-12-16: `anfs work rm fix-r-20261025-1` refused with "files … in no worktree"; the only such file was an empty `.claude/.cc-writes` directory Claude Code leaves behind. It needed `-f -y`. Expected: empty directories (and harness scratch like `.claude/.cc-writes`) don't count as files in no worktree.
