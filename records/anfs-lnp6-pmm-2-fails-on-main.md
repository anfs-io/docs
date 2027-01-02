---
type: item
id: anfs-lnp6
title: "pmm `image-validate.bats` 2 fails on main"
kind: bug
state: done
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# pmm `image-validate.bats` 2 fails on main

**Done** (core 3fc21a7: the test's three expected messages brought to what validate says now;
nothing in pmm was wrong): ~~**pmm `image-validate.bats` 2 fails on main**~~ (2026-12-14, found by cli/03 phase 3): "iso: an
id per declared arch..." expects `iso.arm64: the catalog entry 'loose' pins no sha256` and pmm
validate no longer says it. Not looked into.

