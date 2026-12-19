---
type: item
id: anfs-3pzz2
title: "cim openbao verify: an automounted NFS path reads as autofs (findmnt's first line)"
kind: bug
state: ready
unit: deploy
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T14:45:30+08:00"}
---

# cim openbao verify: an automounted NFS path reads as autofs (findmnt's first line)

Found restoring node2's lab (anfs-m8dwu, 2026-12-19). `cim verify` on openbao fails: "snapshots:
/mnt/nas/snapshots/openbao is on autofs". With x-systemd.automount the path carries two mounts,
systemd-1's autofs underneath and 10.41.0.20:/mnt/tank/snapshots (nfs4) on top; `findmnt -no
FSTYPE -T` prints "autofs\nnfs4" and the check reads the first line. It passed on 12-18 only
because apply's own `mount` had mounted it; after a boot the automount is listed first.

Fix: read the last line of findmnt (the mount on top), or `stat -f -c %T` (nfs), after touching
the path so the automount fires; a test with both lines.
