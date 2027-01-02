---
type: item
id: anfs-mtsyn
title: "Space repositories as sources: source: on a repository entry; links: and stores.also removed"
kind: plan
state: done
unit_id: 5lzols7sd3
created_at: "2026-12-22T05:34:48+08:00"
closed_at: "2026-12-22T06:09:49+08:00"
generated: {by: claude-code, at: "2026-12-22T05:34:40+08:00"}
---

# Space repositories as sources: source: on a repository entry; links: and stores.also removed

**Decided:** (the person, 2026-12-22, from anfs-pydub's `links:` and `also:` section) a space's
repository entry may carry `source: <label>`: that repo is the anfs source with that label. The
clone stays at the fixed path `~/.local/share/anfs/sources/<label>` (cloned there if missing); wsm
links `~/spaces/<space>/<name>` to it. The space depends on the source, never the reverse, so a
space that moves or is reorganised never breaks the running tools. `links:` and `stores.also` are
removed (a clean cut): the `source:` entries carry what they did (the source in the space; its
commits counted by dsm and rsm, guarded by chorus, mapped by label as `also:` maps today).

## Spec

1. wsm: `source:` on a repository entry (validated: a label `anfs src` knows, or a clone it makes
   with that label and the entry's URL); install makes the link (refuses, explaining, when the
   path holds something else); remove drops the link, never the clone; `wsm repo` pulls skip
   `source:` entries (`anfs src update` owns their pulls); status and show follow the link.
2. dsm and rsm: a space's repositories include its `source:` repos; `stores.also` removed;
   `dsm migrate` / `wsm migrate` turn `also:` entries that are sources into `source:` entries.
3. chorus: governs `source:` repos as it governs `also:` ones today (by label and the real path),
   from both paths (the space's link and the source's own path).
4. Nothing deletes or re-clones through a link: every removal of a source or space directory
   checks for a link first.
5. Space files: anfs-dev's space.yml gets `source:` entries for core, stack and anfs-dev (the
   `.anfs` repo; its folder in the space named `anfs`), loses `also:` and `links:`; rws's
   `also: [rws]` becomes a `source: rws` entry (rws-io's repos are read-only here: if rws's
   space.yml lives in a rws-io repo, leave it and note it). The space's AGENTS.md: `rg -L` /
   `find -L` to search into the linked sources.
6. Tests in a temp HOME with fake sources: install links, a missing source is cloned then linked,
   re-install is a no-op, remove keeps the clone, a conflicting path is refused, chorus and dsm
   resolve both paths.
7. This Mac: `wsm install anfs-dev` makes the links; the old `sources` link goes; the brief, `dsm
   lint` (its two anfs-admin errors gone) and the ui still work.

## Log

### 2026-12-22

- state: ready → done (claude-code): core 7f51d4d, stack 4723761, anfs-dev 0f1b34e; links live on this Mac
- Implemented (claude-code), merged to main, not pushed:
  - core 7f51d4d: wsm `source:` entries (validated; install adds and clones a missing source via
    the sources library, then links the path, absolute; anything else at the path refused, never
    moved; remove takes the link only; repo ls `source`, `source_dir`, `not linked`; repo push,
    ssh, id pass it over); `links:` an error naming `source:`; schema (`source`, url optional,
    `links` and `stores.also` gone); `wsm migrate` turns `stores.also`, `guard.also`, `links:`
    into `source:` entries; dsm counts source entries as the tree (from the link or the source's
    own clone), lints a leftover `stores.also`, `dsm migrate` runs `wsm migrate`; rsm docs. No
    version bump: the pre-push hook bumps (vrm).
  - stack 4723761: chorus's guard drops `guard.also`/`policy.governs` (lint warnings naming `wsm
    migrate`); source entries guarded as the tree, from both paths; FORMAT, README, skill.
  - anfs-dev 0f1b34e: space.yml `{source: core}`, `{source: stack}`, `{source: anfs-dev, path:
    anfs}`; `stores.also`, `guard.also` (with the stale anfs-admin/*) and `links:` gone;
    spaces/AGENTS.md (clones, linked sources, `rg -L` / `find -L`).
- Tests (temp HOME, PCM_* unset, ANFS_TEST_UNSET=CLAUDE, named files): wsm sources (new, 8),
  move, roles, validate, install, manage, ids, skills: 136 ok; dsm records, index, features, qa,
  write, docs, migrate, store-migrate: 67 ok (a new source test: both paths, the lint warning);
  chorus stores, check, brief, claude, project, hierarchy, org, skip, chorus: 67 ok (a new check
  test: link and source path both governed, briefs from both). Only the slow timing test of
  check.bats is load-sensitive (46-50 ms against 50).
- This Mac: `wsm install anfs-dev` linked core, stack, anfs (to
  `~/.local/share/anfs/sources/{core,stack,anfs-dev}`) and AGENTS.md; the old `sources` link
  removed (a link). `dsm lint`: 0 errors, the known anfs-l9vlw warning only. `chorus brief`, `chorus
  check` and the Claude Code hook (session-start, pre-edit: deny on main) answer the same from
  `~/spaces/anfs-dev/core` and `~/.local/share/anfs/sources/core`; `chorus store show anfs` covers
  core, stack, anfs, infra, website; the ui's /items 200.
- For the person (spec 5: rws-io is read-only here): rws's space.yml is in a rws-io repo (`~/.local/share/anfs/sources/rws`,
  `rws-io/anfs`), left as it is: its `stores.also: [rws]` and `guard.also: [rws]` are read by
  nothing now, so the rws source is neither counted nor guarded until `wsm migrate rws` (it writes
  `{source: rws}`) is run and committed there. Other hosts: pull core with anfs-dev, then `wsm
  install anfs-dev` (an old wsm warns of the url-less entries).
