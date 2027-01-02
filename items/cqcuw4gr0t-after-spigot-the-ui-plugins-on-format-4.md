---
type: item
id: cqcuw4gr0t
title: "After spigot: the ui plugins on format 4, the sdk's openrpc re-exported, repo show --new"
kind: task
state: draft
unit_id: docs-cleanup
name: nomad
created_at: "2027-01-02T11:42:21+08:00"
generated: {by: claude, at: "2027-01-02T11:42:22+08:00"}
---

# After spigot: the ui plugins on format 4, the sdk's openrpc re-exported, repo show --new

## What

Found by spigot's build (43zj1tmiuo), 2027-01-02: the ui plugins are neither updated nor tested on format 4 and index schema 20; the sdk's openrpc is not re-exported; wsm repo show --new still writes .anfs/id (retire it with dsm's fallback).
