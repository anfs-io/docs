---
type: item
id: anfs-bc22
title: "a from: image ignores build.disk"
kind: bug
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T07:40:51+08:00"
closed_at: "2026-12-16T08:15:11+08:00"
generated: {by: claude-code, at: "2026-12-16T07:40:51+08:00"}
---

# a from: image ignores build.disk

## Spec

Reported by LGAT's solana-spike (2026-12-16, never filed): an image with `from:` and `build: {disk: 80G}` got its parent's disk size; it had to become a root copy to get 80G. Expected: a child's build.disk grows its overlay (qemu-img resize on the overlay + growpart in the guest), or validate says it is ignored.

## Log

### 2026-12-16

- state: ready → done (claude-code): A from: image's own build.disk resizes its overlay (qemu-img resize) before its build's boot; cloud-init's growpart and resizefs grow the root there. None keeps the parent's size; a smaller one fails; an ISO-installed image gets a note. Test in image-build.bats; AGENTS.md's Images. Verified on mbp2: from: debian-13 with build.disk 30G built in 20s with / at 30G, and a machine on it had a 30G root. core@7ec1437 (pmm 0.10.1).
