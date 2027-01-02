---
type: item
id: anfs-yb6ke
title: "anfs bus restart anfsd said restarted, but anfsd stayed stopped until anfs bus start"
kind: bug
state: draft
unit_id: ov6mkzcl1q
tags: [fleet]
name: theta
created_at: "2026-12-23T10:44:05+08:00"
generated: {by: claude-code, at: "2026-12-23T10:44:05+08:00"}
---

# anfs bus restart anfsd said restarted, but anfsd stayed stopped until anfs bus start

2026-12-23T02:42:51Z, right after a new build was copied over `~/.local/share/anfsd/dev/anfsd`:
`anfs bus restart anfsd` printed "anfsd: restarted"; the log's last line was "stopped (56 shipped
since start)", no start followed, and `anfs bus status` showed anfsd stopped (the ui's pages under
/anfs then answered 404). `anfs bus start anfsd` started it at once. Expected: restart waits for
the new process to be up (or says it failed).
