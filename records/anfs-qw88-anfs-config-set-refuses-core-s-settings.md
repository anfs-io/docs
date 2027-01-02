---
type: item
id: anfs-qw88
title: "anfs config set refuses core's settings when a user layer's anfs.env replaces core's"
kind: bug
state: done
unit_id: v2w88ouq21
created_at: "2026-12-17T14:28:11+08:00"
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

## Log

### 2026-12-17

Fixed in core@9c3b41f (core/anfs 0.42.1): config.sh's `_anfs_config_layers` reads the linked
`<tool>.env`, then each other installed layer's copy (ppm's `installed/<alias>/<pkg>.yml`), core's
last, from the sources; a name the copy lacks is a setting for set/get/list (FROM `default` for a
commented line, `layer` for an active one nothing loads: get 1, --export leaves it out), and
`config list` notes on stderr which names the copy lacks. The loader (paths.sh) is unchanged.
`ppm check` not touched. config.bats 21/21 (three new layer tests); settings, conf green;
pcm-local-env's varlock test fails on main already (anfs-6622). On mbp2 the hand-written
ANFS_REPORT_TO line in anfs.local.env stays; rjayroach/anfs's anfs.env still lacks core's names
(list says so).
