---
type: item
id: anfs-z2xsg
title: "The ui shows host paths under the home as /Users/<name>, not ~: Dir.home is the container's"
kind: bug
state: draft
unit_id: 8mw2aomzbf
name: freckle
created_at: "2026-12-19T20:56:00+08:00"
generated: {by: claude-code, at: "2026-12-19T20:55:07+08:00"}
---

# The ui shows host paths under the home as /Users/<name>, not ~: Dir.home is the container's

Found building anfs-qen3r (2026-12-19). In the container `Dir.home` is `/root`, so
`Views::SpacePage.home` (the Spaces list's directory under each id, a space page's directory) and
`Views::Panel::HOME` never match the host's home: the live ui shows
`/Users/robertroach/spaces/anfs-dev` where the specs (run with the host's layout) expect
`~/spaces/anfs-dev`.

Fix: the host's home given to the container (an env pcm sets from the host, e.g. `ANFS_HOST_HOME`)
and one helper the views share for "a path under the home as ~".
