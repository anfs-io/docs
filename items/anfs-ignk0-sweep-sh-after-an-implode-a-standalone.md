---
type: item
id: anfs-ignk0
title: "sweep.sh: after an implode, a standalone report of anything anfs left, and --clean to move it aside"
kind: task
state: draft
unit: setup
after: [anfs-g3v89]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:52:58+08:00"}
---

# sweep.sh: after an implode, a standalone report of anything anfs left, and --clean to move it aside

**Decided:** (the person, 2026-12-24) a script, not a command: `sweep.sh` at the root of the kernel
repo (anfs-io/system), fetched with `curl -fsSL https://raw.githubusercontent.com/anfs-io/system/main/sweep.sh | bash`
on a machine after `anfs implode`, so it needs nothing of anfs (plain bash, macOS and Linux).

- Default (or `-n`): a report, each finding with its path and why it is anfs's; exit 1 when
  anything is found. `--clean` shows the list, asks, then moves each finding into
  `~/anfs-sweep-<stamp>/` with an index; `--restore <dir>` puts them back (reversible).
- The person's data is reported, never cleaned: the spaces and work homes (old and XDG).
- It looks for: anfs's tools' XDG folders (config, data, state, cache: anfs, ppm, pcm, pmm, psm,
  wsm, agm, dsm, rsm, vrm, stm, fleet, tsm, nats, anfsd, the ui...), `io.anfs.*` launchd agents and
  `anfs-*` systemd units, the tap and its formulas (anfs-core, anfs-agents, anfs-fleet and the old
  names), anfs's entries in Claude Code's settings and skills and in OpenCode's and Pi's folders,
  links anywhere under the XDG folders and `~/.local/bin` into the sources (dangling or not), pcm's
  podman containers and volumes and pmm's machines, linger (Linux), the old names (the
  `anfs-*-manager` links, `~/.local/share/ppm`), and anything of anfs's in `~` outside XDG
  (`~/k61py-before.*`, `~/vaults`, `~/mnt`, `~/anfs-implode`).
- Tested in a temp HOME with each kind planted (report, clean, restore); on this Mac, report only.
- Lands with anfs-g3v89's unmerged `implode` branches (the scan before, `anfs implode -n`,
  `--force`): the first half of the same test on Sapphire.
