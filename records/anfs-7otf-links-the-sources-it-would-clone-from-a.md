---
type: item
id: anfs-7otf
title: "`install.sh --sources DIR` links the sources it would clone from `DIR/<alias>`; a source whose…"
kind: task
state: done
unit_id: 4s0uotm6r0
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# `install.sh --sources DIR` links the sources it would clone from `DIR/<alias>`; a source whose…

**Done** (core 73fe8e0, anfs 0.26.0; anfs-dev e16c6c6, dev 0.1.24; [setup/07](anfs-reya-install-sources.md)):
`install.sh --sources DIR` links the sources it would clone from `DIR/<alias>`; a source whose
directory is a link is never cloned or pulled (`gitsrc_linked`), so a local `--repo` is not pulled
either; the round trips and `ppm container|vm install` run it, nothing pre-linked. Left:
- ~~**core/ui fails on a fresh install**~~ **Done** (cce5b7b, anfs 0.28.0, core/system 0.2.0,
  pcm 0.13.0, ui 0.4.0; stack af71f22; chorus decision 20): core/system no longer has core/ui
  (the base runs no background process; the `chorus` stack runs it), and the ui's reader mount
  was made optional (pcm 0.13's `x-pcm.mounts` `source:`, "Bus off"; replaced by core 45d2316:
  the ui depends on the bus).
  A fresh Debian install in a container ends `complete`, core/system `installed`. Was:
  core/system started core/ui, whose compose.yml mounted `${HOME}/.local/state/nats/users/reader`,
  which only core/nats makes: core/system `partial`, install.sh non-zero.
- **The person's `~/scratch/vm-mac/install-anfs*.sh`** still pre-link `/src` and write `user.list`:
  `bash /src/core/install.sh --sources /src [--repo /src/rjayroach]` replaces that.
- ~~`anfs src add <local path>` links the source only at the next `anfs src update`~~ **Done**
  (core b82721e): it links at once (`gitsrc_link_local`; added again, linked again), lists a
  relative path whole, and refuses one that is not a directory (1). A git URL is still cloned
  by `src update` (the summary no longer says "and clone it").
- pcm: two `pcm run` of one project at once collide (`pod_<project>` already exists, podman
  compose's traceback); `pcm remove` with no service named is a usage error in a project
  directory, though `up`/`down`/`validate` act on the project.

