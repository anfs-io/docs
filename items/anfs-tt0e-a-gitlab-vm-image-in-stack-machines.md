---
type: item
id: anfs-tt0e
title: "GitLab as a pcm container in stack (containers/gitlab, GitLab's official image)"
kind: idea
state: ready
needs: person
unit: pcm
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T10:26:16+08:00"}
---

# GitLab as a pcm container in stack (containers/gitlab, GitLab's official image)

The person, 2026-12-17: "use new pmm skill to create a GitLab image in stack source", then, the
same day: "We could go with GitLab as a container, if that works."

## What it means today

Stack's services are pcm's (`stack/containers/`: postgres, valkey, glitchtip, authentik, n8n,
penpot, ...), each a `compose.yml`, `.env.schema`, `container.yml`, optional `bind`/`unbind` and a
README, written with the `pcm-containers` skill. GitLab is `stack/containers/gitlab/` on GitLab's
official omnibus image (`gitlab/gitlab-ce`, published for amd64 and arm64), on pcm's shared
postgres and valkey (`x-pcm.depends_on`), its bundled PostgreSQL and Redis off (the person,
2026-12-17: the PCM standard; the Log).

The pmm-machines skill ([anfs-tm7e](anfs-tm7e-a-pmm-machines-skill-define-and-run-vms.md)) stays
its own item; this one no longer waits on it.

**What it needs**, to be checked when it is built (GitLab's own docs for the version pinned):

- **RAM**: GitLab's requirements say 8 GB for its smallest reference size; a memory-constrained
  configuration (fewer Puma workers, Sidekiq concurrency down, Prometheus and its exporters off)
  runs in about 2.5 to 4 GB. On macOS that is the podman machine's memory, not the Mac's: this
  Mac's `podman machine` has 4 GiB (5 CPUs, 100 GB disk), so the container ships the constrained
  settings as its defaults (`GITLAB_OMNIBUS_CONFIG` from `.env.schema`) and the README says how to
  give the machine more.
- **Disk**: the image is a few GB unpacked; data grows with repositories, CI artifacts and the
  registry. Three volumes, as the image documents: `/etc/gitlab`, `/var/log/gitlab`,
  `/var/opt/gitlab` under `${PCM_VOLUMES_HOME}/gitlab/`. `shm_size: 256m` (Prometheus' and
  Puma's shared memory).
- **Ports**: web (container 80, host `${GITLAB_PORT}`, a high port: rootless podman binds no port
  below 1024 without a sysctl), SSH for git (container 22, host e.g. 2222, with
  `gitlab_rails['gitlab_shell_ssh_port']` set to it so clone URLs are right), and `external_url`
  matching the host port. HTTPS through traefik (stack's), not the omnibus' own Let's Encrypt.
- **Its own container registry**: off by default in omnibus; on with `registry_external_url`
  and one more port (5050 by convention). Off in the first version, a setting to turn on.
- **First boot**: several minutes (reconfigure); the healthcheck is `/-/readiness` (or
  `gitlab-ctl status`), and pcm's wait (glitchtip's pattern) holds `bind` until then. The initial
  root password is in `/etc/gitlab/initial_root_password` for 24 hours: `bind` reads it or sets
  `GITLAB_ROOT_PASSWORD` from the schema's secret, and prints how to sign in.
- **Podman on macOS and Debian**: the same `compose.yml` on both (`podman compose`); volumes with
  `:U` for rootless ownership, as glitchtip does. To check on both: omnibus runs as root inside
  and chowns its data dirs, which rootless podman maps; whether `:U` or `:Z` is right for each
  volume, and that the arm64 image is the one pulled on Apple silicon.

## Built (stack@084dd93, remade stack@2a15f81), not yet run

`stack/containers/gitlab/` (stack/gitlab 0.1.0): `docker.io/gitlab/gitlab-ce:19.6.4-ce.0` (Docker
Hub lists amd64 and arm64 for it, checked 2026-12-17), `memory: 3g`, ports 8929:80 and 2222:22,
volumes `config`, `logs`, `data` under `${PCM_VOLUMES_HOME}/gitlab/` (no `:U`: omnibus chowns its
own trees), `x-pcm.depends_on` the shared postgres (`database: gitlab`, `extensions:
pg_trgm,btree_gist,amcheck`) and valkey, the omnibus' PostgreSQL and Redis off. The healthcheck is
the image's `gitlab-healthcheck` and omnibus' db-migrate record for the image's revision, 600s
start_period. No `bind` (nothing depends on it), no `x-pcm.ingress` (it would make traefik a
dependency). `GITLAB_OMNIBUS_CONFIG` in compose.yml is GitLab's memory-constrained guide line for
line (Puma single mode, Sidekiq 10, Prometheus, exporters and KAS off, Gitaly capped,
MALLOC_CONF), its external-database and external-Redis settings from the `PCM_*` bindings,
`external_url` from `GITLAB_EXTERNAL_URL`, nginx on 80 plain HTTP, `gitlab_shell_ssh_port` from
`GITLAB_SSH_PORT`. `pcm validate gitlab` passes; the rendered omnibus config passes `ruby -c`. Not
started on this Mac (4 GiB podman machine).

**Memory, honestly:** GitLab's constrained guide says 2 GB RAM + 1 GB swap minimum, 2.5 GB + 1 GB
swap optimal, ~1.7 GiB measured, all with the bundled PostgreSQL and Redis; its requirements page
says 8 GB minimum and 16 GB the single-node baseline (for real load). 3g is the guide's figure
less PostgreSQL and Redis (roughly 0.5-0.8 GB, now in the shared containers, which have no limit)
plus headroom for a limit with no swap; a guess until the run below measures it.

## Trying it on Sapphire

(Rewritten for stack@2a15f81: GitLab on the shared postgres and valkey.)

1. `anfs src update` (or pull stack through sapphire-main), then `pcm validate gitlab postgres
   valkey`.
2. Optional: `~/.config/pcm/containers/gitlab/local.env` (or fnox) with a real
   `GITLAB_ROOT_PASSWORD` and `GITLAB_EXTERNAL_URL=http://sapphire:8929` (the name other
   machines reach it by).
3. `pcm up gitlab`: starts postgres and valkey if they are not running, binds (the `gitlab`
   database with pg_trgm, btree_gist, amcheck; a valkey db), then waits for healthy (up to 10
   minutes on the first boot). Then check:
   - `pcm ps`: `gitlab` `(healthy)`; `podman inspect` the image's `Architecture` is the host's.
   - `pcm logs gitlab`: reconfigure ends without errors (`gitlab Reconfigured!`), the schema
     loads into the shared postgres, no extension error.
   - `pcm exec gitlab -- gitlab-ctl status`: no postgresql, redis, prometheus, alertmanager,
     exporters or kas; puma, sidekiq, gitaly, gitlab-workhorse, nginx, sshd, logrotate run.
   - `podman exec postgres_postgres_1 psql -U postgres -d gitlab -c '\dx'`: amcheck,
     btree_gist, pg_trgm, plpgsql. `podman exec valkey_valkey_1 valkey-cli -n 0 HGETALL
     pcm:databases` has `gitlab`, and `valkey-cli -n <that db> DBSIZE` grows.
   - The healthcheck's marker: `pcm exec gitlab -- sh -c 'ls
     /var/opt/gitlab/gitlab-rails/upgrade-status/; cat
     /opt/gitlab/embedded/service/gitlab-rails/REVISION'`: a `db-migrate-*-<REVISION>` file
     holding `0` (if the path differs in 19.6, the check never passes: fix compose.yml).
   - `pcm exec gitlab -- gitlab-rake gitlab:check SANITIZE=true` and Admin > Monitoring >
     Health check: Redis (Valkey 9) and the database OK.
   - `podman stats --no-stream`: gitlab's memory once idle (10 minutes after healthy) and while
     step 5 runs; under 3g with margin, no OOM kill (`podman inspect` `OOMKilled`, `dmesg`).
     Note postgres's and valkey's growth too (no limit of their own).
4. `curl -s http://localhost:8929/-/readiness?all=1`, then the UI from another machine at
   `GITLAB_EXTERNAL_URL`; sign in as root with `GITLAB_ROOT_PASSWORD`.
5. Create a project, add an SSH key, `git clone ssh://git@sapphire:2222/root/<p>.git`, push,
   clone over HTTP; the UI's clone URLs show port 2222 and the external URL. Run one CI-less
   merge request (Sidekiq jobs through valkey).
6. `pcm down gitlab && pcm up gitlab`: comes back healthy with the data (and quicker);
   postgres and valkey keep running.
7. `pcm exec gitlab -- gitlab-backup create`: a tar in `data/backups/` with the database in it
   (the image's pg_dump against the shared 17: no version error).
8. `pcm down gitlab` when done (or keep it, if it is to stay). `pcm remove gitlab` also drops the
   `gitlab` database (postgres's unbind).

## What the run must confirm ("if it works")

Settled without running it: the image and tag exist for amd64 and arm64; the definition
validates; the omnibus config is valid Ruby and is GitLab's own constrained profile plus its
documented external-PostgreSQL and external-Redis settings; GitLab 19.x supports PostgreSQL 17
and Valkey (GA since 19.0); postgres's bind with `extensions=` was run against a throwaway
postgres:17-alpine (bash 3.2 and 5); ports clash with no other stack definition. Only the run
can say:

- It boots healthy under rootless podman with the three bind mounts and no `:U` (omnibus' chown
  of `data/` to git, gitlab-www through the user namespace; on macOS through virtiofs, untested,
  and the likeliest to fail there), against the shared postgres and valkey.
- Valkey 9 as GitLab's Redis, in a non-zero logical db: GitLab names 7.2 as its minimum and
  recommended version and does not discuss logical dbs; nothing known breaks, nothing tested.
- It stays under `memory: 3g` idle and under a push, with no swap inside the limit; else raise
  it.
- The healthcheck's migration marker is where compose.yml looks in 19.6.4.
- First boot within the 600s start_period on Sapphire's disk.
- `GITLAB_ROOT_PASSWORD`'s default passes GitLab's password rules.
- SSH on 2222 and clone URLs; restart keeps the data; `gitlab-backup create` works with the
  shared database.

## Log

### 2026-12-17 (evening): a `gitlab` role, PostgreSQL 18

The person answered the first question waiting on them (the superuser): a role per database,
for every dependent ([anfs-0e16](anfs-0e16-shared-postgres-a-role-per-database.md)). GitLab now
connects as the `gitlab` role owning its database; `amcheck`'s functions are granted to it by
bind. The shared postgres is 18 (GitLab 19.x: 17-18, supported). stack@16d7277; the README's
`## Shared services` says so. Still waiting on the person: the ingress. In the Sapphire steps,
`psql -U postgres` stays right (the superuser, for inspection); the shared postgres there needs
`pcm reset -y postgres` (or its 17 `pgdata` moved aside) before the run, if it has a 17 cluster.

### 2026-12-17 (later): on the shared postgres and valkey

The person: "why are we running both Postgres and Redis inside [the GitLab container] when we
have keyval and Postgres containers already? That is the PCM standard, and why we created PCM in
the first place." Remade (stack@2a15f81): `x-pcm.depends_on` postgres `{database: gitlab,
extensions: pg_trgm,btree_gist,amcheck}` and valkey `{}`; omnibus `postgresql['enable']` and
`redis['enable']` false; `gitlab_rails['db_*']` and `redis_host/port/database` from the
`PCM_POSTGRES_*`/`PCM_VALKEY_*` bindings through `ENV`; `memory: 3g` (was 4g); the healthcheck
also waits for omnibus' db-migrate record of the image's revision; `GITLAB_EXTRA_CONFIG` and
`PCM_POSTGRES_PASSWORD` @sensitive; no `:U` stays (README says why). postgres's `bind` gained
`extensions=` (CREATE EXTENSION IF NOT EXISTS as its superuser). `pcm validate gitlab` passes;
not started here.

Findings (GitLab docs, 2026-12-17): 19.x requires PostgreSQL 17 minimum, 18 maximum (shared:
17.11, fine); required extensions amcheck, btree_gist, pg_trgm, plpgsql, creation needs a
superuser; postgres:17-alpine ships them (pg_trgm and btree_gist trusted, amcheck not); the bind
user is the shared superuser, so GitLab could create them anyway, and bind now does. Valkey is
GA as GitLab's Redis since 19.0 (min/recommended 7.2; shared is 9.1: newer than GitLab names,
untested). The rule went into core's pcm-containers skill and AGENTS.md (core@4db0536).
Open question 2 is answered: the shared ones.

**Needs the person:** whether its ingress should be traefik (`x-pcm.ingress`, nginx off,
traefik to Workhorse) rather than the host port.

### 2026-12-17

Built stack/containers/gitlab (stack@084dd93), per "Built" above; `pcm validate gitlab`
passes; not started here. Deviations from "What it means today": no `:U` on the volumes (omnibus
chowns its own trees), no `bind` hook (nothing depends on it; the root password is
`GITLAB_ROOT_PASSWORD`), no `x-pcm.ingress` yet, omnibus settings in compose.yml's
`GITLAB_OMNIBUS_CONFIG` with the tunables in `.env.schema`. Open question 2 answered for now
as the bundled PostgreSQL and Redis. Next: the Sapphire run above.


**Decided:** a pcm container (stack/containers/gitlab, GitLab's official image), if it works,
not a pmm VM image (the person: "We could go with GitLab as a container, if that works.").
Retitled from "A GitLab VM image in stack (machines/images/gitlab), made with the pmm-machines
skill", moved from machine-images to pcm, `after: [anfs-tm7e]` dropped. If it does not work as a
container (memory, rootless podman), say why here and go back to the VM.

## Open questions

1. What it is for: the person's own git host (beside GitHub), a site's service under cim, or a
   test fixture for `git account` with a GitLab host? It decides the defaults (registry, runners,
   the memory profile).
2. Answered: pcm's shared postgres and valkey, not its own bundled ones (the person,
   2026-12-17; the Log).
