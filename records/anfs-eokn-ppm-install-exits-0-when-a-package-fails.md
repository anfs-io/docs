---
type: item
id: anfs-eokn
title: "ppm install exits 0 when a package fails"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T07:40:51+08:00"
closed_at: "2026-12-16T08:14:48+08:00"
generated: {by: claude-code, at: "2026-12-16T07:40:51+08:00"}
---

# ppm install exits 0 when a package fails

## Spec

Seen by LGAT's solana-spike on Sapphire (2026-12-16): `ppm install -y solana` printed "Installed 1 of 2 packages" and exited 0, so `pmm provision` reported success on every failed attempt. cmd_install ends with `[[ … ]] || anfs_next`. anfs-p81v made a stack install fail on a failed resource and anfs-2y2l marks a failed package; check ppm install's own exit too: any package failed is exit 1.

## Log

### 2026-12-16

- state: ready → done (claude-code): ppm install returns 1 when any package failed (after next:), the others still installed; layered-deps.bats asserts the exit, manifest.bats's invalid-links test expected the old 0. core@e449c21 (ppm 0.12.1).
