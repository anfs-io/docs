---
type: item
id: anfs-sjx2u
title: "rsm fact list: a release window's facts passed to jq as arguments, past ARG_MAX (vrm gate stops)"
kind: bug
state: done
unit_id: rrj1q1u17g
name: spark
created_at: "2026-12-29T15:10:20+08:00"
closed_at: "2026-12-29T15:13:24+08:00"
generated: {by: claude, at: "2026-12-29T15:10:21+08:00"}
---

# rsm fact list: a release window's facts passed to jq as arguments, past ARG_MAX (vrm gate stops)

`vrm gate anfs` for 0.52.0 stopped: `rsm: line 357: /usr/bin/jq: Argument list too long`, then
`rsm fact list release-notes failed`. `_rs_gather` handed the previous window's facts (`$pf`) and
report (`$prev`) to jq with `--argjson`; a release's window (523 kernel commits, 2273 in all) is
past the kernel's ARG_MAX. Fix: the two go to jq as files (`--slurpfile`). Test: run.bats, a jq on
PATH that refuses a JSON argument over 1000 bytes, with the misses scenario.

## Log

### 2026-12-29

- state: ready → done (claude)
- fixed: kernel ac1775f3 (rsm 32/32; the new test fails before); rsm fact list release-notes on 0.52.0's window: 2273 commits in 100 s, exit 0.
