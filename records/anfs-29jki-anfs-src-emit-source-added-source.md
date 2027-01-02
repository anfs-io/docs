---
type: item
id: anfs-29jki
title: "anfs src: emit source.added, source.removed and source.changed, beside source.updated"
kind: task
state: done
unit_id: v2w88ouq21
created_at: "2026-12-22T09:28:36+08:00"
closed_at: "2026-12-22T09:38:46+08:00"
generated: {by: claude-code, at: "2026-12-22T09:28:28+08:00"}
---

# anfs src: emit source.added, source.removed and source.changed, beside source.updated

Today `anfs src update` publishes `source.updated` when a source's HEAD moves
(`core/distro/lib/anfs/sources.sh:1619`, `anfs_publish --host`). Nothing is published when a source
is added or removed, or when its settings change (its priority, its `ui:` map: anfs-z4d1u).

1. `source.added` and `source.removed` from `anfs src add` / `remove` (and whatever else adds or
   drops one: a layer's file appearing).
2. `source.changed` when a source's merged settings change (the machine's `sources.yml`, an org's
   file), with which keys changed. Detecting an edit made by hand means comparing the merged view with
   the last one recorded, at the next anfs run or a `anfs src` read.
3. Each in the events contract (core/docs), with its fields, like `source.updated`.

**Decided:** the tool emits these whether or not anything consumes them yet: events are part of the
tool's API. The ui does not need them for anfs-z4d1u (it pulls); a later ui can re-read on them (the
person, 2026-12-22).

## Done

Core d0daf2d. `anfs src` now publishes, in the host scope (subject the alias), beside `source.updated`:
`source.added` (url, active, ref, priority), `source.removed` (url, active, ref) and `source.changed`
(changed = the keys among url, active, ref, priority; each as its new value and `<key>_was`). The merged
view is recorded in `$ANFS_STATE_HOME/sources.view` and compared at `src list`, `src update` and every
editing `src` command (add, remove, set-url, set-ref, ssh), so hand edits and layer changes are told too;
the first run records and publishes nothing. Documented in core/docs/architecture/signals-events-work.md.
Tests: packages/anfs/tests/src-events.bats (6), with sources 43, src-list-edit 6, src-ref 10,
src-rename 5, src-show 13, src-update 7 all passing. `anfs src list` median of 5: 0.37 s before,
0.37 s after (0.41 vs 0.40 on a second round; noise).

## Log

### 2026-12-22

- state: ready → done (claude-code)
