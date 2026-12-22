---
type: item
id: anfs-29jki
title: "anfs src: emit source.added, source.removed and source.changed, beside source.updated"
kind: task
state: ready
unit: config
created: 2026-12-22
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
