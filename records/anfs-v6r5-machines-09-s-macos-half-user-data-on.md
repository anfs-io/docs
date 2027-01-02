---
type: item
id: anfs-v6r5
title: "machines/09's macOS half: user_data on tart machines"
kind: idea
state: draft
unit_id: vyc5p2ov6a
name: plasma
created_at: "2026-12-15T19:32:15+08:00"
---

# machines/09's macOS half: user_data on tart machines

**machines/09's macOS half: user_data on tart machines** (the Linux half done 2026-12-15, core
86e17ae; `anfs-qcky-cloud-init.log.md`). Today `user_data:` on a tart machine is a
validate error ("not applied on a tart (macOS) machine yet"). Left:
- pmm applies a documented subset over ssh after a tart machine's first boot (decision 3: users,
  `ssh_authorized_keys`, `write_files`, `runcmd`; `packages` through brew), once per instance
  (the same instance-id rule: create and a reset onto the build, not a snapshot's reset), and
  says which keys it skipped. Open: who supplies the first admin password (tart's vanilla
  `admin/admin`).
- anfs-dev's `anfs-test-macos` made plain: its users, `/src` and "vanilla on purpose" move to
  the test machine's `user_data` and volumes (anfs-dev's machine file).
- The macOS 27 base image: the person's step, by hand, first (decision 4).
