---
type: item
id: anfs-usj6z
title: "wsm new fails: a block's package with a command but no section command is called"
kind: bug
state: ready
repos: [kernel]
alias: [funnel]
created: 2026-12-27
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
