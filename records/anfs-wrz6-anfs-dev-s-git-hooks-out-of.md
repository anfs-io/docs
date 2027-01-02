---
type: item
id: anfs-wrz6
title: "anfs-dev's git hooks out of `~/.config`"
kind: idea
state: draft
unit_id: v2w88ouq21
tags: [toolkit]
name: condor
created_at: "2026-10-22T14:00:00+08:00"
---

# anfs-dev's git hooks out of `~/.config`

**anfs-dev's git hooks out of `~/.config`** (from `../units/config.md`, plan 05's audit,
2026-10-21): hook code is shipped under `~/.config/git/ppm-hooks` (code, not config), and
`ppm install anfs-dev/dev` sets `core.hooksPath` in every source's `.git/config` as a side
effect. Move the hooks to `~/.local/lib/anfs-dev/hooks`; set `hooksPath` only from `anfs hooks
install` (and `anfs work new`). An anfs-dev job.
