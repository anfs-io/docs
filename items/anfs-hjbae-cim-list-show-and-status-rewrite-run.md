---
type: item
id: anfs-hjbae
title: "cim list, show and status rewrite run directories without the site lock, racing apply"
kind: bug
state: ready
unit: deploy
created: 2026-12-24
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
