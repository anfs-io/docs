---
type: item
id: anfs-l8k3
title: "pcm ls fails silently when a service's definition is in an inactive source"
kind: bug
state: ready
unit: config
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T16:22:58+08:00"}
---

# pcm ls fails silently when a service's definition is in an inactive source

Found 2026-12-16 converting mbp2 to YAML source lists (anfs-xe2c, core 0dd745a): lgat is inactive;
`twenty` (lgat/containers/twenty) has a volume in ~/.local/share/pcm/volumes. `pcm ls` prints
nothing and exits 1 (`pcm ls -a` works): the bare name `twenty` resolves only through active
sources, and one failed lookup aborts the listing. Expected: a service whose definition is only
in an inactive source is still listed (found by its source's full name, `lgat/twenty`), and a
service with no definition anywhere is listed as such; never a silent exit 1. Check pcm's other
commands (show, up, down, rm by a bare name of such a service) and the same pattern in psm and
pmm (a skill or machine installed from a source that became inactive).
