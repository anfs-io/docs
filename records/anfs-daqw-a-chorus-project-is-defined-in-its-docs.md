---
type: item
id: anfs-daqw
title: "A chorus project is defined in its docs repo, not a hand-written file per machine"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-16T03:41:16+08:00"
closed_at: "2026-12-16T04:32:36+08:00"
generated: {by: claude-code, at: "2026-12-16T03:41:16+08:00"}
---

# A chorus project is defined in its docs repo, not a hand-written file per machine

## Spec

**Decided:** (the person, 2026-12-16) do away with `~/.config/chorus/projects/<name>.yml`, the
hand-written file per machine: it goes against anfs's conventions (declarations live in repos,
resolved through anfs's own ids) and it's brittle (2026-12-16: its runtime path pointed at
`~/.local/share/anfs/sources/runtime`, which never existed, so runtime was ungoverned and missing
from the reports; Sapphire has no such file at all).

A project stays the abstraction (a body of work: where it's written down plus the repos it
governs, across sources and space repos; not every project is software). Only its definition moves.

- **The definition lives in the project's docs repo**, versioned with the work: one small file
  beside FORMAT.md (e.g. `chorus.yml`), or the README's `chorus-format: 2` header, naming repos by
  the ids anfs already has, never paths:

  ```yaml
  name: anfs
  repos: [core, stack, anfs-dev, anfs-dev/runtime]   # source aliases, wsm repo ids
  report: {repos: [cnfs, anfs-dev/events]}
  ```
- **Found, not registered:** chorus finds projects by looking through the installed spaces' repos
  (`wsm repo ls --json`) and the sources for a chorus format-2 docs repo; `--repo <space>/<path>`
  and `--space` (chorus 0.9.1) address one. Every host gets the same definition from `git pull`.
- **Per machine, only what is the machine's:** the guard's `level` (block, warn, off), if it must
  differ per host, is a chorus setting (`chorus.env`/`chorus.local.env`, through `chorus config`),
  keyed by project name if needed; the default lives in the project file.
- **Migration:** `chorus migrate` (or `chorus project import`) writes the repo file from an existing
  `~/.config/chorus/projects/<name>.yml`, mapping paths to ids (refusing one with no id, naming
  it), then the old file is removed (`chorus project add|rm` go, or become the repo-file writers).
  Everything reading projects (brief, the guard, report, notify, lint's unmerged rule, the ui's
  Items plugin) reads the found definition.

Acceptance: with no `~/.config/chorus/projects/`, on a fresh host with the spaces installed,
`chorus brief`, the guard, `chorus report` and the Items plugin all find the anfs project; a repo
named by an id that doesn't resolve is a lint error naming it.

## Log

### 2026-12-16

- state: ready → done (claude-code): chorus 0.11.0 (stack@8c05412): projects found from the docs repo's chorus.yml; anfs's chorus.yml committed (docs@f27bacd); the person removes ~/.config/chorus/projects/anfs.yml with chorus project import anfs -y
