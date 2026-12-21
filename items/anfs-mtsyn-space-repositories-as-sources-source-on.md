---
type: item
id: anfs-mtsyn
title: "Space repositories as sources: source: on a repository entry; links: and stores.also removed"
kind: plan
state: ready
unit: wsm-spaces
created: 2026-12-22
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
