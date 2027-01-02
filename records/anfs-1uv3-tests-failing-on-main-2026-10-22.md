---
type: item
id: anfs-1uv3
title: "Tests failing on main (2026-10-22)"
kind: bug
state: done
unit_id: g3hz3eprph
tags: [sources]
created_at: "2026-10-22T14:00:00+08:00"
closed_at: "2026-12-17T00:21:40+08:00"
---

# Tests failing on main (2026-10-22)

**Tests failing on main (2026-10-22):** stack `op/tests/ssh-hook.bats` 25, 31, 34, 35 and
`tailscale/tests/tsm.bats` 61; user `pjm/tests/pjm.bats` 12 ("dispatch sends only what is
ready"). Found by linker/02 and ovm/01; not caused by them.

- 2026-12-17: Stale: stack 1password/tests/ssh-hook.bats (8/8, was op's) and tailscale/tests/tsm.bats (35/35) pass on main. pjm.bats belongs to the person's source, not anfs.

## Log

### 2026-12-17

- state: draft → done (claude-code)
