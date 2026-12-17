---
type: item
id: anfs-3oay
title: "pmm installer kinds: the seam, the serial console socket, validate"
kind: plan
state: ready
unit: machine-images
priority: 1
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T20:12:42+08:00"}
---

# pmm installer kinds: the seam, the serial console socket, validate

From anfs-wvhe's evaluation, its recommendations accepted by the person 2026-12-17 (yes to all
six). The design, sources and caveats are there and in its research file; this is one of its
follow-ups.

Core/pmm: `installer: <kind>` in image.yml (a root image with media and no answer file), found at
`$PMM_CONFIG_HOME/installers/<kind>` then pmm's own dir, verbs `check`, `fingerprint`, `run`
(provisioner-shaped), `ANFS_INSTALL_*` (the VM's QMP socket, serial socket, the guest's address
when known, the image dir, a work dir, the vars), in the build key through `fingerprint`;
`validate` checks the kind. The serial console becomes a chardev socket whose log is still kept
(`qemu_argv_io`). Tests in pmm's suite (stubs); the real proof is anfs-j00a (stack/truenas) on node2.
