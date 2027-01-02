---
type: item
id: anfs-zf0q
title: "pmm snapshot list doesn't see a project tart machine's snapshots"
kind: bug
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T07:26:25+08:00"
closed_at: "2026-12-24T18:02:27+08:00"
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

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-24: done (kernel 5a4db72a, with anfs-is1v). The cause was anfs-is1v: vm-mac/mac was
  running, tart's full listing failed, and pmm read that as no VMs. The names matched
  (`pmm-mac.vm-mac-snap-*` is `tart_vm vm-mac/mac`), and a tart snapshot never has a
  `snapshots/` directory (it is a clone). Now: snapshot list reads the names with `--quiet`;
  a machine's VMs are matched as text (`tart_machine_vms`: `pmm-m.a` is not `pmm-mXa`'s), and
  `pmm list` warns about the VMs tart holds named for a machine pmm has no record of
  (`tart_unrecorded`: `pmm-<flat>[-snap-*]`, not the images' `pmm-image-*`): "tart holds VMs
  named for machines pmm has no record of: ... (tart delete <vm> removes one)". Tests in
  tart.bats.
