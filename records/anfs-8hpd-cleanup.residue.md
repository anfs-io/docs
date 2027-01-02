---
type: document
kind: findings
created_at: "2026-12-13T08:51:41+08:00"
---

# Pre-anfs residue on this machine

Inspected 2026-12-13 (`ls -la`, `readlink`, `find -L … -type l` for dangling links; core and stack
grepped for readers). Nothing was deleted. `residue-remove.sh` beside this file removes the rows
marked **remove**. Each removal is checked first: only dangling links, only regular files, only
clones with nothing uncommitted, stashed or unpushed. Review it, then run it yourself.

Most dangling links point into `~/.local/share/ppm/<repo>/packages/...`. That was pre-anfs ppm's
clone directory, and it is gone. The rest point at core packages that were renamed or dropped.

"Reader" means code in core or stack that reads the path today. A tool's `implode` that deletes
its whole data or state directory (psm's `$PSM_DATA_HOME`, pcm's `$PCM_DATA_HOME`, wsm's
`$WSM_STATE_HOME`) is noted, but it is not a reader.

| Path | What it is | Reader | Person-written | Recommendation |
| --- | --- | --- | --- | --- |
| `~/.config/pim/` (27 links: `pim.yml`, `builds.d/`, `targets.d/`, `templates/`, `isos.d/{default,pcs,debian-13.3.0}.yml`, `profiles.d/default.yml`, `preseeds.d/`, `installs.d/`, `.ruby-lsp/`) | pim's config, linked from pre-anfs `pdt-ppm` and `pcs-ppm`. pim was folded into pmm (core AGENTS.md, pmm) | none (`pim` appears only in a ui spec's stub and AGENTS.md's history) | no, all dangling links | **remove** the links, then the directories left empty |
| `~/.config/pim/profiles.d/rjay.yml` | a plain file: a pim profile (one key, `rjay`) | none | **yes** | keep; move what you still want into a pmm profile, then delete by hand |
| `~/.config/pim/isos.d/debian-12.8.0-arm64-netinst.yml` | a plain file: an ISO entry for pim | none (today's catalog is `isos/isos.yml` and `~/.config/anfs/isos.yml`) | **yes** | keep; `iso catalog add` it if still wanted, then delete by hand |
| `~/.config/pcm/registry.yml` | dangling link to pre-anfs pcm's registry (`pdt-ppm`) | none in code. `stack/containers/telemetry/README.md` still tells you to edit it (BACKLOG) | no | **remove** |
| `~/.config/pcm/system.list` | dangling link to pre-anfs pcm's source list | none (sources are anfs's `user.list`/`system.list`) | no | **remove** |
| `~/.config/ppm/ppm.conf` | dangling link to pre-anfs ppm's settings (`ppm/packages/system`) | none (settings are `ppm.env`, `ppm.local.env`) | no | **remove** |
| `~/.config/ppm/system.list` | plain file: pre-anfs ppm's source list (`maxcole/*-ppm`). Its header says "stow symlink" | none | no, a copy of the shipped list | **remove** |
| `~/.config/ppm/ppm.local.conf` | plain file: one setting, `PPM_GROUP_ID` (value not printed). Not in the plan's list | none (`*.conf` is not read; ppm's manifest.bats checks `PPM_GROUP_ID` changes nothing) | **yes** | keep for you to delete by hand |
| `~/.config/ventoy/isos.yml` | dangling link to pre-anfs ventoy's catalog (`utils`) | none (ventoy reads core's catalog through `lib/anfs/iso.sh`) | no | **remove** (`ventoy.env` beside it is live) |
| `~/.config/chorus/hubs.d/` (6 links) | pre-anfs chorus hubs (`lgat-ppm`, `pcs-ppm`, `ppm`, `rjayroach-ppm`, `roteoh-ppm`, `rws-ppm`) | none (stack/chorus reads `~/.config/chorus/projects/` only) | no | **remove** the links and the directory |
| `~/.config/chorus/repos.d/` (7 links) | pre-anfs chorus repos (the same plus `gems`) | none | no | **remove** the links and the directory |
| `~/.local/share/pcm/sources/core` | git clone of `maxcole/core-pcm`. Clean, nothing ignored, stashed or unpushed | none (sources are `~/.local/share/anfs/sources`). pcm's implode would delete all of `$PCM_DATA_HOME` | no | **remove** (checked again by the script). `~/.local/share/pcm/volumes` is today's pcm's: keep |
| `~/.local/share/psm/` (`$PSM_DATA_HOME`) | pre-anfs psm, the earlier service manager: `.installed/cnfs/postgres.yml` (a tracker), `cnfs/` (a git clone of `cnfs-io/psm`, clean and pushed), `services/psm/postgres/` (empty `config/`, `data/`, a `registry` link into the clone), `skills/pcm-containers/SKILL.md` (a dangling link: the old `builtin` skills dir) | none. Today's psm only deletes the directory in `psm implode`. The `builtin` repo that read `skills/` is gone from the docs too (core `f653db2`) | no | **remove** |
| `~/.local/state/wsm/installed/` | pre-anfs wsm trackers (`cnfs.yml`, `core.yml`, `lgat.yml`, `cnfs/{dev,orig,partitia}.yml`, `lgat/next.yml`) | none ("neither read nor deleted", core AGENTS.md, wsm). wsm's implode deletes all of `$WSM_STATE_HOME` | no, generated | **remove** |
| `~/.local/state/wsm/stow/` | `.stow-global-ignore` from when wsm used stow | none (wsm links itself now) | no | **remove** |
| `~/.local/state/wsm/workspaces` | plain file: three UUID lines from pre-anfs wsm | none | no, generated | **remove** |
| `~/.config/anfs/system.list` | a plain file, `ppm file protect`ed (`protected.yml`), with `git@` URLs. Its header still says "stow symlink" | yes, `lib/anfs/sources.sh` (the system source list) | **yes**, an edited copy | keep. The shipped header now says how a protected copy works (core `7473942`). Fix the header in your copy by hand, or `ppm file unprotect` it and `ppm install -f core/anfs` |
| `~/.config/mise/conf.d/{op,ansible,python,packer,opentofu}.toml` | dangling links (`pde-ppm`, `pdt-ppm`) | mise reads `conf.d/`. These have no target, so they hold nothing | no | **remove** |
| `~/.config/tmuxinator/` (16 links: `pcs`, `rws`, `lgat`, `ppm`, `roteoh`, `cnfs`, `gems`, `rjayroach-*`) | dangling links to pre-anfs tmuxinator projects | tmuxinator reads the directory. Nothing in core or stack does | no | **remove** the links and the directories left empty |
| `~/.config/git/ppm-hooks/` (`pre-commit`, `lib/package-meta.sh`) | dangling links to pre-anfs ppm's dev hooks | none. No `core.hooksPath` is set in core, stack, anfs-dev or globally. anfs-dev/dev ships a new copy (BACKLOG: "anfs-dev's git hooks out of `~/.config`") | no | **remove** |
| `~/.local/bin/anfs-{container,package,machine,space,vault,skills}-manager`, `~/.local/bin/md-remove-space` | dangling links to core and stack files that are gone (renamed tools, obsidian's script) | none, and no ppm tracker lists them | no | **remove** |
| `~/.local/bin/pvm` | dangling link. `core/pvm` is still in ppm's trackers (`installed/core/pvm.yml`), but core has no `packages/pvm` now | ppm's tracker | no | not in the script: `ppm remove core/pvm`, so the tracker goes with it |
| `~/.local/share/python/lstack-requirements.txt` | dangling link (`pdt-ppm`) | none | no | **remove** |
| `~/.local/share/chorus/` (30 links: `tmuxinator.rb`, `base/vault/...`) | pre-anfs chorus's vault template (`pde-ppm`), all dangling, no regular files | none (stack/chorus reads `~/.config/chorus`) | no | **remove** the links and the directories left empty |
| `~/.local/state/ppm/backup/` (73 dangling links under `files/` and `lib-ppm.pre-link/`) | what `ppm install -f` moved aside: old links | ppm writes it. Nothing restores from it | no (links only) | keep: it is ppm's backup store, not residue. Clearing it is a separate decision |
| `~/.local/state/mise/trusted-configs/` (more than 8,600 dangling links; the scan was cut off at 240 s) | mise's trust records for config files that are gone | mise | no | keep: mise's own, not anfs's |
| `~/.local/share/pnpm/store/...`, `~/.local/share/solana/.../lldb-argdumper` | third-party dangling links | pnpm, solana | no | keep: not anfs's |

## Counts

- 27 rows. Of the paths the plan named, all are here. Everything else turned up in the dangling-link scan.
- Person-written content: 4 paths. `~/.config/pim/profiles.d/rjay.yml`,
  `~/.config/pim/isos.d/debian-12.8.0-arm64-netinst.yml`, `~/.config/ppm/ppm.local.conf` and
  `~/.config/anfs/system.list` (an edited copy, still read). The script touches none of them.
- The script: 106 dangling links, 11 regular files, 2 clean clones, then `rmdir` of the
  directories left empty.
