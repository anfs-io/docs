---
type: item
id: anfs-hsf3
title: "pcm upgrade: shared services' majors, checked against dependents' ranges, with the data migration"
kind: plan
state: dropped
unit_id: 2fsc6hvq0z
created_at: "2026-12-17T16:54:34+08:00"
closed_at: "2026-12-29T15:40:53+08:00"
repo_names: [kernel, extensions]
generated: {by: claude-code, at: "2026-12-17T16:51:58+08:00"}
needs: 
---

# pcm upgrade: shared services' majors, checked against dependents' ranges, with the data migration

The person, 2026-12-17: shared-service upgrades are a deterministic pcm command, not a skill
behaviour ("a skill is too non-deterministic once deployed"). Came out of
[anfs-0e16](anfs-0e16-shared-postgres-a-role-per-database.md), whose 17 to 18 upgrade of the
shared postgres was done by hand this once. The design below is the person's (2026-12-17); the
open questions of the first draft are answered in it.

## Spec

**Container-independent.** pcm owns the generic flow; a resource says whether and how it
upgrades through executable hooks beside its compose.yml, as with bind/unbind:

- `upgrade <old-tag> <new-tag>`: the data migration, run by pcm with the service stopped, its
  volume backed up and the new tag already pinned. Env: pcm's hook env (`PCM_SERVICE`,
  `PCM_PROJECT`, the resource's schema through varlock, `PCM_STATE_HOME`) plus
  `PCM_UPGRADE_DATA` (the service's volume dir), `PCM_UPGRADE_BACKUP` (this run's backup dir,
  where the hook may keep a dump), `PCM_UPGRADE_SOURCE` (`--from`'s dir; empty: the old data is
  in the volume), `PCM_UPGRADE_FROM_IMAGE`, `PCM_UPGRADE_TO_IMAGE`. Output to the run's log; a
  non-zero exit rolls the upgrade back.
- `upgrade_check <old-tag> <new-tag>` (optional): read-only, a line per thing the hook would do;
  `pcm upgrade -n` prints them. A non-zero exit means the upgrade cannot run as things are
  (it says why).
- Postgres ships both; valkey its own when its next major comes (RDB/AOF carry over: likely a
  no-op); an app ships one only if it needs one (most migrate their own database on start;
  GitLab's required upgrade stops would be its hook's precondition).

**Dependents declare what they support:** container.yml `requires: {<service>: "<range>"}`,
a major range: `"17-18"`, `"15-"` (no upper bound stated), `"-18"`, `"7.2-"`, `"18"`; a bound
compares at its own precision (`17-18` takes 18.4). `pcm validate` errors on a service no source
has and a range that does not parse, and warns when the service is not in `x-pcm.depends_on`. A
dependent without a range for it does not constrain it (the text output names it,
"unstated"). The dependents' READMEs keep the ranges with their evidence (`## Shared services`).

**`pcm outdated [service...]`** and **`pcm upgrade -n <service>`**: read-only, a row per image tag
variable (a compose `image:` whose tag is `${<X>_TAG}`), from the registry's tags (`podman search
--list-tags`; no pull, no lock). Tags compare by their numeric prefix at the pin's precision and
with its suffix (`18-alpine` against `19-alpine`; `18.4-alpine` against `18.7-alpine`). Keys:
`service`, `status` (`current`; `minor`: a newer tag in the same major; `major`: a newer major
every dependent allows; `blocked`: the newest major is excluded by a dependent's range;
`unknown`: the registry could not be asked or the tag does not parse), `pinned` (what runs:
local.env over the schema), `target` (what `pcm upgrade` installs: the newest tag every
dependent allows; null: none), `next` (the newest major out), `source` (the schema's default:
the source's own pin), `source_behind` (the source's pin is older than `pinned` or `target`: a
note says to bump it for every host), `variable`, `image`, `latest` (the newest in the pinned
major), `dependents`, `blocked_by` (`<dependent> <range>`), `steps` (`-n`: upgrade_check's
lines). The table: SERVICE STATUS PINNED TARGET NEXT SOURCE.

**`pcm upgrade [-n] [-y] [--to TAG] [--from DIR --from-tag TAG] <service>`**:

1. find the target (`--to`, else the newest tag every dependent allows); refuse when a
   dependent's range excludes it (naming it and its range), when it is a new major and the
   resource has no `upgrade` hook, when the resource has more than one tag variable, and
   while a dependent runs (`pcm down` it first);
2. pull the new image; stop the service; back up its volume to
   `$PCM_DATA_HOME/upgrades/<name>/<from>-<time>/` (`data/`, kept; the person deletes it);
3. pin: `<X>_TAG=<target>` in `~/.config/pcm/containers/<name>/local.env` (an explicit command,
   so writing CONFIG is allowed: core's XDG rule);
4. run the hook (none: a minor or patch is the new image and a restart);
5. start; wait healthy;
6. on a failure after the stop: the failed data moved into the backup dir (`failed-data/`), the
   backup copied back, the old pin restored, started again; exit 1.

`--from DIR --from-tag TAG`: the old data is DIR, left aside by a version `TAG` (the volume does
not hold it); the target defaults to the pin. pcm hands DIR to the hook and never changes it.

**The source's pin:** `pcm upgrade` pins this host only; `outdated` and `-n` say when the
source's `.env.schema` default is behind, so someone bumps it for every host.

**Postgres's hooks.** Major: a temporary old-major container on a copy of the old cluster
(`--network none`), `pg_dumpall` (kept in the backup dir), a new cluster initialised by the new
image on the volume as compose mounts it, the dump restored ("already exists" errors aside), then
bind's role and ownership step for each database (bind with `PCM_POSTGRES_CONTAINER`), and the old
cluster, when it was in the volume, moved aside to `pgdata-<major>.old` (check-data would refuse
it). Minor: nothing. upgrade_check: the old cluster found, its size, the new one's place, and a
refusal when that place holds a cluster already.

- **When** a dependent declares `requires: {postgres: "17-18"}` and postgres 19 is out, **`pcm
  outdated` shall** list postgres as `blocked`, naming that dependent and its range.
- **When** `pcm upgrade` targets a major and the resource has no `upgrade` hook, **it shall**
  refuse and change nothing.
- **When** the hook fails, **pcm shall** restore the backup and the old pin and start the old
  version.

## Plan

Slice 1 (this item): pcm's flow (`lib/pcm/upgrade.sh`: `cmd_upgrade`, `cmd_outdated`,
`requires:` in manifest.sh and validate), postgres's `upgrade` and `upgrade_check` (stack), the
ranges encoded in the dependents' container.yml (not gitlab's: another session has it; its
README says 17-18), core AGENTS.md's pcm section and the pcm-containers skill. Tests first: bats
with podman stubbed (`packages/pcm/tests/upgrade.bats`); postgres's hook against throwaway
containers (unique names, a temp dir, never pcm's volumes), bash 3.2 and 5
(`containers/postgres/tests/upgrade.bats`). Then this Mac's old cluster
(`~/.local/share/pcm/volumes/postgres/pgdata-17.old`, the shared postgres now 18): the command
proposed to the person, run only with their go-ahead.

Later: valkey's hook; several tag variables in one resource; dependents running during the
upgrade (stopped and started again by it); the registry API where podman cannot be asked.

**Was needed from the person:** the go-ahead for the real cluster: the command in the log's 2026-12-17
entry. Nothing has touched `~/.local/share/pcm/volumes/postgres` yet.

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done in passing by another item's commits (see the log)

### 2026-12-24

- state: ready → done (claude-code)

### 2026-12-17

Slice 1 built and landed: core@b68600c (core/pcm 0.17.0: `lib/pcm/upgrade.sh`, `pcm outdated`,
`pcm upgrade`, `requires:` in manifest.sh and validate, the dependencies help topic, AGENTS.md's
pcm section and "Lists and --json", the pcm-containers skill's `upgrade` hook and `requires:`) and
stack@1a83035 (stack/postgres 0.4.0: `upgrade`, `upgrade_check`, bind's `PCM_POSTGRES_CONTAINER`,
check-data's message naming `pcm upgrade --from`, the README's "Upgrading"; `requires:` in
authentik 14-18, glitchtip postgres 14- and valkey 7-, n8n 17-18, penpot 15-).

- Tests: core `packages/pcm/tests/upgrade.bats` (22, podman stubbed: ranges, validate, outdated,
  -n, every refusal, the flow, the rollback, `--from`), with validate.bats, manifest.bats green;
  stack `containers/postgres/tests/upgrade.bats` (4, throwaway 17 and 18 containers in a temp dir:
  the legacy `pgdata/` cluster in the volume under bash 5 and macOS's 3.2, a moved-aside one left
  untouched, the refusals). End to end once through pcm itself on a throwaway local resource
  (`pgupe2e`, its own volumes under `~/work`, port 55432, removed): `--from` a moved-aside 17
  cluster with two databases, 37s, the roles owning their databases and tables after.
- Deviations from the first draft: no `pcm snapshot` for the backup (a plain copy of the volume
  in `$PCM_DATA_HOME/upgrades/`, so rollback is a copy back, not an image switch); the hook is
  `upgrade` (the person's name), not `migrate`; dependents running are refused, not stopped and
  started (later); one tag variable per resource.
- Not done here: gitlab's `requires: {postgres: "17-18", valkey: "7.2-"}` (another session has
  stack/containers/gitlab; its README states the range). With it absent, n8n and authentik
  already block postgres 19, which `pcm outdated` shows (`blocked`, 19-alpine is out).
- Found: [anfs-r1e2](anfs-r1e2-pcm-bind-bats-bind-stopped-fails-on-main.md), bind.bats's "bind,
  stopped" fails on main (its stub predates `_pcm_compose_up`'s container check).

**The real cluster** (this Mac: the shared postgres pinned 18, its 17 cluster moved aside to
`~/.local/share/pcm/volumes/postgres/pgdata-17.old`, 145M; postgres and valkey stopped). Proposed:
`--from` (not putting it back: compose's 17 would read `data/` under an anonymous volume, not
`pgdata/`). `pcm upgrade -n` with it (read-only) says: dump the 17 cluster from a 17-alpine
container on a copy, initialise 18 at `volumes/postgres/18/docker`, restore, bind per database,
leave `pgdata-17.old` as it is. The run backs the whole volume (pgdata-17.old included) up to
`~/.local/share/pcm/upgrades/postgres/17-alpine-<time>/` first, writes no pin (18-alpine is the
pin already), generates the roles' passwords into `~/.local/state/pcm/containers/postgres/state.env`
(none there yet), and leaves postgres running on 18; penpot and glitchtip pick their roles up at
their next `pcm up`. The command, waiting for the person:

```sh
pcm upgrade -y postgres --from ~/.local/share/pcm/volumes/postgres/pgdata-17.old --from-tag 17-alpine
```

The real cluster, 2026-12-17, at the person's go: `pcm upgrade -y postgres --from .../pgdata-17.old --from-tag 17-alpine` ran in 52 s (backup, hook, 18.7 healthy); glitchtip (65 MB) and twenty (15 MB) came across, each owned by its own role; `pcm up glitchtip` ran on it as role glitchtip. The backup and pgdata-17.old deleted at the person's word.

Closed done by the coordinator (2026-12-24, triage of the ready items): shared services' majors: Built (kernel b68600c8 pcm 0.17.0, stack 1a83035), run on the real cluster 2026-12-17.
