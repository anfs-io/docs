---
type: item
id: anfs-3pzz2
title: "cim openbao verify: an automounted NFS path reads as autofs (findmnt's first line)"
kind: bug
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-19T14:45:32+08:00"
closed_at: "2026-12-24T18:02:27+08:00"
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

## Log

### 2026-12-24

- state: ready → done (claude-code)
- Fixed: extensions fa0b4d9 (cim 0.14.5): the play looks into the snapshots path first (ls -d <path>/., so an automount mounts it) and takes findmnt's last line (the mount on top) for both reads; README says so. Tests: cim.bats's openbao play tests feed findmnt "autofs\nnfs4" (verify and the make-the-directory plan); in the Linux bench they skip (no Ansible venv there, anfs-gmomz), 1/4 openbao tests ran, the rest skip. The proof after a real reboot on node2 (cim service test openbao) is the person's.
