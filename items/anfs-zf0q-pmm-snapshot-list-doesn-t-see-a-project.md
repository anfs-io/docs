---
type: item
id: anfs-zf0q
title: "pmm snapshot list doesn't see a project tart machine's snapshots"
kind: bug
state: ready
unit: machines
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T07:26:25+08:00"}
---

# pmm snapshot list doesn't see a project tart machine's snapshots

## Spec

Seen 2026-12-16 on mbp2 freeing disk: tart held `pmm-mac.vm-mac-snap-{clean,anfs-plain,anfs-base,
clean-27,anfs-base-27,used-27-20261216}` (snapshots of the project machine vm-mac/mac, made with
`pmm snapshot create`), but `pmm snapshot list vm-mac/mac` (in ~/scratch/vm-mac, and `--json`)
printed nothing / `[]`, and no `snapshots/` directory exists under pmm's data for the machine. So
`pmm snapshot remove` can't reach them, and the three macOS 26 ones were deleted with `tart delete`
directly (the person's go). Likely the records are under the pre-0.5 or pre-rename layout
(`mach_rename`/`snap_repath`) or tart snapshots aren't recorded at all. Expected: list shows every
snapshot tart holds for the machine; `pmm` notices tart clones named for a machine it has no record of.
