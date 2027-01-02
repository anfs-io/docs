---
type: item
id: anfs-m0ga
title: "cim's detail views"
kind: task
state: done
unit_id: 88snwjneq8
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-14T14:00:00+08:00"
---

# cim's detail views

**Done** (stack `990fac5`, cim 0.5.0; `../notes/cim-eval.md` "Done"): **cim's detail views** (2026-12-14, cli/08 left it out by decision): stack cim's show, info and
one-object status are not on `lib/anfs/detail.sh` (`Name:` first, lists as sections, `--json`
from the same calls; AGENTS.md "Detail views and --json"). Move them when cim is next worked on;
its tests leak ssh-agents (below), so run only the files it changes, with care.

