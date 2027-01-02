---
type: item
id: anfs-wvjlo
title: "ppm list: a SOURCE column, the label of the source a package comes from"
kind: task
state: draft
unit_id: 6uto690puj
tags: [christmas-2026]
name: cafe
created_at: "2026-12-23T02:51:05+08:00"
generated: {by: claude-code, at: "2026-12-23T02:51:04+08:00"}
---

# ppm list: a SOURCE column, the label of the source a package comes from

The person (2026-12-23): `ppm list` now names packages `<org>/<name>` (e.g. `anfs/tsm`), and no
longer shows which of the organisation's sources a package comes from. Add a column with the
source's label (`kernel`, `extensions`, `anfs`: the labels `anfs source ls` shows), so that is not
lost. Packages are still installed by name (`ppm install anfs/tsm`); the column is information.
Also in `ppm list --json` and the completion's descriptions where they show a package; the ui's
packages page gets it from the same RPC (CLI then ui).
