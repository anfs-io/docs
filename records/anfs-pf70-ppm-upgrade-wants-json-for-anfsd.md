---
type: item
id: anfs-pf70
title: "ppm upgrade wants --json for anfsd"
kind: task
state: done
unit_id: 6uto690puj
tags: [toolkit]
created_at: "2026-12-14T14:00:00+08:00"
closed_at: "2026-12-14T14:00:00+08:00"
---

# ppm upgrade wants --json for anfsd

**Done** (anfs-lgd3-software.md, ppm 0.8.0): ~~ppm upgrade wants --json for anfsd~~: `ppm upgrade -n
--json` is `{"packages": [...], "software": [...]}`, the rows of `ppm list` and `ppm software
list`; anfsd's daily check can read it (or `ppm software list --status=outdated --json`).

