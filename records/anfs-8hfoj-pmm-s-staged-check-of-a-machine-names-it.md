---
type: item
id: anfs-8hfoj
title: "pmm's staged check of a machine names it by its temp copy (.dir4-<name>): every commit of it fails"
kind: bug
state: done
unit_id: vyc5p2ov6a
name: clove
created_at: "2026-12-30T13:30:17+08:00"
closed_at: "2026-12-30T15:14:02+08:00"
generated: {by: claude, at: "2026-12-30T13:30:18+08:00"}
---

# pmm's staged check of a machine names it by its temp copy (.dir4-<name>): every commit of it fails

Found in talc (anfs-xd0jk), 2026-12-30: a comment-only change to lgat-io/.anfs's `machines/lgat-solana/machine.yml` and its provision script is refused by core's pre-commit (`pmm git check pre-commit`):

```
machines/lgat-solana  name     fail  name: '.dir4-lgat-solana': lowercase letters, digits, . _ - ...
machines/lgat-solana  volumes  fail  volumes: '${ANFS_SOURCES_HOME}/lgat/anfs' is a named volume ...
```

The name rule reads the staged copy's temporary directory (`.dir4-<name>`), not the machine's name: every commit touching a machine fails. (`pmm validate lgat/lgat-solana` on the work tree has no name row; its volumes fail is lgat's, a variable in a volume path.) The lgat edit (lgat/txtx for anfs/txtx) is left uncommitted in lgat/.anfs until this is fixed.

## Log

### 2026-12-30

- state: draft → done (claude)
- Fixed in kernel 34b6a5d6 (ff-merged to main, not pushed): mach_instance named a checkout's .dir<n> origin <origin>-<name>; a .dir origin is now named as the local one is (its directory or name:), is no source, and has its name above an installed source's (no shadow warn). Test: pmm sources.bats 'a checkout's machine'. lgat's staged lgat-solana now has no name row; its commit still fails on its own rules: volumes '${ANFS_SOURCES_HOME}/lgat/anfs' and image 'solana-dev' (lgat's sources are explicit: a bare name does not resolve; lgat/solana-dev would). Left uncommitted, for the person.
