---
type: document
kind: findings
created_at: "2026-12-13T06:07:39+08:00"
generated: {by: agent, at: "2026-12-13T06:07:39+08:00"}
---

# Inventory: where every tool's definitions come from

All the facts here come from reading code and running read-only list commands on the person's macOS machine on 2026-12-13. Nothing changed any state.

Path prefixes used below:
- `S/` means `~/.local/share/anfs/sources/`.
- `lib/` means `S/core/packages/anfs/home/.local/lib/anfs/`.
- Tool code is cited by file:line under `S/core/packages/<tool>/home/.local/{bin,lib/<tool>}/`.

## 0. Sources and the shared machinery

**Source order on this machine** (`anfs src list --json`). `user.list` is read before `system.list`, and when an alias appears in both, the first one wins (`lib/sources.sh:87-108`). The order is:

rjayroach, lgat, cnfs, anfs-dev, anfs-admin, rws, stack, core

`~/.config/anfs/user.list` is a link into `S/rjayroach/packages/anfs/`. `~/.config/anfs/system.list` is a plain file, even though its header says "it is a stow symlink into the anfs repo".

**Definitions per source**, counted by marker file:

| Source | packages/ (package.yml) | containers/ (compose.yml) | skills/ (SKILL.md) | spaces/ (space.yml, any depth) | stacks/ (stack.yml) | machines/ (machine.yml) | machines/images/ | machines/networks/ | machines/profiles.yml | isos/isos.yml entries |
|---|---|---|---|---|---|---|---|---|---|---|
| rjayroach | 11 | - | - | 1 | - | - | - | - | - | - |
| lgat | - | 1 | - | 3 | - | - | - | - | - | - |
| cnfs | 1 | 2 | - | 4 | - | - | - | - | - | - |
| anfs-dev | 1 | 2 | - | 2 | - | 1 | 2 | - | - | - |
| anfs-admin | - | - | - | 1 | - | - | - | - | - | - |
| rws | 4 | - | - | 1 | 1 | - | - | - | - | - |
| stack | 48 | 11 | 2 | - | - | - | - | - | yes (4 profiles) | 9 |
| core | 13 | 1 | 4 | - | 1 | - | 2 | - | - | 2 |

**`provides`** (`anfs src list --json`) is built from `GITSRC_DIRS`: the directories of `ANFS_TOOLS="ppm pcm pmm psm wsm"`, plus `stacks` (`lib/paths.sh:68-81`, `lib/sources.sh:642-646`). Because `isos/` is not in that list, stack and core are not reported as providing it.

**Two lookup libraries.** Tools find definitions in one of two ways:

| Library | Used by | Local dir first? | Bare name resolves to | Layering |
|---|---|---|---|---|
| `lib/resolve.sh` (`anfs_sources`/`anfs_find`/`anfs_resolve`) | ppm, wsm, anfs stacks | no | every source that has it, in priority order, each one a layer (`resolve.sh:7`); `ANFS_RESOLVE_FIRST=true` keeps only the first (`resolve.sh:129-131,157-158`) | ppm: yes, file by file; wsm: no (first wins) |
| `lib/catalog.sh` (`catalog_load`/`catalog_canon`) | pcm, pmm (machines, images, networks) | yes, `local` gets index 0 (`catalog.sh:32-49`) | the first source in priority order that has `<name>/<marker>` (`catalog.sh:73-90`); the others are listed as shadowed (`catalog.sh:92-110`) | no: whole-definition shadowing; `from:` can reach a lower source |
| own code | psm (`skill.sh` + bin/psm), iso (`iso.sh`) | psm: `~/.config/psm/*.yml` after the sources; iso: `~/.config/anfs/isos.yml` first | psm: no bare-name lookup; iso: the first catalog that has the id (`iso.sh:241-251`) | none |

**The dependency rule is shared.** A bare dependency resolves in the dependent's own source or a lower-priority one (`resolve.sh:120-126`). This covers ppm `depends:`, wsm `depends:`, stack `stacks:`, and pmm image `from:` (`catalog_canon <spec> <min>`).

**CONFIG/STATE rule** (`S/core/AGENTS.md:936-940`):
- CONFIG holds what the person declares, and also "the local definition directories" (pcm's `containers/` and pmm's `machines/`).
- STATE holds trackers and records.
- `AGENTS.md:1373` says: "`local` is a reserved source alias: the tool's own config directory, the implicit source pcm, pmm and psm have".

## 1. ppm: packages

| Aspect | Fact | Evidence |
|---|---|---|
| Kind | package (`packages/<name>/package.yml` plus `home/` files and hooks) | `S/core/AGENTS.md:10` |
| Origins | anfs sources with `packages/` only. There is no local directory and no outside catalog. `brew:`/`cask:`/`system:` and mise tomls in a package point to outside installers; they do not list packages | `lib/ppm/sources.sh:1-23`; `AGENTS.md:1165` |
| Resolution | `name` = every source that has it, each a layer, highest first, linked against one shared skip list; `source/name` = that layer only | `lib/ppm/packages.sh:136-168`; `resolve.sh:117-131` |
| State | one tracker per layer at `~/.local/state/ppm/installed/<source>/<name>.yml` (version, files, `installed_deps`, `resources`); present: `cnfs core rjayroach rws stack` plus `protected.yml` | `bin/ppm:42`; `packages.sh:297-350` |
| Config | `~/.config/ppm/`: `ppm.env` (links to core), `ppm.local.conf`, `ppm.conf` (**dangling** link into `~/.local/share/ppm/ppm/`), `system.list` (five `maxcole/*-ppm` repos; current ppm code never reads it) | `ls -la`, `find -L -type l` |
| Named by | `depends:` (33 package.yml use it); `stack.yml` `packages:` (`core/system`, `rws/backplane`); psm reads `meta.agent` from trackers | `resolve.sh:120-126`; `lib/skill.sh:67-84` |
| Declared resources | any top-level package.yml key outside `PPM_CORE_KEYS` calls `ppm_resource_<key>`. No package in any source uses one, and no handler exists outside ppm | `packages.sh:266`; `AGENTS.md:1172-1177`; key census over all `package.yml` |
| Layering used | yes. 10 names exist in more than one source: anfs (rjayroach, rws, core), git and ssh (rjayroach, rws, stack), tmuxinator (rjayroach, rws), claude, ethereum, fnox, tailscale and vsm (rjayroach, stack), rails (cnfs, stack) | `ppm list --json` |
| List output | `ppm list --json` gives `{package: "source/name", status, version, description, categories}`: 79 rows, 42 installed, 7 outdated, 30 null. Each layer is its own row; nothing marks a row as a shadow, because layers merge | command |

**Four-part test**

| Test | Result | Evidence |
|---|---|---|
| 1 definition | yes | versioned `package.yml` in git sources |
| 2 lifecycle | yes | install/remove, trackers, installed/outdated |
| 3 layering | yes, implemented and used (10 names) | above |
| 4 named by others | yes | `depends:`, stacks |

## 2. pcm: containers

| Aspect | Fact | Evidence |
|---|---|---|
| Kind | service (`containers/<name>/compose.yml`, optional `container.yml` manifest, `.env.schema`, provision hook) | `AGENTS.md:11` |
| Origins | (a) local source `$PCM_CONTAINERS_HOME` = `~/.config/pcm/containers` (exists, empty); a directory there without `compose.yml` holds only settings (`local.env`) for a name defined elsewhere; (b) every source's `containers/`. Images come from outside registries through the compose file (`upstream: docker.io/...` in `pcm list --json`) | `bin/pcm:27,34-35,172-175`; `lib/pcm/sources.sh:9-12`; `AGENTS.md:185-186` |
| Resolution | catalog: local, then sources; first match wins, the rest are shown as `shadowed` | `sources.sh:12-28,59-66` |
| State | no tracker. Installed/running is read from podman labels (`io.pcm.id`, `io.pcm.name`, `io.pcm.source`). Also `$PCM_STATE_HOME/containers/<name>/state.env` (tunnel token) and `snapshots/`. `~/.local/state/pcm` does not exist. DATA: `~/.local/share/pcm/volumes/{glitchtip,postgres,twenty,valkey}` | `sources.sh:39-52`; `pcm --help`; `lib/pcm/box.sh:12-14`; `ls` |
| Config | `~/.config/pcm/`: `pcm.env` (links to core), `edges.yml`/`edges/` (not present), `containers/` (local source); `registry.yml` and `system.list` are **dangling** links into `~/.local/share/ppm/pdt-ppm/` (pre-anfs pcm) | `lib/pcm/edges.sh:5-24`; `ls -la` |
| Leftover | `~/.local/share/pcm/sources/core/` is a git clone (Sep 2026); current pcm code does not reference `PCM_DATA_HOME/sources` | `ls`; grep on `lib/pcm` |
| Named by | `x-pcm.depends_on` (plain name resolves like the command line); stacks `containers:` (`core/system` names `core/ui`) | `lib/pcm/deps.sh:5-25`; `S/core/stacks/system/stack.yml` |
| Layering used | shadowing is implemented; no container name appears in two sources (17 rows, 17 distinct names) | `pcm list --json` |
| List output | `{container: "source/name", status, version, description, upstream, license, url, memory, toolkit}`; `status` is running/stopped, with `, shadowed` added; every row's status was null at gather time | command |

**Four-part test**

| Test | Result | Evidence |
|---|---|---|
| 1 definition | yes | compose.yml in sources |
| 2 lifecycle | yes | install (= validate + up), remove, status from labels; no tracker file |
| 3 layering | shadowing only, whole definition; not used | above |
| 4 named by others | yes | `x-pcm.depends_on`, stacks |

## 3. pmm: machines, images, networks, profiles

| Aspect | Fact | Evidence |
|---|---|---|
| Kinds | machine (`machines/<n>/machine.yml`), image (`machines/images/<n>/image.yml`), network (`machines/networks/<n>/network.yml`), profiles (`machines/profiles.yml`), project machines (`pmm.yml`), provisioners | `AGENTS.md:12`; `bin/pmm:109-201` |
| Origins: machines | local `~/.config/pmm/machines` (empty) + sources' `machines/`; project `pmm.yml` (cwd or a parent, `-f`, `PMM_FILE`), ids `@/<project>/<name>`; and undefined machines from `pmm run`, whose `settings:` live only in `~/.local/share/pmm/machines/<n>/state.yml` | `bin/pmm:30,58-61,86-103`; `lib/pmm/sources.sh:17,31-64` |
| Origins: images | local `~/.config/pmm/machines/images` (empty) + sources' `machines/images/`; ISOs come from the iso catalog (section 7) | `lib/pmm/image-sources.sh:16`; `lib/pmm/iso.sh:4-38` |
| Origins: networks | local `~/.config/pmm/machines/networks` (empty) + sources' `machines/networks/` (none anywhere); `pmm network create` makes undefined ones recorded in `$PMM_DATA_HOME/networks/<n>/state.yml` | `lib/pmm/network.sh:13,27-36,156` |
| Origins: profiles | first `profiles.yml` in source priority order that has the name; only `stack/machines/profiles.yml` exists (small, medium, large, xlarge); there is no local `profiles.yml` | `lib/pmm/settings.sh:108-126` |
| Origins: provisioners | `$PMM_CONFIG_HOME/provisioners/<ext>`, then `~/.local/lib/pmm/provisioners/<ext>` (shipped by the package) | `bin/pmm:203-205` |
| Resolution | catalog (local first, first match); `mach_find` refuses a shadowed id; a project `pmm.yml` machine wins inside the project; image `from:` searches the same or lower sources, and naming its own name starts one source lower; a shadowed build is kept as `meta@<source>.yml` | `catalog.sh`; `lib/pmm/sources.sh:40-47`; `lib/pmm/image.sh:24-34`; `lib/pmm/registry.sh:11-32` |
| Settings precedence | machine value > machine's profile > image's `machine.profile` | `settings.sh:170-185`; `bin/pmm:140-142` |
| State | DATA `~/.local/share/pmm/{machines,images,keys,networks}`; STATE `~/.local/state/pmm/{run,build,logs,ssh_config}`; CACHE `~/.cache/anfs/lists/pmm/image_list.tsv`; which machines hold a build is found by scanning, not recorded | `bin/pmm:52,144-146,239-243` |
| Config | `~/.config/pmm/pmm.env` (links to core), `machines/{images,networks}` (local source, empty) | `ls` |
| Named by | machine → `image:`, `media:` (iso ids), `profile:`, `interfaces[].network`; image → `from:`, `iso.<arch>`; stacks `machines:` (no stack uses it); test fixture `anfs-dev/packages/dev/tests/roundtrip-macos` names `anfs-test-macos` | `bin/pmm:110-127` |
| Actual references | `anfs-dev/anfs-test-macos` machine → image `anfs-test-macos`; `anfs-dev/anfs-dev` image `from: debian-13` (core); `core/debian-13` → `iso: debian-netinst@13.7.0`; `core/fedora-44` → `fedora-server-netinst@44`; no machine sets `profile:` | files |
| Layering used | implemented for every pmm kind; no name is defined in two sources; the one cross-source link is the `from:` above | counts |
| List output | `pmm list -a --json`: `{machine, status, image, address, from}`; `from` is `"source/anfs-dev"` for a source definition, a `pmm.yml` path for a project machine, null for `pmm run` (`happy`). `pmm image list --json`: `{image, status, arch, key, disk, backend, user, sshkey, held[], built, tested}`. `pmm network list --json`: `[]` | commands |

**Four-part test**

| Kind | 1 definition | 2 lifecycle | 3 layering | 4 named by others |
|---|---|---|---|---|
| image | yes | yes (build/test/prune; meta.yml, status unbuilt/built/stale) | shadowing + `from:` self-override; not used | yes (`from:`, machine `image:`) |
| machine (source) | yes | yes (defined/stopped/running; disk + state.yml) | shadowing; not used | only a test (`roundtrip-macos`); stacks could, none do |
| machine (project `pmm.yml`) | yes (outside sources) | yes | wins inside the project | no |
| network | yes (format exists) | yes (create, state.yml) | shadowing; no definitions anywhere | machine `interfaces[].network` (none in use) |
| profiles.yml | settings, not a definition with a lifecycle | no | first match per name | machine `profile:` (none in use), image `machine.profile` |

## 4. psm: skills

| Aspect | Fact | Evidence |
|---|---|---|
| Kinds | skill; "repo" (a row `<config>\|<repo>\|<skills>\|<agents>`); agents | `bin/psm:54-61,182-214,343-380` |
| Origins | (a) every source's `skills/<name>/SKILL.md`, as a repo named by the source alias (`bin/psm:6-7,102-104,150-165`); (b) `~/.config/psm/*.yml\|*.yaml`, `sources: [{repo, skills?, agents?}]`, where `repo` is `owner/repo`, a URL, or a local path; `psm repo add` writes one (`bin/psm:127-146,203-213,261-299`); (c) the outside CLI: `npx --yes skills@${ANFS_SKILLS_CLI_VERSION:-latest} … -g` does every install (`lib/skill.sh:40-47`); remote repos are fetched by it | cited |
| Agents | from ppm trackers' `meta.agent` (`~/.local/state/ppm/installed/*/*.yml`); an entry's `agents:` overrides | `lib/skill.sh:67-84,188` |
| Resolution | source rows first in source order, then config files; an argument is tried as a source alias, then as a config name; `psm install` takes only `source/` or `source/skill`; no bare-name lookup, no shadowing; two sources with the same skill name would both `skills add` into the same `~/.agents/skills/<name>`; `prune` matches by bare name | `bin/psm:184-192,416-433,475,483` |
| "local" | there is no `local` alias in psm's code. Configs are named by file name, even though `AGENTS.md:1373` lists psm as having the implicit `local` source | `bin/psm` grep |
| State | none of psm's own (`~/.local/state/psm` does not exist); installed = `npx skills list --json -g`; the CLI's files are `~/.agents/skills/<name>` and `~/.agents/.skill-lock.json`; status ok/partial/missing | `lib/skill.sh:137-140,169-174,230` |
| Config | `~/.config/psm/example.yml` only (links to core); nothing declared | `ls` |
| Leftover | `~/.local/share/psm/{cnfs,services,skills}` (`skills/` holds `pcm-containers`, `cnfs`, `lgat`, `cnfs.yml`, `core.yml`, `lgat.yml`); `example.yml` and `psm/AGENTS.md:41` describe a `builtin` repo at `~/.local/share/psm/skills` that no code reads; `implode` deletes `PSM_DATA_HOME` | `bin/psm:555,566`; `ls` |
| Named by | stacks `skills:` (no stack uses it); packages only indirectly (`meta.agent`); no package.yml names a skill | `AGENTS.md:42-63` |
| Layering used | no duplicates: core has 4 (anfs-bug-report, anfs-interactions, pcm-containers, pmm-images), stack has 2 (chorus, chorus-hello) | `ls` |
| List output | `psm list --json`: `{skill: "<config>/<name>", status, config, repo}`; 6 rows, all ok; `config` is the source alias; `repo` is the resolved path. `psm repo list --json`: `{repository, status: null, config}`, 2 rows (stack, core) | commands |

**Four-part test**

| Test | Result | Evidence |
|---|---|---|
| 1 definition | yes (SKILL.md in sources); also remote repos declared in config | above |
| 2 lifecycle | yes, but the state is the npx CLI's (`.skill-lock.json`), not psm's | `skill.sh:137-140,230` |
| 3 layering | not implemented (no bare-name resolution) | above |
| 4 named by others | stacks may (none do); spaces' `skills:` name remote repos or paths, not source skills | section 5 |

## 5. wsm: spaces

| Aspect | Fact | Evidence |
|---|---|---|
| Kind | space: any directory under `<source>/spaces/` holding `space.yml`, at any depth; id `<source>/<path>`; keys `depends, repositories, skills, links, files` | `bin/wsm:1-11,246-262,1209-1222` |
| Origins | sources' `spaces/` only. There is no local definition directory: `~/.config/wsm` holds only `wsm.env` (links to core) | `ls` |
| A space's `skills:` | relative, `~` or absolute paths (resolved from the space.yml directory) or remote repos (`*` when no list); installed per project with `cd <dir> && npx skills add <repo> -y -s … -a …` (no `-g`); state `<dir>/skills-lock.json`, `<dir>/.agents/skills`; skipped with a warning when there is no npx | `bin/wsm:1425-1467,1496-1556`; `lib/skill.sh:48-54,181-216` |
| In use | `anfs-dev/spaces/space.yml:8-11`, `cnfs/spaces/partitia/space.yml:7-10` and `lgat/spaces/spikes/space.yml:15-20` all pull from `mattpocock/skills`; none points at a source's `skills/` | files |
| Resolution | `ANFS_NAME_NEST=true`, `ANFS_RESOLVE_MARKER=space.yml`, `ANFS_RESOLVE_FIRST=true` ("spaces do not layer like packages"); a first segment that is a source alias wins over a path | `bin/wsm:88-93`; `resolve.sh:76-84,157-158` |
| State | "Nothing is recorded": installed = `<root>/<source>/<path>/space.yml` is a link; `$WSM_STATE_HOME/backup/` only from `install -f`; leases in `~/.local/state/anfs/leases/` | `bin/wsm:18-24,174,841-846` |
| Leftover | `~/.local/state/wsm/{installed/{cnfs,core,lgat}.yml, stow/, workspaces}` (Sep-Oct), an older format that current wsm does not read | `ls` |
| Named by | `depends:` (implemented, no space uses it); stacks `spaces:` (none use it) | `bin/wsm:1761-1769,1837-1838` |
| Layering used | not implemented (first wins); spaces per source: rjayroach 1, lgat 3, cnfs 4, anfs-dev 2, anfs-admin 1, rws 1 | counts |
| List output | `wsm list --json`: `{space, status, dir, note, missing, wrong, in_the_way, leftover, id, coordinator}`; the origin is only the source prefix of `space`; a source's root space is the bare alias (`anfs-dev`) | command |

**Four-part test**

| Test | Result | Evidence |
|---|---|---|
| 1 definition | yes | space.yml in sources |
| 2 lifecycle | yes (install/remove; status from links, no record) | `bin/wsm:18-24` |
| 3 layering | no (`ANFS_RESOLVE_FIRST`) | `bin/wsm:92-93` |
| 4 named by others | implemented (`depends:`, stacks), unused | above |

## 6. anfs: stacks

| Aspect | Fact | Evidence |
|---|---|---|
| Kind | stack: `stacks/<name>/stack.yml` with `stacks, packages, skills, spaces, containers, machines` (each entry `source/name`, optionally `{status:}`) | `lib/stacks.sh:1-27` |
| Origins | sources' `stacks/` only: `core/system`, `rws/backplane`; there is no local directory | `stacks.sh:107-120,305` |
| Resolution | `anfs_find stacks` (resolve.sh); `stacks:` use the dependency rule; the order is anfs's (`STACK_KINDS="packages skills spaces containers machines"`) | `stacks.sh:28-38,107-130`; `AGENTS.md:61-62` |
| State | `~/.local/state/anfs/stacks/<source>/<name>.yml`, one per installed stack: every resource, `from:`, `before:`; present: `core/system.yml` | `stacks.sh:18-21`; file |
| Named by | other stacks' `stacks:` (none do) | files |
| Layering used | not used (no stack name in two sources) | counts |
| List output | `anfs ls --json`: `{stack, status, version}`: `rws/backplane` null, `core/system` `partial` | command |

**Four-part test**: 1 yes; 2 yes (install/remove, record); 3 has resolution but no merge, not used; 4 yes (`stacks:`), unused.

## 7. iso: the ISO catalog

| Aspect | Fact | Evidence |
|---|---|---|
| Kind | catalog entry: "product" (a `find:` page plus pinned `releases:`) or "fixed" (url plus checksum) | `lib/iso.sh:27-45` |
| Origins | `~/.config/anfs/isos.yml` (`ANFS_ISO_LOCAL_CATALOG`; absent; written by `iso catalog add`), then each source's `isos/isos.yml`; outside feeds: the `find:`, `url:` and `checksum_url:` pages of publishers | `iso.sh:86,100,219-227` |
| Resolution | the first catalog that has the id replaces it whole; `ANFS_ISO_ID_SOURCE` records the winner; `<source>/<id>` is refused unless that source's entry is the one that counts | `iso.sh:42,241-251,262-277,291-299` |
| Config split | settings in `~/.config/iso/iso.env` (`anfs_tool_paths iso`), the local catalog in `~/.config/anfs/` | `bin/iso:26`; `iso.sh:100`; `ls` |
| State | store `~/.cache/anfs/isos/` (holds `debian-13.7.0-arm64-netinst.iso` plus `.sha256`, and a `<file>.id` sidecar); found releases `~/.cache/anfs/iso-releases.tsv` (absent) | `iso.sh:99,405` |
| Named by | pmm images `iso.<arch>: <id>@<version>`; machines `media:` | section 3 |
| Layering used | no id in two catalogs (stack 9, core 2); core keeps its own because "stack's catalog is not below core in priority" | `AGENTS.md:390-394` |
| List output | `iso src ls --json`: `{source, catalog, entries, status}`: local (0, "none yet"), stack (9), core (2) | command |

**Four-part test**: 1 reference data (pins versions and checksums; shared); 2 the catalog entry has no install/remove; the downloaded file does (fetch/prune in the store); 3 whole-entry override, not used; 4 yes (images).

## 8. Stack tools

No tool outside core sources `lib/resolve.sh` or `lib/catalog.sh`, in any source (grep over stack, rjayroach, rws, cnfs, anfs-dev). anfs-dev's `anfs-work` uses `gitsrc_*` only to find sources. All paths in this section are under `S/stack/packages/<pkg>/home/.local/`.

| Tool (package) | Kinds | Origins of definitions | Resolution | State / generated | Named by | Live on this machine |
|---|---|---|---|---|---|---|
| vsm (`vsm`) | accounts, vaults, items, secrets, backend plugins | `~/.config/vsm/{accounts,vaults}.yml`, which must be links into exactly one source's `packages/vsm/home/.config/vsm/` (`lib/vsm/source.sh:2-4,45-60`); backend plugins `~/.local/lib/vsm.d/<pkg>/<type>.sh` shipped by other packages (stack/op → 1password) (`plugin.sh:4-8`); the outside vault service | own: links, else `--source`, else `VSM_SOURCE`, else the only user source (`source.sh:69-94`); one source, no layering | writes `$XDG_STATE_HOME/fnox/imports.d/vsm.toml` (`backend.sh:108-134`) and into the **source checkout** (`<src>/packages/fnox/.../secrets.toml`, `secrets.sh:6-17`) | `stack/op` depends; vsm depends on `anfs, fnox` | accounts/vaults link to `rjayroach/packages/vsm` (a data-only same-name package); `vsm.local.env` has `VSM_SOURCE=rjayroach`; no `~/.local/state/vsm`. The list commands were not run (they call `op`) |
| ovm (`obsidian`) | vaults, vault spaces, links to wsm spaces, docs/tasks | vaults = entries of `$OVM_VAULTS_HOME` (`~/vaults`) with `vault.yml` (`bin/ovm:6-8,63`); `~/.config/ovm/links.yml` + `links.local.yml` (`:70-71`); plugin pins `~/.local/lib/ovm/plugins.yml` (`:540-560`); plugin downloads | own: `links.yml` then `links.local.yml` adds (it cannot remove); writes go to `links.local.yml` when `links.yml` is a link from a layer (`:1366-1372`) | `$OVM_STATE_HOME/{links,links.lock}` (`:65-67`) | `rjayroach/packages/pjm` depends on obsidian; wsm callbacks (`install.sh:8-10`) | `~/.config/ovm` holds only `ovm.env`; no `~/vaults`; `ovm list --json` → `[]` (`name,id,status,path`) |
| cim (`cloud-infrastructure-manager`) | sites, layer entries, devices, tofu kinds | sites = dirs with `site.yml` in `$CIM_SITES_DIR` (a project repo outside anfs) or found walking up from cwd (`sh/site.sh:1-24`); kinds `~/.local/lib/cim/kinds/<kind>/` (`entries.sh:43-52`); skeleton `lib/cim/skel/site`; devices from nmap | own: `--site`, cwd, `CIM_SITE`, the only site (`site.sh:47-50`) | `~/.local/state/cim/sites/<site>/…` (`paths.sh:3-8`), `~/.local/share/cim` | nothing depends on it; it depends on ventoy, pikvm | not installed (no config/state dir, not on PATH) |
| chorus (`chorus`) | projects, skips, harness adapters, documents | `~/.config/chorus/projects/<name>.yml` (hand-written or `project add`) (`bin/chorus:6-12,517`); docs = `*.md` with frontmatter in a named dir; reads ppm trackers for harnesses (`:1217`) | one directory | `~/.local/state/chorus/skips.jsonl` (`:519`), `$CHORUS_CACHE_HOME/projects.tsv` (`:518`) | `rws/packages/tmuxinator/package.yml:4`; skills `stack/skills/chorus{,-hello}` | `projects/anfs.yml`; `hubs.d/` (6) and `repos.d/` (7) are all **dangling** links, and current code never mentions them; `chorus project list --json`: 1 row (`project, level, source, repos[], source_type, file`) |
| tsm (`tailscale`) | none (one declarative config) | `~/.config/tailscale/config.yml` (tailscale's dir, not tsm's) + optional `fnox.toml` (`bin/tsm:49-50,159`) | layering only through ppm: `rjayroach/packages/tailscale` ships `config.yml` over `stack/tailscale` | - | - | not installed |
| ventoy (`ventoy`) | disks, ISOs (store/disk), plugin files | the ISO catalog is core's (`lib/iso.sh`); release pin `~/.local/lib/ventoy/pins.yml` (`bin/ventoy:39-41,392-397`); disk record `ventoy/anfs.json` on the stick (`:44`) | the iso catalog's | shares `~/.cache/anfs/isos` with pmm | cim depends; `rws/stacks/backplane` | `~/.config/ventoy/isos.yml` is a **dangling** link into `~/.local/share/ppm/utils/`; ventoy does not call `anfs_iso_cli` (only `S/core/.../bin/iso` does), although `S/stack/AGENTS.md:50-52` says ventoy adopts the iso group |
| remotefs (`remotefs`) | mounts | `~/.config/remotefs/mounts.yml` (a plain file) (`bin/remotefs:41,86`) | one file | - | - | `remotefs list --json`: 1 row (`label, remote, mountpoint, state`) |
| cnfs (`cnfs/packages/rails`) | rails recipes, engine catalog | first match over `CNFS_RECIPES_PATH`, `CNFS_APPS_HOME`, `~/.config/rails/recipes` (`bin/cnfs:6-9`); `~/.config/rails/catalog.rb`; recipes shipped in the package's `home/.config/rails/recipes` | own path search | - | - | - |
| pjm (`rjayroach/packages/pjm`) | - | `$PJM_CONFIG_HOME/{config.yml,questions.json,never-send}` | - | `~/.local/state/pjm/*.jsonl` (`bin/pjm:30,59-65`) | - | none present |

opm, pikvm and gem-local keep only settings or a single list (`~/.config/ruby/local-gems`). None of them has a catalog of named definitions.

Other pre-anfs leftovers in `~/.config` (from `find -L ~/.config/<tool> -type l`, which lists broken links): `~/.config/pim/` (a Jan 2026 image tool with `builds.d, isos.d, profiles.d, targets.d, preseeds.d, installs.d`, every entry a dangling link into `~/.local/share/ppm/pdt-ppm/`), `~/.config/pcm/{registry.yml,system.list}`, `~/.config/ppm/ppm.conf`, `~/.config/ventoy/isos.yml`, `~/.config/chorus/{hubs.d,repos.d}/*`. `~/.local/share/ppm.pre-anfs/` exists, and `~/.local/share/ppm/` does not.

## 9. Cross-tool comparison

### Origins per tool

| Tool / kind | Source dir | Local (config) dir | Project file | Outside origin | Undefined instances | Resolver |
|---|---|---|---|---|---|---|
| ppm package | `packages/` | - | - | brew/cask/system/mise (pointed to by a package) | trackers of packages no source has any more (listed by `ppm list`) | resolve.sh, layers merge |
| pcm service | `containers/` | `~/.config/pcm/containers` (`local`, first) | - | OCI registry (named by compose) | - | catalog.sh, shadow |
| pmm machine | `machines/` | `~/.config/pmm/machines` (`local`, first) | `pmm.yml` (`@/<project>/<name>`) | - | `pmm run` (settings in DATA state.yml) | catalog.sh, shadow |
| pmm image | `machines/images/` | `~/.config/pmm/machines/images` | - | ISO via iso catalog | - | catalog.sh + `from:` |
| pmm network | `machines/networks/` | `~/.config/pmm/machines/networks` | - | - | `network create` (DATA state.yml) | catalog.sh |
| pmm profile | `machines/profiles.yml` | - | - | - | - | own, first match |
| psm skill | `skills/` | `~/.config/psm/*.yml` (named by file, after sources) | - | `npx skills` (installs everything; remote repos) | whatever `npx skills list -g` reports | own, no bare names |
| wsm space | `spaces/` | - | - | - | - | resolve.sh, first only |
| wsm space `skills:` | - | - | the space's `space.yml` | `npx skills` (project scope) | - | own |
| anfs stack | `stacks/` | - | - | - | - | resolve.sh |
| iso entry | `isos/isos.yml` | `~/.config/anfs/isos.yml` (first; settings in `~/.config/iso/`) | - | publishers' release pages | - | own, first id |
| vsm | `packages/vsm/` (data package, one source) | links only | - | vault service via plugins | - | own |
| ovm, chorus, cim, remotefs, cnfs | - | own config dir | cim site repo | ovm plugin downloads | - | own |

### Same idea, done differently

| Idea | Variants found |
|---|---|
| Lookup library | resolve.sh (ppm, wsm, stacks) vs catalog.sh (pcm, pmm) vs own code (psm, iso, every stack tool) |
| Same name in two sources | merged layers (ppm) / whole shadow, listed as `shadowed` (pcm, pmm) / first only, the rest invisible (wsm) / whole-entry replace (iso, profiles) / both installed into the same target (psm) |
| Local definitions | `local` alias at index 0 (pcm, pmm) / named config files after the sources (psm) / `~/.config/anfs/isos.yml` under anfs's config dir, not iso's (iso) / none (ppm, wsm, stacks) / links that must point into a source (vsm) / `links.local.yml` added to a shipped file (ovm) |
| Remote origins | named inside a definition (compose image, package `brew:`, image `iso:`) vs a parallel list (psm configs; wsm `skills:` of remote repos) |
| What "installed" is | tracker files (ppm, stacks) / podman labels (pcm) / links (wsm) / an outside CLI's lock file (psm, wsm skills) / DATA state.yml + STATE run dir (pmm) / file in a cache store (iso) |
| Origin in list JSON | `source/name` in the first key (ppm, pcm, psm, wsm, stacks, pmm images); plus a `from` key (pmm machines: `source/<src>`, a `pmm.yml` path, or null); plus `config`/`repo` keys (psm); a `source` column (iso src ls, chorus) |
| Dependency between definitions | `depends:` (ppm, wsm), `x-pcm.depends_on` (pcm), `from:` (pmm images), `stacks:` (stacks); every one obeys the same-or-lower-source rule except pcm's, where a plain name is the highest-priority match (`lib/pcm/sources.sh:17-19`) |

### Four-part test, summary (facts as found)

| Kind | 1 definition | 2 lifecycle | 3 layering means something (implemented / used) | 4 named by others (implemented / used) |
|---|---|---|---|---|
| packages | yes | yes | yes / yes (10 names) | yes / yes |
| containers | yes | yes (no tracker) | shadow / no | yes / yes (`core/system` → `core/ui`) |
| skills | yes | yes (outside CLI's state) | no / no | stacks / no |
| spaces | yes | yes (links) | no (first wins) / no | yes / no |
| stacks | yes | yes | no merge / no | yes / no |
| machine images | yes | yes | shadow + `from:` / `from:` once | yes / yes |
| machines (in sources) | yes | yes | shadow / no | stacks / no (a test names one) |
| networks | yes | yes | shadow / no definitions exist | machines / no |
| profiles.yml | no (settings) | no | first match / no | machines, images / no |
| iso catalog | reference data | the store files, not the entries | replace / no | images / yes |

## Observations

- **Split brains confirmed.**
  - psm has three origins: the sources' `skills/`, `~/.config/psm/*.yml`, and npx remote repos. It keeps no state of its own; the state is npx's lock file.
  - wsm has a second, separate path into skills: a space's `skills:` installs through npx at project scope. All three uses name `mattpocock/skills`, and none names a source skill.
  - iso keeps its local catalog in anfs's config dir and its settings in its own.
  - pmm machines have four origins: local, sources, a project `pmm.yml`, and undefined `pmm run` machines.
- **`AGENTS.md:1373` vs the code.** It says pcm, pmm and psm have the implicit `local` source. Only pcm and pmm do. psm's local configs are named by file and come after the sources.
- **Same name in two sources.** Layering is used only by ppm (10 names). No container, skill, space, stack, machine, image, network, profile or ISO id is defined in more than one source.
- **Implemented but unused name references.** Stack `skills:`/`spaces:`/`machines:` entries, wsm `depends:`, machine `profile:` and `interfaces[].network` are all implemented, and nothing uses them. Machine definitions in sources: one exists (`anfs-dev/anfs-test-macos`), and only a test names it.
- **Duplicate list mechanisms.** Two shared lookup libraries (resolve.sh, catalog.sh) do the same job with different rules: merge vs shadow, and local-first vs no local. pcm's `x-pcm.depends_on` does not follow the same-or-lower-source rule that ppm, wsm, stacks and pmm `from:` follow.
- **What `anfs src list` reports.** `provides` omits `isos` (it is not in `GITSRC_DIRS`), and the `machines` entry covers machines, images, networks and profiles alike.
- **Stack tools.** None use the anfs resolvers. Each keeps its own single-place config, or (vsm) requires links into exactly one source and writes into that source's checkout.
- **Pre-anfs residue.** Many dangling links and unread files are left over: `~/.config/pim/`, `~/.config/pcm/{registry.yml,system.list}`, `~/.config/ppm/{ppm.conf,system.list}`, `~/.config/ventoy/isos.yml`, `~/.config/chorus/{hubs.d,repos.d}`, `~/.local/share/pcm/sources/core`, `~/.local/share/psm/*`, `~/.local/state/wsm/{installed,stow,workspaces}`.
- **Docs vs code.**
  - `~/.config/anfs/system.list` is a plain file, though its header says it is a stow symlink.
  - `S/stack/AGENTS.md:50-52` says ventoy adopts the iso group; ventoy does not.
  - psm's `example.yml` and `AGENTS.md:41` describe a `builtin` repo that no code reads.
