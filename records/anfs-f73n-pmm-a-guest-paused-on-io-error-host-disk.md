---
type: item
id: anfs-f73n
title: "pmm: a guest paused on io-error (host disk full) hangs provision and ssh silently"
kind: bug
state: draft
unit_id: vyc5p2ov6a
name: camp
created_at: "2026-12-16T07:14:12+08:00"
generated: {by: claude-code, at: "2026-12-16T07:14:04+08:00"}
---

# pmm: a guest paused on io-error (host disk full) hangs provision and ssh silently

## Spec

Found 2026-12-16 verifying anfs-xvox's step 0 (a fresh `vm-bugs/bugs` on core/debian-13, mbp2).
The host's disk filled up (460 GiB, 311 MiB free) while the guest's qcow2 grew during
`anfs install chorus`. qemu paused the guest: QMP `query-status` said `{"status": "io-error",
"running": false}`. Nothing in pmm noticed:

- the provision step's ssh just waited (no output for ~15 minutes, no error); a new `ssh` got no
  banner; the serial log showed nothing; the qemu process sat at 0% CPU;
- `pmm list` still said the machine ran.

Only `pmm remove` ended it (the step then said `failed (exit 255)`).

Expected: pmm knows a machine qemu has stopped (QMP `query-status`, or its `STOP`/`BLOCK_IO_ERROR`
events): `pmm list`/`pmm ps` say `paused (io-error: the host's disk is full?)`, a provision step or
an `exec` waiting on that guest fails with that reason instead of hanging, and `pmm up` checks the
host's free space against the machine's `disk:` (a warning when the disk could not grow to it).
