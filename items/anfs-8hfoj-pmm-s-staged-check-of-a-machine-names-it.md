---
type: item
id: anfs-8hfoj
title: "pmm's staged check of a machine names it by its temp copy (.dir4-<name>): every commit of it fails"
kind: bug
state: draft
unit_id: machines
name: clove
created_at: "2026-12-30T13:30:17+08:00"
generated: {by: claude, at: "2026-12-30T13:30:18+08:00"}
---

# pmm's staged check of a machine names it by its temp copy (.dir4-<name>): every commit of it fails

Found in talc (anfs-xd0jk), 2026-12-30: a comment-only change to lgat-io/.anfs's `machines/lgat-solana/machine.yml` and its provision script is refused by core's pre-commit (`pmm git check pre-commit`):

```
machines/lgat-solana  name     fail  name: '.dir4-lgat-solana': lowercase letters, digits, . _ - ...
machines/lgat-solana  volumes  fail  volumes: '${ANFS_SOURCES_HOME}/lgat/anfs' is a named volume ...
```

The name rule reads the staged copy's temporary directory (`.dir4-<name>`), not the machine's name: every commit touching a machine fails. (`pmm validate lgat/lgat-solana` on the work tree has no name row; its volumes fail is lgat's, a variable in a volume path.) The lgat edit (lgat/txtx for anfs/txtx) is left uncommitted in lgat/.anfs until this is fixed.
