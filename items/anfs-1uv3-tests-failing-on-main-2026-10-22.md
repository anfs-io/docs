---
type: item
id: anfs-1uv3
title: "Tests failing on main (2026-10-22)"
kind: bug
state: draft
unit: stacks
tags: [sources]
created: 2026-10-22
---

# Tests failing on main (2026-10-22)

**Tests failing on main (2026-10-22):** stack `op/tests/ssh-hook.bats` 25, 31, 34, 35 and
`tailscale/tests/tsm.bats` 61; user `pjm/tests/pjm.bats` 12 ("dispatch sends only what is
ready"). Found by linker/02 and ovm/01; not caused by them.
