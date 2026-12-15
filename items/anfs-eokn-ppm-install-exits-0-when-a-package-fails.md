---
type: item
id: anfs-eokn
title: "ppm install exits 0 when a package fails"
kind: bug
state: ready
unit: ppm
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T07:40:51+08:00"}
---

# ppm install exits 0 when a package fails

## Spec

Seen by LGAT's solana-spike on Sapphire (2026-12-16): `ppm install -y solana` printed "Installed 1 of 2 packages" and exited 0, so `pmm provision` reported success on every failed attempt. cmd_install ends with `[[ … ]] || anfs_next`. anfs-p81v made a stack install fail on a failed resource and anfs-2y2l marks a failed package; check ppm install's own exit too: any package failed is exit 1.
