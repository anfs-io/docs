---
type: item
id: anfs-hsf3
title: "pcm upgrade: shared services' majors, checked against dependents' ranges, with the data migration"
kind: plan
state: draft
unit: pcm
needs: person
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T16:51:58+08:00"}
---

# pcm upgrade: shared services' majors, checked against dependents' ranges, with the data migration

The person, 2026-12-17: shared-service upgrades are a deterministic pcm command, not a skill
behaviour ("a skill is too non-deterministic once deployed"). Spec only; nothing built. Came
out of [anfs-0e16](anfs-0e16-shared-postgres-a-role-per-database.md), whose 17 to 18 upgrade of the
shared postgres was done by hand this once.

## Spec

pcm knows, for each catalog service with an image tag, whether a newer release is out, and
upgrades a shared service across a major only when every dependent supports it, carrying the
data over with a backup.

- **Dependents declare what they support.** Proposed: container.yml `requires: {<service>:
  "<range>"}` (`postgres: "17-18"`, `valkey: "7.2-"`, `postgres: "15-"`: an open end where the
  upstream states none), checked by `pcm validate` (the service exists, the range parses). Until
  pcm reads it, the ranges are in each dependent's README, `## Shared services` (the
  pcm-containers skill's rule).
- **`pcm outdated`, `pcm upgrade -n`**: one row per service whose pinned tag (from the schema's
  `<X>_TAG`/compose's `image:`) has newer ones in its registry: `service`, `status` (`current`,
  `minor`: a newer tag in the same major, `major`: a newer major, `blocked`: a newer major some
  dependent's range forbids, `unknown`: the registry could not be asked), `pinned`, `latest`
  (same major), `next` (the newest major), `dependents` (a list), `blocked_by` (the dependents
  whose range excludes `next`, and their range). Read-only: registry tags only (`skopeo list-tags`
  or the registry API), no pull, no lock. The shape is `ppm upgrade -n`'s (core AGENTS.md): the
  same lists through `anfs_table`, `--json` the same rows.
- **`pcm upgrade <service> [--to <major>]`**: refuses while a dependent's range forbids the
  target (names it and its range); else snapshots the service (`pcm snapshot create`), bumps
  the pin (the definition's schema default in its source, committed by the person; a local
  source's `local.env` otherwise: to decide), migrates the data, starts it, re-runs each
  running dependent's bind, and checks health. On failure: back to the snapshot.
- **Data migration per service**, declared by the definition (a `migrate` hook beside
  bind/unbind, run with the old and new image): postgres `pg_dumpall` from the old major,
  restore into a fresh new-major cluster (roles and passwords included; or `pg_upgrade --link`
  later), the old cluster kept aside until the person deletes it; valkey: none (RDB/AOF read by
  a newer valkey). Dev data is throwaway: the hook may offer a fresh start instead, never
  deletes a volume without the person's `-y`.
- **When ...** a dependent of postgres declares `requires: {postgres: "17-18"}` and postgres 19
  is out, **`pcm upgrade -n` shall** list postgres as `blocked`, naming that dependent.

## Open questions

1. Where the bumped pin is written: the source's schema (a commit in a governed repo) or the
   machine's `local.env`.
2. Whether `requires:` belongs in container.yml or in `x-pcm.depends_on`'s map (beside
   `database:`).
3. Whether non-shared services (an app's image) are in `outdated` too, or only those with
   dependents.

**Needs the person:** the `requires:` key and the open questions above, before it is planned.
