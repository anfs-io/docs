---
objective: anfs-dev's docs say what is true now, and a session finds the current work without reading them whole
status: decided 2026-12-11 with the person; scope below, plans to write; after shell-frameworks
---

# docs-cleanup

Asked by the person 2026-12-11, after shell-frameworks. Run through chorus, as its second managed
unit. The review (`dev-process/README.md`, Thread 1) found the state this starts from.

## What is known to be wrong

- **Tracking stopped on 2026-10-24** while ~150 commits followed: agents/06 (the coordinator, its
  status line, leases, `anfs:`), 04a, the post-merge runner, ADR anfs-001 have plans or none and
  are not in the ROADMAP's state. Bring them in as units and plans with their status.
- **Unit statuses are prose** and several read `pending` for merged work (`machine-images`, `cli`,
  `dev-source`, `linker` in part).
- **`ROADMAP.md` is 28 KB** of prose with ticks, a units table and rules for agents that predate
  chorus; `ROADMAP-apps.md` beside it.
- **`BACKLOG.md` is 36 KB**: ideas and the bug reports `anfs report` files there, mixed.
- **Old names** (pre-merge sources, `pvm`, `psm-foundation`, `factory-*`): finished units left as
  written, unfinished ones updated; which are which is not marked.
- `AGENT-NATIVE*.md` at the top level, three files, 65 KB.
- `dev-process/` holds a handoff, three notes and two threads: what stays, what becomes units.

## Decisions

None yet: the shape follows from chorus's default format (`units/chorus.md` decision 3), as far as
chorus 03 and 04 have settled it by then.

## Plans

To write after shell-frameworks.
