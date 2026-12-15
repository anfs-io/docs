---
type: item
id: anfs-i7hy
title: "pmm volumes: guest user can't write a 9p share (uid mismatch)"
kind: bug
state: ready
unit: machines
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T07:40:51+08:00"}
---

# pmm volumes: guest user can't write a 9p share (uid mismatch)

## Spec

Seen by LGAT's solana-spike on Sapphire (2026-12-16): lgat-solana mounts `~/spaces/lgat:/workspace`; host files are uid 501, the guest user pmm is uid 1000; qemu's 9p uses `security_model=none` with no uid mapping (core pmm qemu.sh ~132), so `touch /workspace/.probe` is Permission denied for pmm (root can, files land owned by the host user). `access=any` didn't help. Expected: a machine with volumes can write them as its user: give the guest user the host user's uid at first boot (cloud-init default_user uid, pmm's seed_user_data) when volumes are declared, or virtiofs with uid mapping; document it.
