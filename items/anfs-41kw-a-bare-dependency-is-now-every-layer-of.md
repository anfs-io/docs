---
type: item
id: anfs-41kw
title: "a bare dependency is now every layer of the name (`anfs_resolve`), and a dependency installed and…"
kind: task
state: done
tags: [toolkit]
created_at: "2026-12-12T14:00:00+08:00"
closed_at: "2026-12-12T14:00:00+08:00"
---

# a bare dependency is now every layer of the name (`anfs_resolve`), and a dependency installed and…

**Done** (core `d60a790`, ppm 0.2.14, anfs 0.3.3, branch `ppm-layered-deps`): a bare dependency
is now every layer of the name (`anfs_resolve`), and a dependency installed and current in every
layer is left as is (`-r` installs it again). Kept below for the record.
**ppm: a dependency on a layered package installs only its lowest layer** (2026-12-12, to file
with `anfs report --package core/ppm`: filing failed here because `gh` had no login in a
non-interactive shell). After core `80a0eb0` gave seven core packages `depends: [anfs]`,
`ppm install pcm` reinstalled core/anfs alone. Its stow check found `.config/anfs/anfs.env` linked
to rjayroach/anfs (the user layer) and aborted everything. `ppm install anfs` by name handles
both layers. The workaround is `-s`. Probably the same for any bare dependency on a package a user
source layers (stack/1password depends on ssh; rjayroach has ssh). Expected: a dependency counts as
satisfied when it's installed, or is reinstalled the way `ppm install <name>` does it.

