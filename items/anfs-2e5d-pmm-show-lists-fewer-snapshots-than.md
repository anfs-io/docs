---
type: item
id: anfs-2e5d
title: "pmm show lists fewer snapshots than `pmm snapshot ls`"
kind: bug
state: done
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# pmm show lists fewer snapshots than `pmm snapshot ls`

~~**pmm show lists fewer snapshots than `pmm snapshot ls`**~~ **Done, not reproduced** (2026-12-15,
found in the VM phase): for vm-mac/mac after its adoption under the new project name, `pmm show`
listed `anfs-plain` only; `pmm snapshot ls` and tart both had `anfs-plain` and `clean`. Both read
one function (`mach_snapshots`: tart's VM list for a tart machine), no record; after the fix
`pmm show vm-mac/mac` lists all three (anfs-base, anfs-plain, clean), the record is intact, no
repair needed. The log has the 15:19:45 show and the 15:20:02 `snapshot ls` with nothing between
them; neither is in the person's shell history (an agent's, read with a cut-off?). What could
leave a snapshot behind is fixed: `mach_rename` (the adoption) renames the tart VM and its
snapshots all or none, putting back what it moved when one fails (pmm 0.8.0; project.bats tests
show and snapshot ls agree after adoption, and the failed rename).

