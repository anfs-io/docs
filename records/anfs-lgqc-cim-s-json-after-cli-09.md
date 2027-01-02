---
type: item
id: anfs-lgqc
title: "cim's --json after cli/09"
kind: task
state: done
unit_id: 88snwjneq8
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# cim's --json after cli/09

**Done** (stack `990fac5`, cim 0.5.0): **cim's --json after cli/09** (2026-12-15, cli/09): cim was left out of the conversion (the
person's decision), but it calls core's `anfs_result`. So `cim site show --json`, `status`,
`device ...` and `site key` now print `{"result":{...}}` lines with untyped values, and an
empty value is null. cim's tests that read `.site`, `.device` and so on will fail until cim
moves its shows to lib/anfs/detail.sh (cli/08's cim line) and its actions to the helpers.
Not run (cim's tests are excluded).

