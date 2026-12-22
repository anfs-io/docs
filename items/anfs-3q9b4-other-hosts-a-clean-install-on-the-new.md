---
type: item
id: anfs-3q9b4
title: "Other hosts: a clean install on the new layout, then anfs organization migrate goes"
kind: plan
state: ready
unit: deploy
created: 2026-12-22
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
