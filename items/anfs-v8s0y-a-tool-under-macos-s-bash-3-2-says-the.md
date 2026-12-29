---
type: item
id: anfs-v8s0y
title: "A tool under macOS's bash 3.2 says the anfs library is missing"
kind: bug
state: draft
unit_id: cross-platform
tags: [opening-night]
name: tempo
created_at: "2026-12-28T15:59:55+08:00"
generated: {by: claude-code, at: "2026-12-28T15:59:46+08:00"}
---

# A tool under macOS's bash 3.2 says the anfs library is missing

## Spec

Under sshd's bare PATH (`/usr/bin:/bin:/usr/sbin:/sbin`), a tool run by its absolute path on a Mac
starts in macOS's `/bin/bash` 3.2 (its `#!/usr/bin/env bash`) and fails with a message that names
the wrong cause. Reproduction (found 2026-12-28, the coordinator):

    env -i HOME=$HOME PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/bash -c '$HOME/.local/bin/pcm --help'
    pcm: the anfs library is missing or out of date; run: ppm install -f anfs/core

`anfs` itself runs there. The library is installed and current; the shell is the old one.

- A tool started by a bash older than the floor's shall say so (the bash it got, the one it needs),
  never that the library is missing.
- Whether an entry re-executes itself under the floor's bash 5 is fleet's remote-call design
  (mayfly, anfs-nxnc8; butter, anfs-3x0ts), not this bug.
