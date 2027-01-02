---
type: item
id: anfs-zmv5e
title: "pmm volumes: a host path from any paths-register variable; an unknown one refused, named"
kind: bug
state: done
unit_id: vyc5p2ov6a
repo_names: [kernel]
name: bantam
created_at: "2026-12-30T15:46:15+08:00"
closed_at: "2026-12-30T16:16:41+08:00"
generated: {by: claude, at: "2026-12-30T15:46:16+08:00"}
---

# pmm volumes: a host path from any paths-register variable; an unknown one refused, named

lgat's machine commit (after clove, anfs-8hfoj) fails `volumes: '${ANFS_SOURCES_HOME}/lgat/anfs' is a
named volume`: pmm takes a host path that starts `.`, `/`, `~` or the one variable
`${ANFS_DATA_SOURCES_HOME}` it hard-codes, and calls anything else a named volume. The old name
`${ANFS_SOURCES_HOME}` (pug renamed it) is not the register's, so the message misleads.

The fix (the person's go, 2026-12-30): a volume's host side may start with any variable of anfs's
paths register (`anfs path list`'s VARIABLE: a root's `ANFS_<BASE>_<WORD>_HOME`, or a base's
`ANFS_<BASE>_HOME`), expanded where pmm resolves host paths (vol_host, as `~`), validated as a host
path; a `${NAME}` the register has not is refused, naming it. lgat's machine.yml moves to
`${ANFS_DATA_SOURCES_HOME}` (talc, anfs-xd0jk).

## Log

### 2026-12-30

- state: draft → done (claude)
- Fixed in kernel bed1685e: vol_var expands a leading ${NAME} of the paths register (a root's ANFS_<BASE>_<WORD>_HOME, a base's ANFS_<BASE>_HOME) in vol_host; validate and --volume refuse any other, naming it. Test: project.bats 'volumes: a HOST may start with a variable...'. pmm project/machine/sources/dry-run: project 4 and sources 9, 12 fail on main alike. core --changed main: 336 passed, 13 failed, the same 13 tests as main by name. lgat's machine moved to ${ANFS_DATA_SOURCES_HOME} and lgat/solana-dev (lgat .anfs 8939987, pushed); pmm validate passes (one warn: ~/spaces/lgat is not a directory here).
