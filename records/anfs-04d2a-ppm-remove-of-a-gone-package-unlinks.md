---
type: item
id: anfs-04d2a
title: "ppm remove of a gone package unlinks paths another layer records and restores an old backup"
kind: bug
state: draft
unit_id: 6uto690puj
name: motor
created_at: "2026-12-30T13:30:44+08:00"
generated: {by: claude, at: "2026-12-30T13:30:45+08:00"}
---

# ppm remove of a gone package unlinks paths another layer records and restores an old backup

Found in talc (anfs-xd0jk), 2026-12-30, on this Mac: anfs/solana left anfs/extensions for lgat; `ppm install lgat/solana` took over its two links (`~/.config/sh/20-tools/solana.sh`, `~/.config/sh/00-env/solana.sh`, now in lgat/solana's tracker), and anfs/solana stays `gone` in `ppm list`.

`ppm remove -n anfs/solana` plans:

```
Remove anfs/solana (no source has it any more: undone from its tracker)
  unlink   ~/.config/sh/20-tools/solana.sh
  unlink   ~/.config/sh/00-env/solana.sh
  restore  ~/.config/zsh/solana.zsh: your original, from ppm's backup
```

ppm's README says a gone package's path that another installed package records now is left; the plan unlinks both, and restores a backup of a file from before the shell bands. Not run. Expected: both paths left (lgat/solana's), no restore of a path the package no longer has, and the gone tracker cleared by the next run as the README says.

## Log

### 2026-12-30

- rws/technical (report 7c7e22a7): anfs/pikvm stays in ppm list as gone on node3 and bp1 after rws/pikvm took over its links: the same leftover.
- rws/technical (note 28b61390), from node3 and bp1: with a moved package installed in both layers, anfs's layer (installed first) keeps its links and rws's are skipped, so installing the new layer over it is not enough: anfs's had to be removed first (network-tools, ssh, ventoy claimed so they stay). Same family as this bug: a package's move between sources needs ppm to hand its links over.
