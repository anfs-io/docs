---
type: item
id: anfs-5nld
title: "Are OS notifications worth it?"
kind: idea
state: done
unit_id: 4oxn1ouk65
tags: [toolkit]
created_at: "2026-10-24T14:00:00+08:00"
closed_at: "2026-12-20T06:12:53+08:00"
generated: {by: claude-code, at: "2026-12-15T19:57:06+08:00"}
---

# Are OS notifications worth it?

**Are OS notifications worth it?** (06c, 2026-10-24): anfsd's notify sink chose osascript, but no notification ever showed, either for a real `approval.requested` (host scope, to person, 20:30Z) or for a test `osascript` from a shell; osascript exits 0 even when macOS suppresses it (Script Editor's notifications off). The person often works from a remote Mac, where a local notification doesn't reach them anyway. First decide whether notifications are useful at all (and on which channel: local, ntfy or a phone via `ANFSD_NOTIFY_CMD`, the status line, the inbox line); then, if kept: a log line per notification sent and per drop (with the reason), `anfs bus notify-test` through the running anfsd, and terminal-notifier preferred and documented. Until then `ANFSD_NOTIFY=off` is a fine default.

**Decided:** (the person, 2026-12-20, anfs-hgiui decisions 4 and 8) yes, kept, as a core
capability: one notifier in core (the delivery and the bus reader), off by default, a space's
`rules:` turning on what it wants; the Mac only for now, no phone channel. This item's follow-ups
go with it in anfs-hgiui: a log line per notification sent and per drop (with the reason), a test
through the running daemon, terminal-notifier preferred (osascript exits 0 when macOS suppresses
it), and one notifier where anfsd's sink (`ANFSD_NOTIFY*`) and chorus notify are two today.

## Log

### 2026-12-20

- state: draft → done (claude-code)
