---
type: item
id: anfs-vssaf
title: "Tools' directories under anfs: <base>/anfs/tools/<name> in every XDG base"
kind: plan
state: done
unit_id: v2w88ouq21
name: marvel
created_at: "2026-12-27T00:20:46+08:00"
closed_at: "2026-12-27T03:35:28+08:00"
generated: {by: claude-code, at: "2026-12-27T00:20:37+08:00"}
---

# Tools' directories under anfs: <base>/anfs/tools/<name> in every XDG base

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

## Plan (the coordinator's agent, 2026-12-27)

The rule: `anfs_tool_paths` defaults `<TOOL>_<KIND>_HOME` to `$ANFS_<KIND>_HOME/tools/<tool>`
(`$XDG_<KIND>_HOME/anfs/tools/<tool>`); the settings loader's fallback and the shipped file's
package-root path the same; `pins.sh` (nats's and anfsd's downloads and binaries) and `config list
--all` too. No link, no migration code: this Mac is moved once, by a script.

**What moves** (old `<base>/<name>`, new `<base>/anfs/tools/<name>`; owner the package):

| Base | Names |
|---|---|
| `~/.local/share` | agm (agm), anfs-ui (ui), anfsd (anfsd), nats (nats), pcm (pcm: `volumes/`, `sources/`), pmm (pmm: images, keys, machines' disks, snapshots: 21 GB, one filesystem), psm (psm), wsm (wsm) |
| `~/.local/state` | agm, anfs-ui, anfsd, claude-import (claude), dsm, nats, node-exporter (node-exporter: its log), pcm, pmm (`run/`, `ssh_config`), ppm, psm, vrm, wsm |
| `~/.cache` | agm, anfsd, dsm, nats, pcm, pim (pim), ppm, ventoy (ventoy), wim |
| `~/.config` | agm, anfs-ui, anfsd, claude-import, cnfs (cnfs/rails), cxm, dsm, fleet, hrm, iso, nats, opm (1password), ovm (obsidian), pcm, pim, pmm, ppm, psm, remotefs, rpi-imager, rsm, tsm, ventoy, vrm, vsm, wsm |

Code only (no directory here): bosun, cim, dvm, firstmate, pikvm, pjm, stm.

**What stays:**
- Third-party software's: mise, nvim, go, ruby, python, zsh, bash, sh, tmux, git, gh, ghostty,
  opencode, solana, fnox, varlock, herdr-core, herdr-app, containers (podman's), oh-my-*, omz, omb,
  tailscale's own, socket, skills (the skills CLI's lock), tigervnc, cmux, gems, pnpm, yarn, uv.
- `bitwarden` (`~/.config/bitwarden`, `~/.local/state/bitwarden`): held back. Its state holds the
  keychain fnox reads (`keychain/fnox.toml`, named in fnox's `imports.d/bitwarden.toml`) and its
  agent (`io.anfs.bitwarden`) runs from it: a vault's wiring, tier 3, the person's.
- `~/.config/tailscale`: tsm's files (config.yml, serve.yml) under tailscale's name, with a
  `fnox.toml` beside them; whether they become `anfs/tools/tsm/` is the person's (a vault's file
  again, and tsm's serve).
- Not a tool's: `~/.local/share/anfs-dev-spikes` (agents' spikes: no package names it),
  `~/.cache/ppm.orig` (an old ppm clone), `~/.config/sshfs` (no package names it), chorus's
  (retired under its own item), `~/.config/agents` (the person's agent instructions), and
  `host`'s and `nfs`'s package config (`.config/host`, `.config/nfs`: not tools, not on this Mac).

**References** (`rg` over kernel, extensions, anfs/anfs, runtime, sdk, cnfs/anfs, rws/anfs,
lgat/anfs, rjayroach/anfs; about 1,500 lines in 290 files, item logs left as written):
- core: `paths.sh` (`anfs_tool_paths`, `_anfs_conf_dir`, `_anfs_conf_shipped`), `pins.sh`,
  `config.sh` (`list --all`, the group's help), `tool.sh` (validate's `<tool>.env`), the tool
  template, the AGENTS.md "Where files go" table, the consumer docs (files-and-settings, overview).
- every package's `home/.config/<tool>/` moves to `home/.config/anfs/tools/<tool>/` (`git mv`),
  `home/.local/share/{agm,wsm}/` to `home/.local/share/anfs/tools/<tool>/`; their READMEs, tests,
  install.sh and package.yml.
- runtime (anfsd, Go): `config.go`'s Config, State and NatsState; the sandbox's denyRead of nats's
  state (harness.go), its golden files; README, AGENTS.md.
- the ui (kernel `containers/ui`): `bus_config.rb` (nats's state), the compose mount of nats's
  reader password, `kit.rb`; the SDK's ui-kit `config.rb` (pcm's per-container settings), vendored
  again into the ui and fleet-ui.
- launchd units (`io.anfs.{anfsd,nats,ui,node-exporter}`): rendered by their packages, so a
  reinstall writes the new paths.

**On this Mac's data:** pmm's qemu disks are overlays naming their base by absolute path
(`qemu-img rebase -u`, machines down) and `state.yml` names `base:` and `sshkey:`; ppm's `dirs`
record; anfsd's `ANFSD_BIN` (the dev build, `anfsd/dev/anfsd`) and any other local setting whose
value names an old path (found by name only, set again with the tool's `config update`). The
links the packages made inside the moved config directories are removed first (a reinstall makes
them again at the new place); the person's files (`*.local.env`, pcm's `containers/`, pmm's
`machines/`, vsm's lists) move with `mv`, unread.

**The live move**, scripted and logged (`marvel/move.log` in the scratchpad):
1. Record `pcm ps`, `pmm ps`, `anfs bus status`, `anfs ui status`, `agm dispatch show`.
2. Down: pmm's machines (split-deb, tapstep-deb, vm-mac, vm-ui), pcm's containers (glitchtip,
   telemetry, valkey, postgres), the ui, anfsd and nats (`anfs ui down`, `anfs bus down`).
3. Land the branches (rebase, `git merge --ff-only`).
4. Remove the package links in the old directories; `mv` each directory; fix the disks' backing
   files, pmm's state, ppm's `dirs`; rebuild the dev anfsd into its new place.
5. `ppm install -y --reinstall` each package that links into a moved directory (27, and
   node-exporter for its unit).
6. Up: nats and anfsd, the ui, pcm's containers, pmm's machines: what ran, nothing else.
7. Check: pcm healthy (GlitchTip, Grafana, Postgres, Valkey answer), each machine's ssh, the ui's
   pages (200, headless), `anfs rpc`, `wsm ls --space all`, `dsm validate`, `wim validate`, no
   tool's directory beside `anfs/` in any base but those held back, dispatch still paused.

## Steps

1. `anfs_tool_paths` and the direct references; tests in a temp HOME.
2. The migration (data, state, cache), with pcm's containers-down guard.
3. Config: the paths, every source's `home/.config/<tool>/`, the migration.
4. This Mac moved (the person's go), then each other host.

## The move (this Mac, 2026-12-27)

Landed: kernel c5c1d7a5 (kinds: no register written without ppm's tracker), 130357dd (the SDK
vendored again), 39440c85; extensions 8eed8d6; runtime abb15b2; sdk b78c616; anfs 39a630e; cnfs
6f264e6; lgat 00c2d45; rjayroach 4e88acd. Every directory moved; three more than the plan named
(cnfs's data and state, rpi-imager's cache). Back up and answering: the containers, nats, anfsd,
the ui, node-exporter and vm-mac. The log is the coordinator's agent's move.log.

Asked (answered below): split-deb/deb, tapstep-deb/deb and vm-ui/ui are down. Their manifests
(`~/scratch/<name>/pmm.yml`) name `image: core/debian-13`, renamed `anfs/debian-13` on 2026-12-22
(kernel e7d081e0), so `pmm up` refuses them (`pmm validate machine`). Their disks and state.yml
already point at the new paths. Change the image to `anfs/debian-13`, then
`pmm up -y split-deb/deb tapstep-deb/deb vm-ui/ui`.

Asked (answered below): bitwarden was held back. Its state (keychain, agent.log) stays in
`~/.local/state/bitwarden`, which its own code names. Its config's link went, and the new one
comes back with `ppm install -y --reinstall anfs/bitwarden`, which reloads its agent.
`~/.config/tailscale` stays too.

**Decided:** (the person, 2026-12-27) Q6: bitwarden reinstalled (config at
`~/.config/anfs/tools/bitwarden/`, its vault locked until the person unlocks it). Q7: the test VMs
split-deb, tapstep-deb, vm-ui and implode-bed removed with pmm (about 16 GB), the first three's
`~/scratch` projects deleted, implode-bed's moved aside (a local test tap with one unpushed commit);
the rest of `~/scratch` and `~/work` go to navy's cleanup (anfs-61j5z). The GlitchTip MCP needs no
credentials (its token comes from `pcm bind` through its header helper; checked, the server answers
200): it reconnects when the person restarts the sessions, after the running agents land.

- `images/truenas/README.md` (extensions) still names `~/.local/state/pmm/...`. A change to that
  file runs pmm's image check, which already fails here (anfs/pmm-installers is not installed).
- `~/.local/share/nats/cli` belongs to the NATS CLI itself, not to anfs/nats. It stays.

## Log

### 2026-12-27

- state: draft → done (claude-code)
- Moved on this Mac: kernel 39440c85 (+c5c1d7a5, 130357dd), extensions 8eed8d6, runtime abb15b2, sdk b78c616, anfs 39a630e, cnfs 6f264e6, lgat 00c2d45, rjayroach 4e88acd landed; all checks pass except three qemu machines down (core/debian-13 in their manifests)
