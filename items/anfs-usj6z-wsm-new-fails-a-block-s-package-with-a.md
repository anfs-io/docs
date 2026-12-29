---
type: item
id: anfs-usj6z
title: "wsm new fails: a block's package with a command but no section command is called"
kind: bug
state: done
repo_names: [kernel]
name: cobra
created_at: "2026-12-27T04:50:40+08:00"
closed_at: "2026-12-27T05:03:57+08:00"
generated: {by: claude-code, at: "2026-12-27T04:50:33+08:00"}
---

# wsm new fails: a block's package with a command but no section command is called

`wsm new lgat/technical` (the person, 2026-12-27) printed `cxm: unknown command 'section'` and
`wsm: cxm section show failed (exit 64); nothing done`.

Cause: `distro/lib/anfs/sections.sh`'s `_anfs_sections_build` took a block's tool to be any
package that ships a command of its own name, while its header says only a package whose command
has a `section` command gives the block's default and questions. Since 2064d9f2 (2026-12-24,
"space.yml by package") cxm, hrm, pcm, pmm, rsm (and anfsd, whose service binary is
`.local/bin/anfsd`) declare `meta: section:` without one, so `wsm create` called
`cxm section show` and failed: `wsm new` broken since 12-24; `wsm/tests/sections.bats` had no
package with a command but no `section`.

Fix at the declaration (as the kinds register's flags, anfs-x11ls): `meta: section: {schema:
section.schema.yml, command: true}`; `command: true` only where the command has `section` (agm,
dsm, psm); without it the package declares the schema alone and `wsm create` leaves its block to
the cascade, else out.

## Log

### 2026-12-28

- Alias funnel renamed cobra (pasture Q13's note, filed as walnut, anfs-wzp7s: an alias is never reused): funnel had been given again to anfs-31njv, which keeps it, this item being closed and named nowhere by it.

### 2026-12-27

- state: ready → done (claude-code): fixed in kernel c4c809d2
- fixed: job fix-usj6z, kernel c4c809d2 (meta.section {schema, command: true}; only agm, dsm, psm give their blocks)
  Reproduced in a temp HOME: a package linking a command without `section` made `wsm create` fail
  with `plain section show failed (exit 64); nothing done`. Fixed in lib/anfs/sections.sh: the build
  takes the package's command for its block's tool only when its declaration says `command: true`;
  every kernel package.yml declares `section: {schema: section.schema.yml}` (agm, dsm, psm with
  `command: true`). Tests: core sections.bats and wsm sections.bats (a command with no section
  command; the kernel's own declarations with their commands linked), 27/27; wsm validate, repos,
  manage, ids, install, scope, events, 130/130; after the rebase sections, validate, manage 78/78;
  ownership, layering, calls clean. Reinstalled core, agm, cxm, dsm, hrm, pcm, pmm, psm, rsm, wsm;
  anfsd's install is by hand (the person's): nothing in its code changed, only its package.yml.
  Live read: `wsm section list lgat/usj6z-check` asks agm, dsm, psm only.
  Coordinator's agent, 2026-12-27.
