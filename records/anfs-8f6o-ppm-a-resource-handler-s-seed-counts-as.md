---
type: item
id: anfs-8f6o
title: "ppm: a resource handler's seed counts as installed"
kind: idea
state: dropped
unit_id: shqle1y94k
tags: [toolkit]
created_at: "2026-12-14T14:00:00+08:00"
closed_at: "2026-12-17T18:18:24+08:00"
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
