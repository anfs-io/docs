---
type: item
id: anfs-9zu7
title: "anfs list right after anfs install or implode misses a source's rows until later"
kind: bug
state: dropped
unit_id: g3hz3eprph
created_at: "2026-12-16T20:27:16+08:00"
closed_at: "2026-12-16T22:00:27+08:00"
generated: {by: claude-code, at: "2026-12-16T20:14:43+08:00"}
---

# anfs list right after anfs install or implode misses a source's rows until later

## Spec

Found by anfs-khyn's lifecycle run 3: `anfs list` right after `anfs install lc-base` (and after
implode and reinstall) showed no lcuser rows; minutes later it did. Thought to be a list or
registry cache that install and implode do not invalidate.

## Log

### 2026-12-16

- state: ready → dropped (claude-code)
Not fixed: no such cache in core (f84ad45..3b39a7d). `anfs list` (stack_list) reads the lists,
each source's `stacks/` and the records under `~/.local/state/anfs/stacks` fresh on every run;
the only list cache, `~/.cache/anfs/lists/<tool>/<command>.tsv`, is completion's: `anfs list`
writes it and never reads it, and `anfs implode` deletes `~/.cache/anfs`. A row for
`lcuser/lc-base` is printed from the record alone even with lcuser unlisted, so no lcuser row at
all means the record was not written yet and lcuser was not a listed source then: the install was
still running when the check ran, or user.yml did not list lcuser (with anfs-ymo3's lost link).
Off-VM in a temp HOME the list shows lcuser at once. **Needs:** the run's own output of that step
(the check's `anfs list`, and the `anfs install lc-base` step's end time and exit) from Sapphire's
`$out`, then a cause.

### 2026-12-16 (run 4)

Cause found: not anfs's. The lifecycle check ran `anfs list | grep -Eq "^lcuser/lc-base…"` under
the guest PREAMBLE's `set -o pipefail`; grep -q exits at the match, `anfs list` dies of SIGPIPE
(141), and the pipeline fails though the row was there. Fixed in the script (anfs-dev 7d5c16e,
dev 0.1.31: capture, then grep the string; anfs-khyn). Dropped.
