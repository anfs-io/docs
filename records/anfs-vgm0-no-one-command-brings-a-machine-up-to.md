---
type: item
id: anfs-vgm0
title: "No one command brings a machine up to its sources"
kind: idea
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [fleet]
name: trout
created_at: "2026-12-15T19:32:15+08:00"
---

# No one command brings a machine up to its sources

**No one command brings a machine up to its sources** (the person, 2026-12-15, the other Mac
after `anfs src update`: "the shell is broken"). `ppm upgrade` updates the software packages
brought in, not packages whose source moved; `ppm list` shows those as `outdated`, and each needs
`ppm install -r`, core/anfs first; stacks need `anfs install <stack>` again; moved libraries
(core/nats's bus.sh) need their package reinstalled. Wanted: one command (e.g. `ppm upgrade`
also re-installing `outdated` packages in dependency order, or `anfs update` = src update + that +
the installed stacks), and `anfs src update` saying "N packages outdated: <command>" at its end.
**Needs the person:** the command's name and whether `src update` runs it itself.
