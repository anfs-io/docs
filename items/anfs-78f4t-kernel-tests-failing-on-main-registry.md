---
type: item
id: anfs-78f4t
title: "Kernel tests failing on main: registry, stacks, rpc-declared, system, settings, pmm"
kind: task
state: draft
unit_id: foundation
name: acre
created_at: "2026-12-30T02:50:47+08:00"
generated: {by: claude, at: "2026-12-30T02:50:48+08:00"}
---

# Kernel tests failing on main: registry, stacks, rpc-declared, system, settings, pmm

Found by arrow's fix (anfs-cqhf5, 2026-12-30): the kernel's changed-set run (pmm and pcm off) had 13 fails, each failing on main. Known: registry.bats 41, 42; isolation.bats 9, 10. Not on the known-fails list: registry.bats 40, 51, 75, 77, 78; stacks.bats 49; rpc-declared.bats 13; system.bats 6; settings.bats 1 (anfs.env does not document ANFS_UPDATER_RUN). Also pmm: project.bats 4 (looks for 'pmm.yml ok', the output now a tab-separated row); installer.bats 'forward: hostfwd_add' (mise's python3 shim refuses an untrusted ~/.config/mise/conf.d/ruby.toml: the test's HOME). Each fixed with its cause, or marked known with its item.
