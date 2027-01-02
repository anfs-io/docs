---
type: item
id: anfs-zr85
title: "chorus promote and chorus state: an item's lifecycle in one command"
kind: idea
state: done
unit_id: cqcsqv8hpd
created_at: "2026-12-16T02:49:56+08:00"
closed_at: "2026-12-16T03:32:36+08:00"
generated: {by: claude-code, at: "2026-12-16T02:49:56+08:00"}
---

# chorus promote and chorus state: an item's lifecycle in one command

## Spec

**The person's ask, 2026-12-16** (after asking how the flows work: promoting an idea to a plan is
today a hand edit of `kind` and the body).

- `chorus promote <id>`: an idea (or bug, task) becomes a plan: `kind: plan`, and the body gets the
  plan sections' skeleton (`## Spec` with an acceptance line to fill, `## Plan`, `## Tasks`, `##
  Log`) below what's there, nothing removed; state stays `draft` until the design is agreed.
- `chorus state <id> <draft|ready|done|dropped> [--note "..."]`: sets `state`, `closed:` for done
  or dropped, a `## Log` line (date, who, the note); refuses `done` when lint's unmerged rule would
  fail (its commits on an unmerged branch), naming the branch.
- Both commit the one file with `Chorus-Item: <id>` (or with `--no-commit`), and run `chorus units
  sync` when the unit's list changes, so `chorus lint` stays clean in one step.
- Lifecycle gates later (anfs-8qa9 idea 3: declared transitions, e.g. no `ready` with open
  critical review findings).

## Log

### 2026-12-16

- state: draft → done (claude-code): stack@ab1548d (chorus 0.9.0): chorus state, promote, set (one commit each, Chorus-Item, units synced, --project, --json result); tests in write.bats
