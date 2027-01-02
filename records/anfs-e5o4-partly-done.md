---
type: item
id: anfs-e5o4
title: "iso's catalog lookup onto the source library (blocked: iso needs an entries mode)"
kind: idea
state: draft
unit_id: ovmz8pig8d
tags: [toolkit]
name: carob
created_at: "2026-12-15T19:32:15+08:00"
---

# Partly done

**Partly done** (core 3fc21a7, anfs 0.25.3): psm is on the library: `lib/anfs/skill.sh`'s
`_anfs_skill_by_name` and `_anfs_skill_in_source` are `anfs_find skills` with
`ANFS_RESOLVE_MARKER=SKILL.md ANFS_NAME_NEST=false` set per call (`_anfs_skill_find`), so wsm's
process-wide `space.yml` marker no longer matters (skill.sh already saves and restores the
loaded kind around its calls). **iso is not moved; what blocks it, precisely:**
1. its lookup is of entries (`id:`) inside one file per origin (`isos/isos.yml`, the local
   `~/.config/anfs/isos.yml`), with the first file holding the id winning
   (`_anfs_iso_catalog_of`, `_anfs_iso_sources`' `ANFS_ISO_ID_SOURCE`): `anfs_find` matches
   directories (`<kdir>/<name>/<marker>`). The library would need an entries mode (a file name
   per kind and a yq key), or iso keeps its entry lookup and moves only the origin list;
2. the origin list would map (`anfs_sources isos local "$ANFS_CONFIG_HOME"`: each KDIR's
   `isos.yml` is exactly the catalog files, local first), but iso.sh runs inside pmm (image
   validate and build, machine media) and ventoy, whose loaded kind is their own (one kind per
   process): iso would have to save and restore `ANFS_SRC_*` around each call, as skill.sh's
   `_anfs_skill_keep_sources` does, or take the library's state per call;
3. the local file's move to `~/.config/iso/` (decided 2026-12-15, not built) changes the local
   origin's directory: do both together.
Was: **psm and iso onto the one lookup library** (2026-12-15, records/anfs-1il8-lookup.md): both already
follow the rule (local first where there is one, the first origin with the name wins) but in
their own code. psm's `_anfs_skill_by_name` (lib/anfs/skill.sh) loops over `anfs_sources
skills` itself; moving it to `anfs_find`/`anfs_id` needs the marker passed per call, since
wsm (which calls skill.sh) sets `ANFS_RESOLVE_MARKER=space.yml` globally. iso's catalog is
entries in one `isos/isos.yml` per source plus `~/.config/anfs/isos.yml`, not directories: a
file-entry lookup the library does not have (and the local file moves to `~/.config/iso/`,
decided 2026-12-15). Also: pcm's `validate.bats`/`sources.bats` were changed by 06 and not run
(pcm's suites off): run them when the suites come back.
