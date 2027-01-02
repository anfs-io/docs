---
type: item
id: anfs-sezza
title: "Start on a ready item: the ui's button wakes the coordinating session, as an approval typed in chat"
kind: plan
state: draft
unit_id: 65cb1y2n5d
blocked_by_ids: [anfs-nvjor]
name: mink
created_at: "2026-12-19T13:04:00+08:00"
generated: {by: claude-code, at: "2026-12-19T13:03:59+08:00"}
---

# Start on a ready item: the ui's button wakes the coordinating session, as an approval typed in chat

The person (2026-12-19): on an item whose state is `ready`, a **Start** button in the ui. Clicking
it is the same as typing the go-ahead in the coordinating agent's chat: that session is told and
starts the work (today: a subagent with the item's brief).

1. **The request is recorded:** POST → dsm writes `start: {by, at}` onto the item (a commit
   with `Dsm-Item:`), then emits `item.start_requested` on the bus. Git is the truth; the event
   is the trigger (the same shape as anfs-nvjor's answers).
2. **The session is woken:** the coordinating session keeps one background command running,
   `dsm watch --start [--source S]` (built on anfs-nvjor's `dsm wait`), which exits with
   the item's id when a start is requested; the harness wakes the agent, which reads the item and
   starts it, then re-arms the watch. Which session coordinates a source is recorded (the latest
   to arm the watch); with none armed, the ui says "no session is listening" rather than
   pretending.
3. **The ui:** Start only on `ready` items without a pending start; after the click it shows
   requested → picked up (by which session) → the item's progress from git, live.
4. **Who may press it:** only operators (anfs-3u87v's ANFS_UI_OPERATORS). Until auth lands,
   any tailnet viewer could start work: the button stays off behind a setting until 3u87v's
   identity is in.
5. Not autonomous dispatch (paused until the sandbox): a person presses Start each time, and the
   agent works exactly as it does after an approval in chat.
