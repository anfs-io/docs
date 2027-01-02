---
type: item
id: anfs-49apq
title: "Org step 1: docs-store ids, repository roles in space.yml, chorus reads spaces (no projects)"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T17:13:36+08:00"
closed_at: "2026-12-19T18:05:55+08:00"
generated: {by: claude-code, at: "2026-12-19T17:13:33+08:00"}
---

# Org step 1: docs-store ids, repository roles in space.yml, chorus reads spaces (no projects)

Design: anfs-ici0c (read it whole: "The tree", "Where the register lives", and the space.yml shape
agreed 2026-12-19). Placeholder identity per the person (2026-12-19): docs stores carry
`.anfs/id` (the 10-char format space ids use); every tool gets a repo's id from one core
function, so the open strategy question (anfs-w3tnj: root commit vs file) changes one place.

1. core/wsm: `role:` on a repositories entry (`docs`, `register`); a role lookup that walks up
   the space tree (parent = the directory above), `register` defaulting to `docs` at the top;
   `policy:` accepted with `approvals:` moved inside it (the old top-level key read for a
   window); space.yml one YAML document (fixes anfs-a14pw); schema and `wsm validate` updated;
   `wsm space show` shows roles and what each role resolves to.
2. core: `anfs_repo_id` (or the wsm equivalent): reads `.anfs/id` from the repo's default
   branch, `--new` writes one; the one place identity is decided.
3. chorus: finds its stores through wsm (spaces with a `docs` role), not `chorus.yml`; a code
   repo is governed by the nearest docs store up the tree; the index is named by the store id
   (`~/.cache/chorus/<store id>.sqlite3`); item prefix and gate level move to the store's own
   settings or the space's policy (decide, record); `chorus project` removed with a pointer.
4. Migrate anfs and rws: `.anfs/id` in anfs-dev/docs and rws/docs, their spaces' space.yml
   with `role: docs`; governance unchanged in effect (same repos gated, same prefixes).
5. The ui keeps working: the chorus plugin's `?repo=` picker and lists by store (labelled by
   space), nothing else changes yet.

## Built

- **core/wsm 0.20.0, core/anfs 0.46.0** (core@c2e3ce2): `role:` on a repositories entry, `docs`,
  `register`, `reference` (new: read, never governed) or `code` (the default); `_role_of` walks
  up the tree (a space's parent is the longest proper id prefix that is a space), `register` at
  the top defaults to the top's `docs`. `wsm role ls [SPEC]` (`SPACE ROLE REPOSITORY FROM`),
  `wsm role show ROLE [SPACE]`, `role` in `wsm repo ls --json`, `roles` in `wsm show`. `policy:`
  in the schema: `approvals` (moved; the top-level key still read, `wsm validate` warns), `guard`,
  `governs`. `wsm validate` warns about a space.yml of two documents; `anfs_space_id_write`
  writes the id after a leading `---` (anfs-a14pw). `lib/anfs/repo.sh`: `anfs_repo_id` (`.anfs/id`
  on the default branch: origin/HEAD, else main, else master), `anfs_repo_id_file`,
  `anfs_repo_id_new`, `anfs_repo_id_write` (never changes one): the one place identity is decided;
  `wsm repo id [SPEC] [--new]` (`ok`, `no id`, `uncommitted`, `invalid id`, `duplicate id`).
- **anfsd v0.8.1** (runtime@27565cf, CHANGELOG only, not tagged): approvals read from
  `policy.approvals`, else the top-level `approvals:`.
- **stack/chorus 0.26.0, 0.26.1** (stack@00f9b95, stack@0e63151): a store is a space's repository
  of role docs, found through `wsm repo list` and `wsm role list --role=docs`; it governs the code
  repos of every space whose docs resolve to it, plus `policy.governs`; the index is
  `<store id>.sqlite3`. `chorus store list|show` (STORE SPACE LEVEL SOURCE REPOS; `--json` adds
  id, prefix, ids, deprecated, project); `chorus project` exits 64 with a pointer, `add` and
  `remove` gone. Compatibility: chorus.yml's `name`, `level`, `repos` read with lint deprecation
  warnings (`repos` only while the policy has no `governs`), and a repo whose chorus.yml has
  `name:` and no docs role is still a project (SPACE `-`); an older wsm (no `role list`) governs
  the store's own space only. The ui plugin reads `store list|show`; the picker is labelled by
  space (`anfs-dev (anfs-dev/docs)`). FORMAT.md 2.6 rewritten (2.1 change entry), README,
  CONVERTING, stores.bats.
- **Migrated**: anfs-dev@e02e04a (docs `role: docs`, events and orig's repos `reference`,
  `policy: {guard: block, governs: [core, stack, anfs-dev, anfs-admin/website, anfs-admin/infra]}`,
  one document), rws@b60522b (docs `role: docs`, `policy: {guard: block, governs: [rws]}`);
  docs@cb48b4a and rws-docs@bc3cea8: `.anfs/id` (vl3fvukzbv, j5ftceiysh), chorus.yml reduced to
  `prefix:` (and `report.repos` for anfs).

## Decisions

- **Item prefix: the store's own settings** (`chorus.yml` `prefix:`). Ids live in the store and
  travel with it; the prefix is also the store's name (its label in briefs, skips,
  `CHORUS_LEVEL`, `--project`), so `anfs` and `rws` keep every name they had.
- **Gate level: the space's policy** (`policy.guard`), beside what it governs (`policy.governs`),
  so steps 2+ can inherit it down the tree; the machine's `CHORUS_LEVEL` still wins.
- **Repos outside the tree** (core, stack, the anfs-dev source, anfs-admin/*, the rws source) are
  named in `policy.governs`; the tree's code repos need no list.
- **`reference`**, a fourth role, keeps anfs-dev/events (and orig's repos) ungoverned, as before.
- **anfs-dev's `approvals:` stays at the top level** until the installed anfsd reads
  `policy.approvals` (v0.8.1 is committed, not released): moving it now would drop the
  accepted approvals on the running anfsd.

## Log

### 2026-12-19

- state: ready → done (claude-code)
Built and merged as above; installed (ppm: core/anfs 0.46.0, core/wsm 0.20.0, stack/chorus
0.26.1), `pcm down ui && pcm up ui`. Verified live: `chorus store list` gives anfs (anfs-dev) and
rws (rws) with the same governed repos as `chorus project list` did, prefixes anfs and rws, level
block; `chorus list` 616 and 4 items, read from `vl3fvukzbv.sqlite3` and `j5ftceiysh.sqlite3`;
`chorus lint` rws clean, anfs one warning not of this item (anfs-l9vlw's `**Needs the person:**`
without `needs:`); `chorus check` blocks core, stack (the Claude hook denies), anfs-dev/runtime and
rws/infra on main; anfs-dev/events not governed; the brief names the store and its space. Headless
Chrome (1440 and 390, light and dark): /items, /items?repo=rws/docs, an item page, a unit page: 200,
no console errors, picker `anfs-dev (anfs-dev/docs)`, `rws (rws/docs)`. Tests: stack/chorus's bats
files (all but check.bats's user.list test, anfs-7xlta, failing on main too) and the plugin's specs
(89, rubocop clean); core's repo.bats, wsm's roles, ids, validate, manage, install, links,
coordinator, events, move, skills, lease.
