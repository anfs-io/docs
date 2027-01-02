---
type: item
id: anfs-6fkkq
title: "FORMAT 3: three items fail the schema that wim validate passes (needs a list, no created_at)"
kind: bug
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-gzh5w]
name: bean
created_at: "2026-12-29T14:59:24+08:00"
generated: {by: claude, at: "2026-12-29T14:59:24+08:00"}
---

# FORMAT 3: three items fail the schema that wim validate passes (needs a list, no created_at)

The quire-orm spike's schema check (sdk branch quire-orm, 5269fa9), run on the migrated anfs/technical
store (FORMAT 3), finds 3 items that `wim validate` lets through:
- anfs-6uzof: `needs` is a list (FORMAT 3: one value, `person`);
- anfs-8xxb and anfs-lp0r: no `created_at` after `dsm migrate --to 3` (git gave none, and the
  14:00 fallback did not reach them).
Fix the three records, and make wim's lint (and dsm migrate) catch both shapes, with tests.
