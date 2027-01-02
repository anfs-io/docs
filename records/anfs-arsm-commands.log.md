---
status: done
summary: pcm provision/deprovision renamed bind/unbind (hooks too, no alias), pmm logs, space.yml's unused features dropped and its containers:/machines: references, a stack's spaces: gone (core c2e28fb: pcm 0.11.0, pmm 0.6.0, anfs 0.25.0, wsm 0.17.0; stack ca2be8b; anfs-dev 5901a08: dev 0.1.22; cnfs f29f3c0: rails 0.1.7)
started_at: "2026-12-15"
completed_at: "2026-12-15"
---

# Log: records/anfs-arsm-commands.md (core c2e28fb, stack ca2be8b, anfs-dev 5901a08, cnfs f29f3c0)

Worked in worktrees (`~/work/pmm-08/{core,stack,anfs-dev,cnfs}`, branch `pmm-08`), fast-forwarded
into main, not pushed; worktrees and branches removed. core and cnfs were merged together (cnfs
calls `pcm bind` from the moment pcm 0.11 is there). Status is `done`, not `verified`: no VM was
booted and no real container run, so `pmm logs` and the renamed hooks have run only against the
stubs.

## What was built

**pcm (0.11.0): `provision`/`deprovision` are `bind`/`unbind`** (decision 1: a clean rename, no
alias).
- `pcm bind <service> --as NAME [k=v...]` and `pcm unbind ...`, the same form and output as
  before (`lib/pcm/bind.sh`, was `provision.sh`); messages say binding/bound/unbinding/unbound.
- The hook files are `<service>/bind` and `<service>/unbind`; deps.sh runs `bind` (`bind_dep`,
  was `provision`). The env it leaves (`PCM_<NAME>_*`) is unchanged.
- `unbind` runs only on `pcm remove`; `pcm down` keeps the data and the credentials (decision 2;
  as before, now said in the comments and `pcm help dependencies`).
- The old names: `pcm provision`/`deprovision` exit 64, `'pcm provision' is now 'pcm bind'` (next:
  `pcm help dependencies`); a definition with a `provision`/`deprovision` hook file fails validate,
  naming the file to rename (`check_old_hooks`).
- `provision` stays pmm's word (configuring inside a guest).
- README, AGENTS.md, `pcm help dependencies` and the `pcm-containers` skill say bind/unbind.

**stack: the hooks renamed** (`git mv`): postgres, valkey, glitchtip, authentik (`bind` and
`unbind`), traefik (`bind`); comments and READMEs in those and dockge, n8n. Versions: glitchtip
0.3.0, valkey 0.2.0, authentik 0.5.0, postgres 0.2.0, traefik 0.2.0, dockge 0.1.2, n8n 0.1.2.
telemetry's grafana "provisioning" is Grafana's word and stays.

**cnfs (rails 0.1.7)**: `cnfs services` calls `pcm bind|unbind <svc> --as cnfs/<slug> ...` (help,
messages "pcm bind authentik exited N"); its rows keep `provisioned`/`deprovisioned`, cnfs's own
statuses, so what reads them is unchanged. cnfs.bats's pcm stub takes the new verbs.

**pmm (0.6.0): `pmm logs <machine> [-f] [-n N] [--provision]`** (decision 5).
- A machine's logs are in `$PMM_STATE_HOME/logs/machine-<flat name>/` (`mach_log_dir`), kept
  across `down`, taken by `remove`. qemu's serial console moved there (`serial.log`, was in the run
  directory); tart has no serial console, so `tart.log` is pmm's own log of the tart run, and the
  help says so; `--provision` the provision steps' log. None yet: exit 1, `has no <x> log yet`.
- `pmm init` was already on 07's file (Compose's keys): nothing to change.

**wsm (0.17.0): space.yml** (decisions 3 and 4).
- Dropped, each unused in every space on this Mac (rjayroach, lgat, cnfs, anfs-dev, anfs-admin,
  rws): `depends:` (only anfs-dev's acme fixture had one), `files:`, a repository's `ref:`, and
  every `links:` entry but `{src, dest}` (a directory as one link `docs/`, `{path, platforms}`).
  A space.yml that has one is `invalid`, each error saying what to do instead; nothing installed.
  wsm no longer uses `anfs_resolve` (`_space_deps` gone) nor files.sh's copies.
- Kept, because spaces use it: the `skills:` map form (`{repo, skills}`), so the plan's line
  dropping it did not apply (decision 3: drop what the search shows unused).
- **`containers:` and `machines:`**: references (a name or `source/name`, as a stack's lists),
  checked (another form: `invalid`) and shown (`wsm ls <id> --json`: `containers`, `machines`),
  never started: `pcm up`/`pmm up` do (decision 4: declared only). The plan's "installed with the
  space, claimed as `space:<id>`" was the alternative decision 4 set aside.
- `wsm new`'s template and `wsm help install` show the two stanzas, not the dropped keys.

**anfs (0.25.0): a stack's `spaces:` is gone** (unused: no stack.yml had one). A stack naming
`spaces:` exits 64, `spaces: is no longer a stack's (a space is installed with wsm install)`.

**anfs-dev (dev 0.1.22)**: the acme fixture's `main/tech` space no longer depends on `main/org`;
the round trips' check reads "org and tech installed" (both come from `anfs src install acme`).

## Tests

Each named file alone under `env -i`, a temp HOME with every XDG dir inside, `timeout`,
`</dev/null`, `ANFS_TESTS_PMM_PCM=1`. Every pmm and pcm file, anfs `stacks.bats` and
`sources.bats`, and wsm's `install`, `links`, `manage`, `move`, `skills`, `events`, `ids`,
`coordinator` on main (core 43d1cad) and on the branch: the same failures and no others, all
already in BACKLOG (pmm `image-validate.bats` 2; pcm `edges.bats` 8-13, `manifest.bats` 8, 9, 21,
`bind.bats` 3 (was `provision.bats` 3), `run.bats` 11, `toolkit.bats` 3; wsm `skills.bats` 5).
cnfs `cnfs.bats` with `ANFS_TEST_LIB` at core's lib (main and branch: only 1 fails, on main too,
now in BACKLOG). New or changed: pcm `bind.bats` (the old names), pmm `machine.bats` (logs),
`tart.bats` (tart.log), wsm `install.bats` (depends:, ref:, the references), `links.bats` (what
went), anfs `stacks.bats` (spaces: refused). Not run: pmm `tests/e2e`, the round trips, anything
that boots a VM or a real container.

## For the person

- **A definition of your own with a `provision`/`deprovision` hook** fails `pcm validate`:
  rename it `bind`/`unbind` (none outside core and stack on this Mac).
- **Scripts calling `pcm provision`/`deprovision`** must call `pcm bind`/`unbind` (cnfs was the
  only one, updated here). `~/spaces/cnfs/partitia`'s notes (ROADMAP.md 134, DIAGRAMS.md, a 2026-10
  note) still name `pcm provision`: history, left as written.
- A space.yml elsewhere (another machine) with `depends:`, `files:`, `ref:` or a directory link
  becomes `invalid`: `wsm ls` says which and what to do.

## Left

- The `skills:` map form, kept (three spaces use it): BACKLOG.
- cnfs's rows still say `provisioned`/`deprovisioned` (its own words; renaming them would change
  what reads cnfs's output).
- `records/anfs-x603-provision.md` keeps its name (history); bind.bats's header names it.
