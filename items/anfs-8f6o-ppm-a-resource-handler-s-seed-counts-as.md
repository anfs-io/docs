---
type: item
id: anfs-8f6o
title: "ppm: a resource handler's seed counts as installed"
kind: idea
state: draft
unit: resources
tags: [toolkit]
created: 2026-12-14
---

# ppm: a resource handler's seed counts as installed

**ppm: a resource handler's seed counts as installed** (resources/04 gap 4, what 05-records left):
`meta_add_resource` writes a tracker with no `version` before the install writes the real one.
If the install dies between, `meta_is_installed` counts it, `ppm list` shows `?`. by.sh already
treats a seed as nobody's; `meta_is_installed` could require `version`.
