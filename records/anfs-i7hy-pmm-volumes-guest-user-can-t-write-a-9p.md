---
type: item
id: anfs-i7hy
title: "pmm volumes: guest user can't write a 9p share (uid mismatch)"
kind: bug
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T07:40:51+08:00"
closed_at: "2026-12-16T08:15:10+08:00"
generated: {by: claude-code, at: "2026-12-16T07:40:51+08:00"}
---

# pmm volumes: guest user can't write a 9p share (uid mismatch)

## Spec

Seen by LGAT's solana-spike on Sapphire (2026-12-16): lgat-solana mounts `~/spaces/lgat:/workspace`; host files are uid 501, the guest user pmm is uid 1000; qemu's 9p uses `security_model=none` with no uid mapping (core pmm qemu.sh ~132), so `touch /workspace/.probe` is Permission denied for pmm (root can, files land owned by the host user). `access=any` didn't help. Expected: a machine with volumes can write them as its user: give the guest user the host user's uid at first boot (cloud-init default_user uid, pmm's seed_user_data) when volumes are declared, or virtiofs with uid mapping; document it.

## Log

### 2026-12-16

- state: ready → done (claude-code): A cloud image's machine with volumes gets the host user's ids in its seed: users: uid, and a bootcmd once per instance (cloud-init-per instance pmm-volume-ids, before sshd) that usermods the build's user and groupmods its group when the gid is free (macOS's 20 is Debian's dialout: kept); a taken uid is left and logged; tart and root untouched; not virtiofs (no virtiofsd for qemu on macOS). Tests in user-data.bats (seed content, the bootcmd's script against a stubbed guest); AGENTS.md's pmm section and pmm help user-data. Verified on mbp2: a debian-13 child machine with ./work:/workspace came up as uid 501, touch /workspace/probe worked, the file the host user's. core@89e7612 (pmm 0.10.0).
