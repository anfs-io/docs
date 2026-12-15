---
type: item
id: anfs-bc22
title: "a from: image ignores build.disk"
kind: bug
state: ready
unit: machines
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T07:40:51+08:00"}
---

# a from: image ignores build.disk

## Spec

Reported by LGAT's solana-spike (2026-12-16, never filed): an image with `from:` and `build: {disk: 80G}` got its parent's disk size; it had to become a root copy to get 80G. Expected: a child's build.disk grows its overlay (qemu-img resize on the overlay + growpart in the guest), or validate says it is ignored.
