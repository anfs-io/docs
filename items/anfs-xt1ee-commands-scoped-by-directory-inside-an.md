---
type: item
id: anfs-xt1ee
title: "Commands scoped by directory: inside an organisation's folder, lists show only that organisation"
kind: idea
state: draft
tags: [christmas-2026]
name: ridge
created_at: "2026-12-23T02:53:23+08:00"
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
child space's folder: scope to the space, or to its organisation; the default for the setting.
Related: anfs-4s9vo (scoping containers and VMs), anfs-tbur1 (federation per organisation).

**Decided:** (the person, 2026-12-23) the restructure of the anfs space waits for this: inside ~/spaces/anfs, `wsm new marketing` creates anfs/marketing (a bare name resolves against the directory). Claude's addition (proposed): inside a child space, a bare name is a child of it; a name with `/` is as today; the same resolution for wsm's commands taking one SPACE. The person runs it as the end-to-end test.

## Built (2026-12-23, kernel 999c340)

- **The kernel function**: `lib/anfs/scope.sh`, beside resolve.sh. `anfs_scope_at [dir]` gives
  the organisation (the first segment of the directory's wsm path, from events.sh's
  `_anfs_ev_path_of`, the lookup wsm uses; else the source checkout it is in, through links) and
  the nearest space (`anfs_event_space_at`). `anfs_scope_org <all>` says what a list scopes to and
  prints the line on stderr (`lgat (from the current directory); --all for every organisation`;
  not under `--json` or `-q`). `anfs_scope_name <name>` resolves a bare name against the
  directory.
- **The setting**: `ANFS_SCOPE=directory|all` in anfs.env, default `all`; AGENTS.md "Lists and
  --json" and "Configuration" describe it.
- **Only the command typed follows the directory**: `cli_dispatch` exports `ANFS_SCOPE_RUN` (the
  run's first tool's pid; environment only). A tool another tool runs (`ppm list --json` inside
  wsm, an RPC method under `anfs rpc`) lists everything, so no program reading a list gets part of
  it. A program that is not a tool and reads a list from an organisation's folder passes `--all`.
- **What scopes**: `wsm ls`, `wsm repo ls` and `wsm skill ls` with no SPEC become `<org>/` (a new
  `-a`/`--all`; a SPEC given wins). `psm ls` shows the linked skills of the organisation's
  sources (`<org>/<name>`; npx skills belong to no organisation, and psm never reads a `space:`
  claim). `pcm ls` shows the containers of the organisation's sources, keeps a project's
  services, and leaves out local and undefined ones. **This is the stand-in until containers are
  scoped to organisations themselves (anfs-4s9vo).** `ppm list` shows the organisation's
  packages, `--json` too. The existing `--all` of psm, pcm and ppm now also lists every
  organisation. Outside any organisation's folder (`~`, `~/spaces`), lists are as before.
- **A child space's folder** scopes to its organisation, not to the space (the open question,
  settled for now). `ANFS_SCOPE_SPACE` is there for a space-level scope later.
- **Bare names (wsm)**: with `directory`, `wsm new <name>` creates a child of the space you are in
  (`anfs/marketing` in `~/spaces/anfs`, `anfs/technical/frontend` in `~/spaces/anfs/technical`) and
  first prints `wsm: new <id> (from the current directory)`. Outside every organisation a bare
  name is refused (`wsm new <org>/<name>`), except an organisation's own name, which still makes
  its root space. `show`, `path`/`cd`, `install` and `remove` take a bare name as that child when
  it is a space (installed, for path, cd and remove), and say so; otherwise they look it up as
  before (`wsm cd rws`). A name with a `/` is used as written.
- **Tests**: `scope.bats` in packages/anfs, wsm, psm, pcm (the command, with podman stubbed) and
  ppm. `anfs tool check` gives the same result for wsm, psm, pcm and ppm as on main (pcm's
  upgrade help-width fail was already there).
- **Not scoped yet**: `pmm ls` (waits on anfs-4s9vo), wsm's `lease ls`, `role ls` and `id`, and
  `ppm install`'s default organisation.
