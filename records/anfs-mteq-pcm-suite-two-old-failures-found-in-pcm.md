---
type: item
id: anfs-mteq
title: "pcm suite (`ANFS_TESTS_PMM_PCM=1`), two old failures found in pcm/01-run"
kind: task
state: done
unit_id: 2fsc6hvq0z
tags: [sources]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# pcm suite (`ANFS_TESTS_PMM_PCM=1`), two old failures found in records/anfs-9ozx-run.md

Done (core `375a7ed`, anfs 0.25.2, both stale tests, now manifest 21 and toolkit 3): ~~pcm suite (`ANFS_TESTS_PMM_PCM=1`), two old failures found in records/anfs-9ozx-run.md:~~ `manifest.bats` 55
expects exit 1 but a confirm without a terminal returns 77 since setup/01; `toolkit.bats` 83
uses a shell function as the compose runner, which pcm can't `exec`. One-line fixes each.

