---
type: item
id: anfs-ugff
title: "ppm upgrade marks a cask failed when brew upgrade exited 0"
kind: bug
state: ready
unit: ppm
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T07:58:24+08:00"}
---

# ppm upgrade marks a cask failed when brew upgrade exited 0

## Spec

Seen on Sapphire 2026-12-16: `ppm upgrade` reported the orca cask (1.4.240 → 1.4.310) as "failed ... brew upgrade exited 0" (24 of 25 upgraded, exit 1). ppm re-asks what's outdated after the batch and calls anything still listed failed; a cask whose version brew reports differently after upgrade (auto-updating apps, `brew outdated --cask` vs installed version string) stays listed. Expected: a cask brew upgraded with exit 0 is `upgraded` (or a distinct `unconfirmed` with brew's reported version), not failed; test with a stubbed brew.
