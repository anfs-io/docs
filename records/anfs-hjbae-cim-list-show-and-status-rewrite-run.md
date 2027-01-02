---
type: item
id: anfs-hjbae
title: "cim list, show and status rewrite run directories without the site lock, racing apply"
kind: bug
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-24T09:17:04+08:00"
closed_at: "2026-12-24T09:41:20+08:00"
generated: {by: claude-code, at: "2026-12-24T09:16:54+08:00"}
---

# cim list, show and status rewrite run directories without the site lock, racing apply

From [anfs-ebmdf](anfs-ebmdf-commands-that-write-where-they-should.md)'s research, finding 2.

`cim network|service list/show` and `cim status` made each entry's run directory again
(`cim_entry_stage` → `cim_entry_render`: main.tf, backend.hcl, the tfvars, entry.json,
site.json, entries.json `rm -f` then rewritten) to get its fingerprint, without the site's
lock, while an apply holding it reads the same files.

The fix: a read makes the fingerprint in memory (`cim_entry_render <layer> <name> -`, the same
fingerprint a run directory gives) and writes nothing; the run directory is made only by the
runs that hold the lock (plan in the cache, apply, verify, destroy).

## Log

### 2026-12-24

- state: ready → done (claude-code): merged: extensions eab8af8
- (claude-code) Fixed in extensions eab8af8: list, show and status make an entry's fingerprint in memory (cim_entry_render <layer> <name> -, the same fingerprint a run directory gives) and write nothing; the run directory is made only under the lock (plan, in the cache; apply, verify, destroy). site.pub is written only when it changed. Test: reads write nothing, under a fake apply holding the lock and reading the run directories (fails on the old code: a run directory changed under it). cim suite 200/200 in the Linux bench.
