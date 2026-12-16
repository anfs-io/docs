---
type: item
id: anfs-hsj3
title: "anfs report status/close only look in reports/host, not an older scope's records"
kind: bug
state: ready
unit: report
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T08:16:43+08:00"}
---

# anfs report status/close only look in reports/host, not an older scope's records

## Spec

Seen on Sapphire 2026-12-16: `anfs report status r-20261025-1` (and r-20261215-1..3) fails with
"no report r-… in ~/.local/state/anfs/reports/host (a report filed before the records is text
only)", while the records are in `~/.local/state/anfs/reports/tkj76y3nfx/` (an older scope
directory) with `Status: open`. So status, wait and probably close can't reach reports filed under
another scope. Expected: an id is found in any scope directory under `reports/` (ids are unique by
date and number), or the move to `host` migrates old scope directories once, saying so.

Also tracked here: r-20261025-1 (core/psm: `psm install` without `-y` says only "failed" when it
can't prompt; should exit 77 with the command, as the toolkit API's needs-a-terminal rule) is open
with no fix: fix with this or file it as its own bug.
