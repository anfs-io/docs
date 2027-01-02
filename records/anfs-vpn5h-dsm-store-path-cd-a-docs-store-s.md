---
type: item
id: anfs-vpn5h
title: "dsm store path|cd: a docs store's directory, and the shell's cd into it"
kind: task
state: done
name: jungle
created_at: "2026-12-25T20:19:36+08:00"
closed_at: "2026-12-25T20:26:12+08:00"
generated: {by: claude-code, at: "2026-12-25T20:19:31+08:00"}
---

# dsm store path|cd: a docs store's directory, and the shell's cd into it

`dsm store ls` lists the docs stores (STORE, SPACE, SOURCE) but there is no way to go to one:
`dsm store cd anfs` says "dsm: unknown command 'store cd'".

Build `dsm store path [store]` and `dsm store cd [store]` the way `anfs source path|cd` was built
(anfs-zrmp0, kernel 2b942b53) and `ppm cd`:

- `path` prints the store's directory (the SOURCE column); the store named by its STORE name
  (`anfs`, `cnfs`, `rws`) or by its space (`cnfs/technical`: the store the space reads); none:
  the current directory's store, as `dsm store show` finds it. `--result text` (`--json` the path).
- `cd` changes into it through dsm's shell wrapper (`sh/20-tools/dsm.sh` calling core's `_anfs_cd -s
  store dsm`); the binary's `cmd_store_cd` says the function is missing.
- Completion: the store names and the spaces.
- Tests: dsm's bats, core's cd.bats. Docs: dsm's help and README, the dsm skill's command list.

## Log

### 2026-12-25

- state: draft → done (claude-code)
- Built and merged: kernel 11a0359c (dsm store path|cd, the dsm.sh wrapper, store show by a space; commands.bats, core's cd.bats pass; anfs tool validate dsm no new rows)
