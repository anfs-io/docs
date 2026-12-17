---
type: item
id: anfs-fxou
title: "Catalog vocabulary (c): images promoted to a top-level images/ kind"
kind: plan
state: draft
unit: machine-images
after: [anfs-d0jy]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T17:41:16+08:00"}
---

# Catalog vocabulary (c): images promoted to a top-level images/ kind

## Spec

`images/` is a top-level kind (anfs-vkaq): pmm reads `<source>/images/<name>/` (and `~/.config/pmm/images/` locally), core's and stack's images move there with history, sources' provides/manifests, the pmm-images skill and tests follow, and `machines/images/` is still read, with a deprecation warning, for one release (anfs-6do3's image moves with them).
