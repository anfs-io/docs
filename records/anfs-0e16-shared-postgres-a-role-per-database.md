---
type: item
id: anfs-0e16
title: "Shared postgres: a role per database, PostgreSQL 18; shared-service version rule"
kind: task
state: done
closed_at: "2026-12-17T16:54:34+08:00"
unit_id: 2fsc6hvq0z
created_at: "2026-12-17T16:54:34+08:00"
generated: {by: claude-code, at: "2026-12-17T16:45:46+08:00"}
---

# Shared postgres: a role per database, PostgreSQL 18; shared-service version rule

The person, 2026-12-17, on pcm's shared services (stack/containers/postgres, valkey;
core/skills/pcm-containers): (1) a login role per database, not the superuser, with existing
dependents migrated; (2) PostgreSQL 18 if no dependent forbids it, the same review for valkey;
(3) a skill rule on shared-service versions, changed the same day (below).

## Log

### 2026-12-17

stack@16d7277 (stack/postgres 0.3.0), core@dfefad2 (core/pcm 0.16.3, skill, AGENTS.md).

- **Roles.** `bind` makes a LOGIN role (no superuser, no CREATEDB) named for the database, owning
  it; with no `database=` (the shared admin database) a role named for the dependent with a
  schema of its own. `PCM_POSTGRES_USER/PASSWORD/URL` are the role's. `extensions=` are created
  as the superuser and their functions granted to the role (amcheck's are revoked from PUBLIC:
  found by the test). `unbind` drops the role with the database (only where it drops the
  database) and forgets its password.
- **Decided:** the role passwords live in pcm's `state.env` for postgres
  (`$PCM_STATE_HOME/containers/postgres/state.env`, `ROLE_PASSWORD_<role>`, 0600 in 0700), not
  in the volume: core's rule puts secrets a tool makes or fetches in STATE, `pcm show` lists the
  file, `pcm remove postgres` deletes it with the data, and `local.env` can override one. `bind`
  sets the recorded password on the role at every run, so a reset data dir or a lost file heals.
- **Migration.** A database that exists is handed over: `ALTER DATABASE ... OWNER` and every
  object in it the superuser owns (schemas, tables, partitions, views, matviews, standalone
  sequences, enum/domain/composite types, routines, large objects; extension members and owned
  sequences excluded). Not `REASSIGN OWNED BY postgres`: it also reassigns shared objects (every
  other dependent's database) and is refused for the bootstrap superuser. Every dependent
  (authentik, glitchtip, n8n, penpot, gitlab) reads only `PCM_POSTGRES_*`: no hard-coded
  superuser anywhere.
- **PostgreSQL 18.** Supported ranges (each README's new `## Shared services`): authentik 14-18,
  GlitchTip 14+, n8n 17-18 (16 until PG 19.1), Penpot 15+ (no maximum stated), GitLab 17-18. None
  forbids 18: `postgres:18-alpine` (`POSTGRES_IMAGE`/`POSTGRES_TAG`), mounted at
  `/var/lib/postgresql` (18's PGDATA `18/docker`). `check-data`, the container's entrypoint,
  refuses a cluster of another major (17's `pgdata/`, which 18 would otherwise ignore and init an
  empty cluster beside) and prints `pcm reset -y postgres` or the `mv` aside; the README has it.
- **Valkey.** 9 is the newest major (9.2.2; no 10): unchanged; GlitchTip 7+, GitLab 7.2 min (no
  max), Penpot unstated.
- **Tests.** The hooks against throwaway `postgres:18-alpine` containers (unique names, scratch
  dirs, removed): a legacy superuser-owned database with every object kind, migrated and used
  as the role; idempotence; healing; env override; a fresh database; the admin-db case;
  refusals; unbind; check-data refusing a 17 dir and starting once it is moved aside. 28 checks,
  bash 3.2 and 5.3. `pcm validate` passes for postgres, valkey, authentik, glitchtip, n8n,
  penpot, gitlab. The running shared services were not touched.
- **This host:** postgres and valkey not running; `$PCM_VOLUMES_HOME/postgres/pgdata` is a
  PostgreSQL 17 cluster (PG_VERSION 17, 145M, two databases beside the admin one: penpot and
  glitchtip have data dirs here), valkey 43M. Left as it was. The next `pcm up postgres` (or of
  any dependent) stops at check-data until the person runs `pcm reset -y postgres` (or moves
  `pgdata` aside).
- **Rule (3), changed by the person the same day:** shared-service upgrades are to be a
  deterministic pcm command, not a skill behaviour ("a skill is too non-deterministic once
  deployed"): [anfs-hsf3](anfs-hsf3-pcm-upgrade-shared-services-majors.md). The skill only says to
  record each shared service's supported range in the README's `## Shared services` (a
  container.yml `requires:` key proposed in anfs-hsf3, not written yet) and to use `pcm upgrade
  -n` once it exists. The 17 to 18 upgrade was done by hand this once.
