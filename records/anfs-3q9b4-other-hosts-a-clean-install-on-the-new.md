---
type: item
id: anfs-3q9b4
title: "Other hosts: a clean install on the new layout, then anfs organization migrate goes"
kind: plan
state: ready
unit_id: mgjj62c0y0
tags: [fleet]
name: ocean
created_at: "2026-12-22T14:23:34+08:00"
generated: {by: claude-code, at: "2026-12-22T14:23:25+08:00"}
---

# Other hosts: a clean install on the new layout, then anfs organization migrate goes

**Decided:** the hosts paused for the cutover (node2, Sapphire, the lab's VMs) are not migrated; each
is installed clean on the new layout (anfs-25m4x), once its repositories are confirmed pushed: no
work lives only on a host. Migrate repoints hundreds of links and rewrites records, and these hosts
carry years of manual changes: a clean break leaves no mess to clean later (the person, 2026-12-22).

**Decided:** `anfs organization migrate` is removed (command, library, tests, docs, help), as the
Mac was the only machine to migrate and no other will (the person, 2026-12-22). Its findings on the
Mac are anfs-25m4x's "The cut on the Mac".

Per host, before the wipe: every repository under `sources/` and `~/spaces` clean and pushed, and
anything kept outside them listed (the untracked-projects audit's method).

The person, 2026-12-22: the path is anfs-g3v89 (implode keeping the agent), then anfs-d95zx (node2), then anfs-z16l3 (sg-main).

## Log

### 2026-12-24

- (claude-code) The local half: kernel 9a458b5: `anfs organization migrate` is gone (the command
  and its help, `gitsrc_migrate` and its helpers, rename.sh's `anfs_src_relocate_all`, the
  old lists' warning, its tests in organization.bats, the README, the concepts page, AGENTS.md).
  rename.sh's relocation stays for `source update`'s move of a flat `.anfs` checkout; its
  retirement is anfs-edgwk's question. The SDK's generated `anfs.organization.migrate` method
  (sdk, and the ui's vendored copy) goes at the SDK's next generation. The host installs stay
  the person's (anfs-g3v89, anfs-d95zx, anfs-z16l3).
