---
type: item
id: anfs-xt1ee
title: "Commands scoped by directory: inside an organisation's folder, lists show only that organisation"
kind: idea
state: draft
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T02:53:23+08:00"}
---

# Commands scoped by directory: inside an organisation's folder, lists show only that organisation

The person's idea (2026-12-23), as Claude summarised it back:

Commands follow where you are. Inside an organisation's folder (e.g. `~/spaces/lgat` or under it),
the list commands scope to that organisation without it being named: `wsm ls` (its spaces), the
repos list, `pcm ls` and `pmm ls` (its containers and VMs, once they are scoped: anfs-4s9vo). In
the home folder, or anywhere outside an organisation, everything, as now. A setting in anfs.env
turns it on or off (e.g. `ANFS_SCOPE=directory|all`). First use: wsm.

Claude's additions (proposed): `--all` or an organisation named on the command line always wins
over the directory; a scoped list says so in one line ("lgat, from the current directory; --all
for every organisation") so a short list never reads as missing data. One kernel function
resolves the organisation (and space) the directory is in (wsm already finds the space a
directory is in), and every tool uses it, as completion and cd now share code (anfs-0bw53).

Open: which commands scope (lists only, or also e.g. `ppm install`'s default organisation); a
sub-space's folder: scope to the space, or to its organisation; the default for the setting.
Related: anfs-4s9vo (scoping containers and VMs), anfs-tbur1 (federation per organisation).

**Decided:** (the person, 2026-12-23) the restructure of the anfs space waits for this: inside ~/spaces/anfs, `wsm new marketing` creates anfs/marketing (a bare name resolves against the directory). Claude's addition (proposed): inside a sub-space, a bare name is a child of it; a name with `/` is as today; the same resolution for wsm's commands taking one SPACE. The person runs it as the end-to-end test.
