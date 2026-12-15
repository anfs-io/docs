---
type: item
id: anfs-is1v
title: "pmm hides tart list's failure: snapshots vanish while a tart machine runs"
kind: bug
state: ready
unit: machines
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T01:55:10+08:00"}
---

# pmm hides tart list's failure: snapshots vanish while a tart machine runs

## Spec

Found 2026-12-16 (the clean macOS 27 VM): while `vm-mac/mac` runs, `tart list` fails (`"image info
--plist ~/.tart/vms/pmm-mac.vm-mac/disk.img" failed ... Resource temporarily unavailable`), and
`_tart_names` (core/packages/pmm/home/.local/lib/pmm/tart.sh:43) swallows it: `pmm snapshot list`
prints nothing and exits 0; `tart_exists` and `pmm snapshot remove` read the same list and likely
misjudge too. Fix: read names with `tart list --quiet` (or the `~/.tart/vms` directory), which still
works, and never hide a failed listing (say it, exit non-zero). Test with a stubbed `tart` whose
`list` fails as above.
