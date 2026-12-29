---
type: item
id: anfs-ncal
title: "vsm's Bitwarden providers need fnox ≥ 1.53.0"
kind: task
state: done
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# vsm's Bitwarden providers need fnox ≥ 1.53.0

~~**vsm's Bitwarden providers need fnox ≥ 1.53.0**~~ **Done for stack/bitwarden** (stack
99e0485, bitwarden 0.4.0): package.yml's `meta.fnox.min: 1.53.0` (a reader: `ppm list --meta
fnox.min --json`); `bitwarden status` has a `fnox` key (the version on PATH) and, when older, the
note `older than 1.53.0: ppm upgrade fnox` and a warning naming it; the README has the mise
cache line. Left: **vsm's warning** (`vsm status`'s `providers` check could read `ppm list
--meta fnox.min --json` for the backends in use and compare `fnox --version`; not done:
another agent was changing stack/vsm on `live-fixes`). Was (the person's live test, 2026-12-15): a
`bitwarden` provider with `collection` (decision 6's provider per vault) fails on fnox 1.52 with
`unknown option '--collectionid'` (fnox passed it to `bw get`); fixed in fnox 1.53.0 (jdx/fnox#1376,
released 2026-12-15). Declare the minimum in stack/bitwarden (or fnox's package), and have
`vsm status`/`bitwarden status` warn on an older fnox. mise's cached version list hid 1.53 for a
while (`MISE_FETCH_REMOTE_VERSIONS_CACHE=0 mise upgrade fnox`).

