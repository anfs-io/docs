---
type: item
id: anfs-7dsj
title: "macOS machines don't grow APFS after disk: grows the tart disk"
kind: bug
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-15T20:24:26+08:00"
closed_at: "2026-12-24T18:02:31+08:00"
generated: {by: claude-code, at: "2026-12-15T20:24:26+08:00"}
---

# macOS machines don't grow APFS after disk: grows the tart disk

## Spec

Found 2026-12-15 (the macOS 27 test machine): the macos-golden-gate-vanilla:27.2 base leaves ~9G
free of a 41G disk; Homebrew's install of Xcode 27.3's Command Line Tools fails with PackageKit
"There is not enough space available" (shown only as `xcode-select: error: invalid developer
directory`). `disk: 80G` in the machine grows the tart disk (`tart set --disk-size`), but macOS's
APFS container stays the old size: pmm's help says growing the filesystem is the image's job, and
nothing does it for macOS.

Fix: on a tart macOS machine whose disk grew, pmm (first boot / up, over ssh as the bootstrap
user) runs `yes | diskutil repairDisk disk0` then `diskutil apfs resizeContainer <the APFS
container> 0` (find the container from `diskutil list -plist`), once, and says so; or the
anfs-test-macos image does it in a provision step that runs at every first boot. Also: give
anfs-test-macos a default `machine.size`/disk that fits Xcode's tools (60G+), and make install.sh
say "not enough disk space" when the CLT install fails for that reason.

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-15: after `pmm reset` with `disk: 80G`, the macOS 27 guest had already grown its APFS
  container (disk4 on disk1s2: 74.1 GB of 80 GB) with nothing run by hand; the disk is `disk1`, not
  `disk0`. So the APFS step is not needed on macOS 27 (check 26 before dropping it); what remains:
  anfs-test-macos's default disk (60G+) and install.sh naming "not enough disk space".
- 2026-12-24: done. The APFS step is dropped: the image's base is macOS 27
  (macos-golden-gate-vanilla:27.2), which grows its container itself, so 26 needs no check.
  anfs 3cf8a89: `machines/anfs-test-macos` has `disk: 80G` (0.2.2). kernel 9545932f:
  install.sh says a failed Homebrew installer, and when PackageKit's "not enough space" is in
  the install log since the installer started (`ANFS_CLT_LOG`, /var/log/install.log) it says
  "not enough disk space for the Xcode Command Line Tools (N GB free on /...)". Test in
  install-brew.bats. Not run on a real Mac guest (the person's, with anfs-qcky's tart run).
