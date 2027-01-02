---
type: item
id: anfs-z2pw
title: "ppm's order for a layered name both named and depended on"
kind: idea
state: draft
unit_id: 6uto690puj
tags: [toolkit]
name: palace
created_at: "2026-12-13T14:00:00+08:00"
---

# ppm's order for a layered name both named and depended on

**ppm's order for a layered name both named and depended on**: `ppm install core/anfs core/pcm`
(the system stack) installs core/anfs, then core/ppm, then rjayroach/anfs (the bare dependency's
other layer): the layers of one name are not next to each other, highest first, as
`resolve_deps` says. ppm 0.2.15's cross-run rule makes it harmless. Worth putting the layers of a
name together anyway.
