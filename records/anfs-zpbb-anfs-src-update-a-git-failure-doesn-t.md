---
type: item
id: anfs-zpbb
title: "anfs src update: a git failure doesn't name its source"
kind: bug
state: done
unit_id: 88snwjneq8
created_at: "2026-12-16T07:58:24+08:00"
closed_at: "2026-12-24T17:52:07+08:00"
generated: {by: claude-code, at: "2026-12-16T07:58:24+08:00"}
---

# anfs src update: a git failure doesn't name its source

## Spec

Seen on Sapphire 2026-12-16: `anfs src update` printed two git errors (`sign_and_send_pubkey: signing failed ... communication with agent failed`, `Permission denied (publickey)`: the 1Password ssh agent dropping a request) without naming which source failed; afterwards every source was level with origin, so it was transient, but the person can't tell what to retry. Expected: each failure on a line naming the source (`<alias>: fetch failed: <git's last line>`), counted in the summary, exit 1.

## Log

### 2026-12-24

- state: ready → done (claude-code): kernel 16ee82b: a failed clone or update says '<source>: clone|update failed: <git's line>' (ssh's own line before git's 'Could not read'), source update ends 'Not updated (failed, N sources): ...', exit 1; test in packages/core/tests/source-update.bats
