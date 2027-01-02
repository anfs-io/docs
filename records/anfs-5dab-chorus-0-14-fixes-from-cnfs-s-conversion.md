---
type: item
id: anfs-5dab
title: "dsm: the fixes from cnfs's conversion to format 2 (appwork's feedback)"
kind: task
state: dropped
unit_id: 1y234rcrkc
created_at: "2026-12-16T06:50:10+08:00"
closed_at: "2026-12-24T17:45:37+08:00"
generated: {by: claude-code, at: "2026-12-16T06:50:04+08:00"}
---

# dsm: the fixes from cnfs's conversion to format 2 (appwork's feedback)

## Spec

cnfs converted to format 2 on 2026-12-16 (appwork, ~/spaces/cnfs/cnfs-dev/docs on Sapphire, item
cnfs-6gmi: 16 units, catalogs crm 77 / marketing 94 / social 93 / bookings 124 rows, 43 items).
Its feedback on `chorus` 0.14.0 (its records now dsm's), to fix:
1. `chorus project add` in a fresh docs repo writes `chorus.yml` but not `items/` and `units/`, so
   `chorus new item` then fails ("`not a chorus source`"). Create them (or the guide says so).
2. CONVERTING.md's step order fights `[lint: link]`: step 2's units link to `.features.md` (step 3)
   and `.progress.md` (step 6), errors until those exist. Reorder, or say lint is expected red
   until step 6.
3. `[lint: link]` errors on a backticked path into another project's repo (e.g. anfs-dev's
   units/agents/01-events/plan.md, here not backticked): no way to mark a path foreign (a `<repo id>:path` form, or
   skip backticked paths that don't resolve in the docs repo when they name another repo).
4. `chorus units` with no subcommand prints help, though its help says flags with no command go to
   `units list`.
5. No way to set an item's `repos:` (`new item --repos`, `chorus set <id> repos`), and `new item`
   takes no body (`--body-file`, or stdin).
6. `chorus brief` mentions items and `Chorus-Item: <id>` but not catalog rows or `<unit>#<slug>`
   trailers.
7. CONVERTING.md doesn't cover project-wide decisions from a ROADMAP (no unit, no ADR: appwork
   put them on a unit as D1–D5) or "what an agent needs to know" sections (moved to the code
   repos' AGENTS.md): add both.
Worked well (keep): Area cells checked against the unit's `area/` tags, Slug cells,
`features --json`, `project show`.
Also seen: a repo named in `repos:` because a ROADMAP plans work there (cnfs/apps/showcase) puts
it under the guard's block on that host; that is the format working, but `planned:` vs `repos:`
guidance belongs in CONVERTING.md.

Dropped by the person (2026-12-24, the triage of the ready items): fixes from cnfs's format-2 conversion: Written against chorus 0.14 (project add, brief, CONVERTING.md, gone); item 5 done.

## Log

### 2026-12-24

- state: ready → dropped (claude-code)
