---
type: item
id: anfs-6iad
title: "Rename the `stack` source"
kind: idea
state: draft
unit_id: g3hz3eprph
tags: [toolkit]
name: birch
created_at: "2026-10-20T14:00:00+08:00"
---

# Rename the `stack` source

**Rename the `stack` source** (anfs-io/stack): with `stacks/` a resource, `stack/ruby` and
`stacks/` read alike. Later; live with it until then (2026-10-19).

Under anfs-t0r8s (2026-12-22) a source's name is in no address: `stack/<name>` becomes `anfs/<name>`,
so the repo's name stops reaching users. The rename is then a GitHub rename, the checkout's folder
(`sources/anfs/stack`) and the tool's default layer that declares it; developers' docs follow. (Core's
own repo is `anfs-io/system`, labelled core: the same holds for it.)
