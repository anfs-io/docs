---
type: item
id: anfs-2erw
title: "anfs report list shows nothing for a chorus project target (reads BACKLOG.md's headings)"
kind: bug
state: done
unit_id: remote-agents
created_at: "2026-12-16T02:02:04+08:00"
closed_at: "2026-12-20T09:15:11+08:00"
generated: {by: claude-code, at: "2026-12-16T02:01:42+08:00"}
---

# anfs report list shows nothing for a chorus project target (reads BACKLOG.md's headings)

## Spec

Found while fixing [anfs-yanr](anfs-yanr-anfsd-s-report-sink-still-writes-backlog.md) (core
6338d93). With ANFS_REPORT_TO a file in a chorus format-2 project, reports are items
(`items/<id>-<slug>.md`, `report:` their r-id), and the file (BACKLOG.md) is a stub. `anfs report
list` (`_anfs_report_file_entries` in core's `lib/anfs/report.sh`) still reads the file's
`## r-<date>-<n>` headings, so it lists nothing there.

Expected: for a chorus target, list reads this host's records (`$ANFS_STATE_HOME/reports/<space
id>/`), or the project's items with `report:`, each one's state judged as `status` does.
`report check`'s file row and `new -n`'s "shown in <file>" say the file too.

## Log

### 2026-12-20

- state: ready → done (human:robertroach)
