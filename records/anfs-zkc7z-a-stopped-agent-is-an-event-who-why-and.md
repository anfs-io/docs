---
type: item
id: anfs-zkc7z
title: "A stopped agent is an event: who, why, and what it was doing; a stall seen before the stop"
kind: plan
state: draft
unit_id: 65cb1y2n5d
name: latte
created_at: "2026-12-27T12:06:51+08:00"
generated: {by: claude-code, at: "2026-12-27T12:06:42+08:00"}
---

# A stopped agent is an event: who, why, and what it was doing; a stall seen before the stop

The person (2026-12-27): agents that hung during cim's development were cut down by hand, and why
they hung is now a reconstruction (mayfly, anfs-nxnc8: "as I read it"), because nothing recorded
it. When an agent is stopped, the bus should carry it, so a later search can say why.

## What exists today (checked 2026-12-27)

- `wsm event ls` over 30 days: tests, leases, questions, messages, runs (`run.failed`), reports,
  releases; **no event for a session or subagent stopped, killed or removed**.
- `agm session remove` (a headless session and its processes) takes no reason and emits nothing.
- The harness's hooks: agm registers Claude Code's `Stop`, never `SubagentStop`; a coordinator
  stopping its subagent (the harness's task stop) leaves no trace in anfs.

## Spec

- **A stop is an event**: `agent.stopped` (or the grammar's name) with who stopped it (the person,
  a coordinator, a breaker, a timeout), the reason given, the space and job, how long it ran, and
  what it was doing when stopped: its last command and how long that had run (a `ssh` running 40
  minutes says it all), its last tool call.
- **Every way of stopping emits it**: `agm session remove --reason <text>` (the reason asked under
  `-i`, recorded either way), the harness's subagent stop through a `SubagentStop` hook, a
  breaker's or a timeout's stop.
- **A stall is seen before the stop**: an agent whose one command has run past a limit (agm's
  presence notes already see its edits and starts) emits `agent.stalled` with the command, so the
  person or the coordinator sees "waiting on ssh to node2 for 12 minutes" instead of silence.
- **Searchable**: `wsm event ls --type agent.stopped`, and the ui's Events page; a coordinator
  stopping a subagent records its reason in the same event.
