---
type: item
id: anfs-is1v
title: "pmm hides tart list's failure: snapshots vanish while a tart machine runs"
kind: bug
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T01:55:11+08:00"
closed_at: "2026-12-24T18:02:25+08:00"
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

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-24: done (kernel 5a4db72a). `_tart_names` reads `tart list --source local --quiet`
  and dies with tart's own message when it fails; every caller (tart_exists, the image's VMs,
  a machine's VMs, mach_snapshots, remove and its plan, rename, implode, tart_rm) reads it whole
  and stops, never `|| true` through a pipe. `macos_limit` needs the full listing (Running):
  when it fails pmm warns that it cannot count the guests and goes on (tart run refuses one too
  many itself). The unused `_tart_state` is gone. Tests (tart.bats, the stub's list takes
  `--quiet` and fails on `.fail-list`/`.fail-list-quiet`): snapshots listed while the full
  listing fails; snapshot list, remove, reset, remove and show stop on a failed listing and
  delete nothing. Not seen on a real tart: whether `--quiet` stays clean while a guest runs is
  the item's own observation (2026-12-16); the next real run shows it.
