---
type: item
id: anfs-rdviw
title: "A changed setting announced: a callback for this machine, an event for the fleet (deferred)"
kind: idea
state: draft
unit_id: v2w88ouq21
name: donkey
created_at: "2026-12-31T09:10:54+08:00"
tags: [deferred]
generated: {by: claude, at: "2026-12-31T09:10:55+08:00"}
---

# A changed setting announced: a callback for this machine, an event for the fleet (deferred)

## Why

treetop (anfs-foxoq) Q1, the person (2026-12-31): when a setting changes (`anfs config set ANFS_AGM_REMOTE=off`), what depends on it should follow by itself, not wait for a person to run `agm apply`. Today `config set` writes its local.env and announces nothing. Deferred by the person: to be thought through in detail later.

## What (as discussed, not decided)

- **Local: the callback.** `config set` and `config unset` invoke `setting.changed` (callbacks.sh, as wsm's `space.installed`): synchronous, this machine; agm listens and re-applies the harnesses when one of its keys changes.
- **Fleet-wide: the event.** The same change published as `setting.changed` on the bus: recorded, seen in the ui, heard by the fleet's other machines.
- Both carry the tool, the key and the scope, never the value (a value can be a secret). Built in core for every tool, no per-setting code.
