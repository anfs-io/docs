---
type: item
id: anfs-g4nx
title: "stack/nfs: _system_sudo, a backup of /etc/exports, remove hooks, the file names"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-17T16:50:04+08:00"
closed_at: "2026-12-24T17:46:24+08:00"
generated: {by: claude-code, at: "2026-12-17T16:49:51+08:00"}
---

# stack/nfs: _system_sudo, a backup of /etc/exports, remove hooks, the file names

## Spec

From the ponytail audit, anfs-gvlp (anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-stack.md, finding stack 2; filed by the person's go, 2026-12-17). Priority P2. Read the finding in that attachment first.

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-24: done in extensions ec5a2c6 (nfs 0.2.0). Each hook calls `_system_sudo` right before
  it needs root, then only `sudo -n` (no terminal: exit 77 with the commands to run). The first
  overwrite keeps `/etc/exports` or `/etc/auto_nfs` as `<file>.pre-ppm`; what the install found
  is recorded in `$XDG_STATE_HOME/nfs/record`, and the new `remove_linux`/`remove_macos` put back
  that: the original, or nothing where there was none; the `auto_master` line and the service only
  when the install added and enabled them (the distro's package enables nfs-kernel-server itself).
  The messages name `exports.example` and `mounts.example`. `packages/nfs/tests/nfs.bats` (9
  cases; sudo, systemctl, exportfs and automount are fakes, the /etc files under a temp dir).
