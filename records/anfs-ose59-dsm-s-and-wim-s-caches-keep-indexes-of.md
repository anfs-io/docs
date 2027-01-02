---
type: item
id: anfs-ose59
title: "dsm's and wim's caches keep indexes of sources gone: ~115 MB of stale SQLite, 250 MB of wim's"
kind: task
state: draft
unit_id: 1y234rcrkc
name: chalet
created_at: "2026-12-29T20:05:06+08:00"
generated: {by: claude, at: "2026-12-29T20:05:06+08:00"}
---

# dsm's and wim's caches keep indexes of sources gone: ~115 MB of stale SQLite, 250 MB of wim's

Found by lifeboat (anfs-sujq3, its Spec section 6), 2026-12-29. `~/.cache/anfs/tools/dsm` holds
190 MB of indexes; the live three are vl3fvukzbv (anfs/technical, 38 MB), ivdxrlls6k (cnfs, 11 MB)
and j5ftceiysh (rws, 1 MB). The rest are of sources gone or moved, at old schemas, which nothing
reads: `anfs.sqlite3` (schema 17: this store under its label, before its id), `docs-b83935a3` (16:
`~/.local/share/anfs/spaces/anfs/technical/docs`, before the organisations' paths),
`docs-0a247db3` (16: `~/.local/share/anfs/work/wim/docs`), `docs-dd4b62b9` (16:
`~/.local/share/anfs/jobs/wim-cnfs/docs`), `docs-1c4645c9` (16: a workflow-spike sandbox's store),
`docs-clone-8b972588` (17: hearth's scratch clone), with their `.renames`. wim's cache
(`~/.cache/anfs/tools/wim`) is 250 MB: a script and a copy of the tree per store version, the
newest two kept.

To do: a rule for an index whose source is gone or whose schema is old (dsm index's own prune, or
`dsm index --prune`, shown with `-n`), and wim's the same; nothing deleted by hand. Each is
rebuildable from git, so deleting one loses nothing.
