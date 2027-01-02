---
type: item
id: anfs-59reh
title: "Fresh install on BP1: setup says anfs-agents is not brewed, tag read as a commit, ppm check named"
kind: bug
state: draft
unit_id: 4s0uotm6r0
tags: [opening-night]
name: wren
created_at: "2026-12-29T17:30:44+08:00"
generated: {by: claude, at: "2026-12-29T17:30:44+08:00"}
---

# Fresh install on BP1: setup says anfs-agents is not brewed, tag read as a commit, ppm check named

## Found

BP1's fresh 0.52.0 install from install.sh (2026-12-29; logs in the coordinator's scratchpad bp1/install-run2.txt):

1. `anfs setup` said "Not brewed: anfs-io/tap/anfs-agents" right after brew installed it (Linuxbrew, /home/linuxbrew/.linuxbrew).
2. git warned "refs/tags/v0.52.0 b921861 is not a commit!" while setup read the tag (an annotated tag read as a commit: a missing `^{commit}`).
3. `ppm check` is named in the docs or a skill the install agent read, but 0.52 has no such command (`ppm list` is).
4. `anfs path show iso` is `~/.cache/anfs/isos`, laid out `isos/<name>`; ISOs kept from before are flat files there, which the ISO tool may not see.

Each: reproduce, fix with its test or say why not.
