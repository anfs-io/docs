---
type: item
id: anfs-ignk0
title: "sweep.sh: after an implode, a standalone report of anything anfs left, and --clean to move it aside"
kind: task
state: draft
unit_id: 4s0uotm6r0
blocked_by_ids: [anfs-g3v89]
needs: person
tags: [fleet, opening-night]
name: siskin
created_at: "2026-12-24T02:52:58+08:00"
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

## Built (Claude, 2026-12-24)

`sweep.sh` is at the kernel's root on main (f28a818, 3a20e13), tests in `packages/core/tests/sweep.bats` (11/11, run by `/bin/bash` 3.2), README "Removing It All". Not pushed.

- The report (default, `-n`): anfs's tools' folders (XDG and `~/.local/lib/<tool>`, `<tool>.d`), the old names (`chorus`, `pvm`), `io.anfs.*` launchd agents, `anfs-*` and `anfsd` systemd user units, the tap and its formulas and casks, anfs's lines in Claude Code's `settings.json`, links into the sources, the package root, the old ppm layout or a tool's folder (XDG, `~/.local/bin`, `~/.local/lib`, `~/.claude`, `~/.agents`, `~/.pi`, `~/.codex`, `~`), dangling or not, `~/k61py-before.*`, `~/anfs-implode`, `~/mnt` and remotefs's mount folder. Said only, with what to run: pcm's containers (label `io.pcm.id`), their projects' volumes, snapshots, `dev-net`, pmm's running and tart machines, a mount, linger (Linux), a loaded agent with no plist, what install.sh brought. Exit 1 when it finds anything.
- Not leftovers: the kept packages (ssh, 1password, tmux, tsm, agents-conf, and any with a record in `~/.local/state/ppm/kept`), their folders, their links (a link into `packages/<kept>/` becomes a copy at implode) and the records' copies. The person's data, said and never moved: the spaces' and work homes (XDG and old, and `WSM_SPACES_HOME`/`ANFS_WORK_HOME` from the environment) and the vaults (`~/vaults`, ovm's XDG vaults).
- `--clean` asks at a terminal (`/dev/tty` when piped; none: exit 77; `-y` skips), unloads a loaded agent (`launchctl bootout`) and disables and stops a unit before its file moves, takes anfs's entries out of `settings.json` with jq (the file as it was in the sweep), moves each finding to `~/anfs-sweep-<stamp>/files/<path>`, uninstalls the tap's formulas and untaps last; `index.tsv` says what was done to each. A running pmm machine keeps pmm's folders where they are. `--restore <dir>` taps and installs again, puts each file back (never over one that is there again: it says so, exit 1), loads, enables and starts what was, and puts `settings.json` back only if it is as the sweep left it.
- On this Mac, report only (`bash sweep.sh`, exit 1): 424 found, 410 to move aside: 5 launchd agents (anfsd, bitwarden, nats, node-exporter, ui), 78 folders (among them `~/.local/share/anfs/sources`, `~/.cache/anfs` 1.8G, `~/.local/share/pmm` 20.9G, `~/.local/share/pcm` 548M, `~/.cache/pim` 1.9G, `chorus`'s two), anfs's 8 lines in `~/.claude/settings.json`, 326 links (134 dangling; 105 in `~/.local/state/mise/tracked-configs`, 45 in `~/.local/bin` among them the five `anfs-*-manager` old names, 45 in `~/.config/sh/20-tools`, `~/.zshenv`, `~/.bashrc`, `~/.claude/CLAUDE.md`, `~/.agents/AGENTS.md` into the old `~/.local/share/ppm`). 14 said only: 9 pcm containers (postgres, valkey, telemetry's six, openshell, glitchtip), `dev-net`, 4 pmm tart machines. Kept, not reported: 9 folders and 12 links of ssh, 1password, tmux, tsm and agents-conf. Yours: `~/.local/share/anfs/spaces` and `work`. No tap or formula here: this Mac runs anfs from the kernel's checkout. A live install shows everything as found, as it should.
- The layering ratchet flags the stack's names sweep.sh must know with no anfs to ask: they are in `.layering-allow` under this item.

**Decided:** (the person, 2026-12-24) (2) yes: anfs/claude is not kept, so its hooks and links are leftovers (one that survives an implode is implode's bug). (3) yes: pcm's volumes and pmm's machines are said, never moved; the report prints the command that removes each.

**Needs the person:** (1) sweep.sh names the stack's leftovers, which core may not (`.layering-allow` lines that never go): (a) keep them; (b) each package declares its leftovers in its meta and the release builds them into the published sweep.sh, core's source naming nothing; (c) patterns only (`io.anfs.*`, `anfs-*`), missing what is not named anfs. Claude recommends (b), with (c) as the backstop.

## Backed out (Claude, 2026-12-24)

The person had not meant the implode work to land, and is not sure implode's new feature is
needed. sweep.sh builds on its keep list (meta.implode), so it came out of main with it: both are
on the local branch `implode` in kernel (sweep's commits included), `implode` in extensions and in
rjayroach/anfs; main is as before them. Not pushed.
