---
type: item
id: anfs-2onie
title: "anfs-core formula rewrites lib/anfs/VERSION that the 0.52.0 tarball carries: installs fail"
kind: bug
state: draft
unit_id: 4s0uotm6r0
tags: [opening-night]
name: sandbar
created_at: "2026-12-29T17:21:25+08:00"
generated: {by: claude, at: "2026-12-29T17:21:25+08:00"}
---

# anfs-core formula rewrites lib/anfs/VERSION that the 0.52.0 tarball carries: installs fail

## Bug

A fresh install of anfs 0.52.0 through the tap fails (BP1, 2026-12-29): `RuntimeError: Will not overwrite .../Cellar/anfs-core/0.52.0/lib/anfs/VERSION`. Since 0.52.0-dev.2 the release's versions step commits `distro/lib/anfs/VERSION` into the kernel, so the tarball carries it; `Formula/anfs-core.rb` installs `distro/lib/anfs` and then writes `lib/anfs/VERSION` again, which Homebrew refuses.

## Fix

The formula no longer writes VERSION: the tarball's, set by vrm at the tag, is the one (a `--HEAD` install reads main's). This Mac runs from the linked sources, so only a brew install hits it.
