---
type: item
id: anfs-qw88
title: "anfs config set refuses core's settings when a user layer's anfs.env replaces core's"
kind: bug
state: ready
unit: config
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T14:28:10+08:00"}
---

# anfs config set refuses core's settings when a user layer's anfs.env replaces core's

Found 2026-12-17 on mbp2: `anfs config set ANFS_REPORT_TO=...` → "ANFS_REPORT_TO is not a anfs
setting", because `~/.config/anfs/anfs.env` is rjayroach/anfs's (a layer's anfs.env replaces
core's whole, AGENTS.md "Configuration") and that copy lacks lines core's has (ANFS_REPORT_TO,
ANFS_LINGER, ...). So the declared names depend on how current a person's copy is. Fix: the
declared settings are the union of every installed layer's anfs.env (core's included), or `set`
takes core's declaration as the floor; and `ppm check`/`anfs config list` say when a layer's copy
lacks names core declares. Worked around by appending the line to anfs.local.env by hand.
