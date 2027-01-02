---
type: item
id: anfs-1n1n1
title: "pmm's hypervisor seam: a driver per engine (QEMU, tart) inside pmm, at its next engine change"
kind: task
state: draft
unit_id: vyc5p2ov6a
name: raccoon
created_at: "2026-12-28T11:07:44+08:00"
generated: {by: claude-code, at: "2026-12-28T11:07:36+08:00"}
---

# pmm's hypervisor seam: a driver per engine (QEMU, tart) inside pmm, at its next engine change

From [silver (anfs-t11yo)](anfs-t11yo-architecture-review-how-every-tool-fits.md) Q17 (the person,
2026-12-28): pmm's two engines (QEMU, tart) get a seam inside pmm, a driver per engine chosen
once, not adapter packages, until a third engine is asked for (Proxmox, a cloud's VMs).

- Today `img_backend` and `== tart` re-choose the engine in about 14 files (`machine.sh` 19,
  `snapshot.sh` 10, `registry.sh` 9); `image-validate.sh`'s closed `qemu|tart`.
- Done at pmm's next change to engine code, not as a job of its own (Q9's seam rule).
