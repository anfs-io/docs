---
type: item
id: anfs-vssaf
title: "Tools' directories under anfs: <base>/anfs/tools/<name> in every XDG base"
kind: plan
state: draft
unit: config
alias: [marvel]
created: 2026-12-27
generated: {by: claude-code, at: "2026-12-27T00:20:37+08:00"}
---

# Tools' directories under anfs: <base>/anfs/tools/<name> in every XDG base

**Needs the person:** 

The person, 2026-12-27: each tool's own directories predate everything living under anfs; they
should nest under anfs, as the sources, spaces, jobs and work already do, so `~/.local/share` (and
the other bases) hold one `anfs` and nothing else of ours.

## Today (this Mac, 2026-12-27)

| Base | anfs's own | Each tool's, beside it |
|---|---|---|
| `~/.local/share` | `anfs/` (jobs, sources, spaces, work) | agm, anfs-ui, anfsd, pcm (552 MB: its containers' volumes), pmm, psm, wsm, anfs-dev-spikes |
| `~/.local/state` | `anfs/` | agm, anfs-ui, anfsd, dsm, pcm, pmm, ppm, psm, vrm, wsm |
| `~/.cache` | `anfs/` | agm, anfsd, dsm, pcm, ppm, wim |
| `~/.config` | `anfs/` | agm, anfs-ui, anfsd, cxm, dsm, fleet, hrm, iso, pcm, pmm, ppm, psm, rsm, tsm, vrm, wsm |

One function makes them: core's `anfs_tool_paths` (kernel `distro/lib/anfs/paths.sh`) sets
`<TOOL>_{CONFIG,DATA,STATE,CACHE}_HOME` to `$XDG_<BASE>_HOME/<tool>`; a few packages and docs name
the paths directly (dsm's README and bench, agm's and wsm's package.yml, pcm's install.sh). Every
source's packages stow config at `home/.config/<tool>/` (the person's user layer too: pcm's
local.env files).

## Questions

Asked (answered below):

1. **The rule:** everything of anfs's lives in its one directory per XDG base; a tool's (or app's,
   or daemon's) directories are `<base>/anfs/tools/<name>`, keyed by its package name
   (`~/.local/share/anfs/tools/pcm`, `~/.cache/anfs/tools/dsm`). Rec: yes.
2. **Config too:** `~/.config/anfs/tools/<name>`, so every source's `home/.config/<tool>/` moves
   with it (anfs's, cnfs's, rjayroach's); as a second step after data, state and cache, which only
   the tools see. Rec: yes, second.
3. **Migration:** a one-time move per tool on upgrade (core's migration, idempotent, a link left
   at the old path for one release); data a running container mounts (pcm's volumes) moves only
   with its containers down, and says so rather than moving under them. Rec: yes.
4. **Other hosts:** each host's move is its own step: node2's lab keeps OpenBao's state in pcm's
   volumes, so its move is the person's go (tier 3), never automatic. Rec: yes.

**Decided:** (the person, 2026-12-27) Q1 yes; Q2 yes (config too, after data, state and cache).
Q3: no backwards compatibility and no link left at the old path: on this Mac the coordinator's agent
brings pcm's containers and pmm's machines down, moves everything, brings them back up and tests.
Q4: the other hosts are reinstalled from scratch (vanilla), so there is no migration for them; this
Mac is the only one moved.

## Steps

1. `anfs_tool_paths` and the direct references; tests in a temp HOME.
2. The migration (data, state, cache), with pcm's containers-down guard.
3. Config: the paths, every source's `home/.config/<tool>/`, the migration.
4. This Mac moved (the person's go), then each other host.
