---
type: item
id: anfs-hir7r
title: "linger only on Linux: a stack's member this platform does not support is skipped, not fatal"
kind: plan
state: draft
unit_id: docs-cleanup
name: apple
created_at: "2027-01-01T14:34:17+08:00"
generated: {by: claude, at: "2027-01-01T14:34:19+08:00"}
---

# linger only on Linux: a stack's member this platform does not support is skipped, not fatal

Seen on Cherry (2027-01-01): a macOS install lists anfs/linger, systemd's linger, which has no meaning on a Mac. It is there by design (anfs-fdl9a, kernel/stacks/system/stack.yml): every platform, its hooks a no-op on macOS, because a stack may not have a platform-only member: ppm dies "not supported on <platform>" when any resolved package's `platforms:` excludes this one (distro/lib/ppm/installer.sh ~line 176).

Proposed: anfs/linger declares `platforms: [linux]`; a stack's member (and setup's base, ANFS_SETUP_BASE) that this platform does not support is skipped and shown as skipped in the plan, where a package asked for by name still fails; its dependents (nats, anfsd, a session host) keep depending on it and the dependency is skipped the same way on macOS.
