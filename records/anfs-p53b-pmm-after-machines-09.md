---
type: item
id: anfs-p53b
title: "pmm, after machines/09"
kind: task
state: draft
unit_id: vyc5p2ov6a
name: shovel
created_at: "2026-12-15T19:32:15+08:00"
---

# pmm, after machines/09

**pmm, after machines/09** (2026-12-15):
- a writable share for an agent's logs out of a machine (09's scope, not built: volumes are 9p
  and writable unless `:ro`, so it may be only documentation);
- `pmm run --user-data <file>` (only pmm.yml/machine.yml take it now);
- `pmm show` has no seed field (instance-id, seed path): left out while live-fixes changed
  show;
- the ISO catalog cannot read SHA512SUMS, so Debian's cloud image sums are pinned by hand (and
  `iso catalog update debian-13-generic` finds releases but no sums);
- snapshot.sh does not copy a machine's seed: `mach_seed` writes it again from the recorded
  instance-id at the next up (works; a snapshot could keep it instead);
- the plain `tests/e2e debian` now runs on the cloud image; `debian-13-netinst`/`fedora-44-netinst`
  have no real-boot run of their own since the rename (same resources as before);
- amd64 cloud images not booted (no amd64 host).
