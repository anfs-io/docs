---
type: item
id: anfs-hsj3
title: "anfs report status/close only look in reports/host, not an older scope's records"
kind: bug
state: done
unit_id: rrj1q1u17g
created_at: "2026-12-16T08:16:43+08:00"
closed_at: "2026-12-16T18:07:49+08:00"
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

## Log

### 2026-12-16

- state: ready → done (claude-code)
- Built (claude-code): core 6d7f8eb, core/anfs 0.38.2. status, close, reopen and note find the
  record in this scope's directory, else in any other scope's under `reports/` (moved into this
  one, once, saying so), else a section of the file written before the records (made its record,
  once, saying so; `Status: open` added when it had none). show reads records only (a section may
  be another host's). report.bats: 50 pass, two new (older scope; text-only section closed).
- r-20261025-1 (psm install without -y) filed as its own bug: anfs-avjd.
