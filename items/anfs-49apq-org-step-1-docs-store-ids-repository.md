---
type: item
id: anfs-49apq
title: "Org step 1: docs-store ids, repository roles in space.yml, chorus reads spaces (no projects)"
kind: plan
state: ready
unit: chorus
created: 2026-12-19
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
