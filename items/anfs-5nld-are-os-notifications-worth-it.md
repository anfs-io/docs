---
type: item
id: anfs-5nld
title: "Are OS notifications worth it?"
kind: idea
state: draft
unit: agents
tags: [toolkit]
created: 2026-10-24
generated: {by: claude-code, at: "2026-12-15T19:57:06+08:00"}
---

# Are OS notifications worth it?

**Are OS notifications worth it?** (06c, 2026-10-24): anfsd's notify sink chose osascript, but no notification ever showed, either for a real `approval.requested` (host scope, to person, 20:30Z) or for a test `osascript` from a shell; osascript exits 0 even when macOS suppresses it (Script Editor's notifications off). The person often works from a remote Mac, where a local notification doesn't reach them anyway. First decide whether notifications are useful at all (and on which channel: local, ntfy or a phone via `ANFSD_NOTIFY_CMD`, the status line, the inbox line); then, if kept: a log line per notification sent and per drop (with the reason), `anfs bus notify-test` through the running anfsd, and terminal-notifier preferred and documented. Until then `ANFSD_NOTIFY=off` is a fine default.
