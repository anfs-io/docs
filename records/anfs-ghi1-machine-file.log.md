---
status: done
summary: pmm.yml in Compose's terms (volumes, networks, environment, depends_on, x-), Compose's project identity with adoption of the old names, networks out of sources, pcm's project files (core 43d1cad: pmm 0.5.0, pcm 0.10.0, anfs 0.24.1; anfs-dev 8dd0fe6: dev 0.1.21, anfs-test-macos 0.2.0)
started_at: "2026-12-15"
completed_at: "2026-12-15"
---

# Log: records/anfs-ghi1-machine-file.md (core 43d1cad, anfs-dev 8dd0fe6)

Worked in worktrees (`~/work/pmm-07/{core,anfs-dev}`, branch `pmm-07`), fast-forwarded into
main, not pushed; worktrees and branches removed. Status is `done`, not `verified`: no VM was
booted (no pmm e2e, no round trip), so 9p mounts at guest paths, tart's links and project
networks on libvirt have run only against the stubs.

## What was built

**pmm (0.5.0)**
- **Compose's keys** in a `pmm.yml` entry and a source's `machine.yml` (one parser, `PMM_KEYS`):
  `volumes:` (`HOST:GUEST[:ro|:rw]` or `{source, target, read_only}`; HOST relative to the
  file's directory, `/*` each directory under it at `GUEST/<dir>`), `networks:` (a list of names,
  or `name: {ipv4_address, mac_address}`), `environment:` (map or `KEY=value` list: what the
  provision steps see, pmm's own names winning), `depends_on:` (the same file's machines; `up`
  with none named starts them in that order, a cycle is an error), `x-*` (ignored).
- **Old keys: a clean break.** `shares:` and `interfaces:` fail validate with `shares: is now
  volumes: (HOST:GUEST[:ro], the guest path where it is mounted: "anfs-ghi1-machine-file.md:/work")` and the same for
  `networks:`. `pmm run --share` is `--volume HOST:GUEST[:ro]` (relative from the current
  directory); `pmm show` prints `Volumes:` (`volumes` in `--json`) as written.
- **Mounted at the guest path.** qemu: a 9p export per volume, tagged with GUEST's basename
  (`vol_tag`, made unique, at most 31), mounted over ssh at GUEST (`sudo -n mkdir -p` and `mount
  -t 9p`). tart: `--dir=<tag>:<host>[:ro]` as before, then pmm links each GUEST that does not exist
  to `/Volumes/My Shared Files/<tag>` with the boot account's sudo (askpass), warning when a path at
  `/` needs `synthetic.conf`.
- **Project identity: Compose's rule** (`project_id`): the directory's name, normalized, or the
  file's top-level `name:`. Two directories of one name collide: `up` refuses a machine of the
  name another file made ("give one of them a name:"). Machines made under the pre-0.5
  `<dir>-<8 hex>` name show as `renamed` in `pmm list -a`; the project's next `up` adopts a stopped
  one (`mach_rename`: directories, tart VM and its snapshots, libvirt reservations, record) and
  refuses a running one with `pmm down <old>` as next. A moved project's `up` takes its machines
  back (rewrites the record's `file:`).
- **Networks out of sources** (records/shqle1y94k-catalog.md, decided 2026-12-15): `machines/networks/` and
  `load_networks` are gone; a host's networks are `~/.config/pmm/networks.yml`
  (`PMM_NETWORKS_FILE`, listed as `local/<name>`) or `pmm network create`; `pmm network install
  source/` is refused with why. A `pmm.yml`'s `networks:` are the project's own, made as
  `<project>_<name>` with its first machine on one and removed with its last (`project_nets_gc`);
  `external: true` (optionally `name:`) names a host network. libvirt names longer than 11
  characters become `pmm-<8 hex>` (`net_lv`).
- `pmm help projects`, `definition` and `networks` rewritten; `pmm init`'s starter uses the new
  keys.

**pcm (0.10.0)** — `lib/pcm/project.sh`
- Any Compose file (`compose.yaml`, `compose.yml`, `docker-compose.y*ml`) found from the current
  directory upwards short of `$HOME`, or `pcm -f FILE` / `PCM_FILE`, is a project; a definition's
  own directory never is. The project is `@/<project>` inside pcm, run as compose project
  `<project>` (so `podman compose` there drives the same containers); its services are
  `<project>/<service>`, and in the directory a plain name is the file's service first.
- `up`, `down`, `validate` with none named act on the project; `list` and `ps` show only its
  services (`-a`: everything); a service picked by name is compose's argument (`up web`) or `-s`
  (`exec`, `shell`, `logs`, `run`).
- Its volumes are Compose's: named volumes (`<project>_<name>`) and bind mounts as written; only
  an anonymous one fails validate. pcm's own places for it (`svc_volumes`, `pcm_state_dir`,
  `pcm_local_env`, `override_file`) are under `projects/`, never a catalog service's of the same
  name. No `container.yml` needed; variables are Compose's (`.env`) unless an `.env.schema` is
  there. `x-pcm.depends_on` names anything in the catalog. Snapshots and reset refuse a project.
- `pcm init [image] [--name N]` writes a starter; `pcm help projects`.

**anfs (0.24.1)**: a comment in `paths.sh`. **Docs**: core AGENTS.md (pmm's keys, projects,
networks; pcm's projects; the `--json` key tables), the `pcm-containers` skill (a project is not a
definition). The `pmm-images` skill had nothing on the machine file.

**anfs-dev**: `machines/anfs-test-macos` (0.2.0) mounts the sources with `volumes:
["${ANFS_SOURCES_HOME}/*:/src:ro"]`; `roundtrip-macos` passes `--volume`; `ppm vm up`'s help;
the acme fixture's network and the pre-commit hook's `network.yml` kind removed (dev 0.1.21).

## Tests

Each named file alone under `env -i`, a temp HOME with every XDG dir inside, `timeout`,
`</dev/null`, `ANFS_TESTS_PMM_PCM=1`. Every pmm and pcm file was run on main (6ca4f4b) first and
then on the branch: the same failures and no others, all already in BACKLOG (pmm
`image-validate.bats` 2; pcm `edges.bats` 8-13, `manifest.bats` 8, 9, 21, `provision.bats` 3,
`run.bats` 11, `toolkit.bats` 3; `anfs/tests/pcm-local-env.bats` 2). Two on main pass now: pmm
`machine.bats` 3 and `network.bats` 6. New: pmm `project.bats` (16: identity, adoption on qemu and
tart, volumes, depends_on/environment, a moved project), `network.bats` (12: networks.yml, a
project's networks); pcm `project.bats` (8). pcm's `validate.bats` and `sources.bats` (changed
by 06) run and pass. anfs-dev `hooks.bats` passes. Not run: pmm `tests/e2e`, the round trips,
anything that boots a VM.

## For the person

- **`~/scratch/vm-mac/pmm.yml` must be edited by hand**: `shares: ["${ANFS_SOURCES_HOME}/*:ro",
  ".:work"]` is now a validate error. The same mounts: `volumes:
  ["${ANFS_SOURCES_HOME}/*:/src:ro", "anfs-ghi1-machine-file.md:/work"]` (choose the guest paths you want; each source is
  then at `/src/<alias>`).
- Its machine `vm-mac-b8fb5a1f/mac` is `renamed` in `pmm list -a`: `pmm down vm-mac-b8fb5a1f/mac`
  if it runs, then `pmm up` in `~/scratch/vm-mac` adopts it as `vm-mac/mac`.
- `pmm run --share` is `--volume HOST:GUEST[:ro]`. Networks you want on the host go in
  `~/.config/pmm/networks.yml` (none existed in sources or `~/.config/pmm/machines/networks/`).

## Left

- Compose's `profiles:` (clashes with pmm's `profile:`): the person's question, in BACKLOG.
- pcm projects: snapshots/reset, reaching a project from outside its directory, completion of its
  services (BACKLOG).
