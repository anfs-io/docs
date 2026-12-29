---
type: item
id: anfs-p1yzv
title: "core's cd.bats fails on main: its probe sources packages/anfs/, where _anfs_cd is not"
kind: bug
state: draft
unit_id: shell-frameworks
name: onion
created_at: "2026-12-24T04:57:35+08:00"
generated: {by: claude-code, at: "2026-12-24T04:56:52+08:00"}
---

# core's cd.bats fails on main: its probe sources packages/anfs/, where _anfs_cd is not

Found building anfs-7lsa5 (claude-code, 2026-12-24): `bats packages/core/tests/cd.bats` fails both
tests on kernel main (3f98a7ae, before anfs-7lsa5, and after it). Every wrapper says `command not
found: _anfs_cd` (exit 127): the probe sources `packages/anfs/home/.config/sh/10-lib/anfs-shell.sh`
and `packages/anfs/home/.config/sh/10-lib/anfs.sh`, and `_anfs_cd` is in
`packages/core/home/.config/sh/10-lib/anfs.sh` now. The fix is the probe's paths (core's), then the
two tests run again; anfs-7lsa5 already made its wsm stub answer `enter` quietly.
