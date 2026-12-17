---
type: item
id: anfs-8f6o
title: "ppm: a resource handler's seed counts as installed"
kind: idea
state: dropped
unit: catalog
tags: [toolkit]
created: 2026-12-14
closed: 2026-12-17
---

# ppm: a resource handler's seed counts as installed

**ppm: a resource handler's seed counts as installed** (resources/04 gap 4, what 05-records left):
`meta_add_resource` writes a tracker with no `version` before the install writes the real one.
If the install dies between, `meta_is_installed` counts it, `ppm list` shows `?`. by.sh already
treats a seed as nobody's; `meta_is_installed` could require `version`.

## Log

### 2026-12-17

- state: draft → dropped (claude-code)
Dropped: ppm's declared resources were removed (anfs-d0jy, core@8dec34b), so nothing writes a
seed any more; a seed an older ppm left still reads as no install (by.sh, check.sh).
