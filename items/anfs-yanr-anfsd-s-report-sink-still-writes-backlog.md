---
type: item
id: anfs-yanr
title: "anfsd's report sink still writes BACKLOG.md (format 1) into the docs repo"
kind: bug
state: ready
unit: remote-agents
created: 2026-12-15
generated: {by: claude-code, at: "2026-12-15T21:07:53+08:00"}
---

# anfsd's report sink still writes BACKLOG.md (format 1) into the docs repo

## Spec

Found 2026-12-15 on Sapphire (asked over Remote Control by mbp2's session): its docs clone had 2
unpushed commits, both by anfsd's report sink (anfs-io/runtime `go/internal/sink`: "renders the
report records into the report file (BACKLOG.md as a view)", then commits):
`26faa91 BACKLOG: r-20261215-1 noted (anfsd)` (+185) and `3f304aa BACKLOG: r-20261215-3 filed: bus
test from sapphire (anfsd)` (+135). Since chorus format 2 (2026-12-15) BACKLOG.md is a stub
pointing at `items/`; the sink rewrites it as the old view, on every host whose `ANFS_REPORT_TO`
is the docs repo's BACKLOG.md, and each host's commits then conflict with the others' and with
`items/`.

Fix (runtime + core): the sink writes a report as a format-2 item: `items/<prefix>-<id>-<slug>.md`
through chorus's format (kind bug, state ready, `aka: [r-YYYYMMDD-N]`, `issue:` when on GitHub,
the report's fields as its Spec), a status change as the item's `state:` and a log line; one
commit per change with `Chorus-Item: <id>`. The report file target stays for a person's own
markdown file outside a chorus project. With the one bus (anfs-l00k), only the host that owns
the docs clone (the hub, or the project's home) should write and commit; the others' reports
arrive as `report.filed` events.

Interim: on hosts other than the hub, point `ANFS_REPORT_TO` at a file outside the docs repo.
Sapphire's two commits are redundant (r-20261215-1 is anfs-xx2m; r-20261215-3 was the bus test):
drop them there with `git reset --keep origin/main`. Also seen: `anfs config get ANFS_REPORT_TO`
says "not a anfs setting" although core's anfs.env declares `#ANFS_REPORT_TO=github` (a user
layer's anfs.env replacing core's?).
