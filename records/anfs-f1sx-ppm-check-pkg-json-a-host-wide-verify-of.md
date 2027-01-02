---
type: item
id: anfs-f1sx
title: "ppm check [pkg...] [--json]: a host-wide verify of every link"
kind: task
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T16:48:40+08:00"
closed_at: "2026-12-16T18:03:38+08:00"
generated: {by: claude-code, at: "2026-12-16T16:48:38+08:00"}
---

# ppm check [pkg...] [--json]: a host-wide verify of every link

From anfs-5s1n (idea 2; chezmoi's `verify`). `ppm check [pkg...] [--json]` over every installed
package's links via `anfs_link_check`: each path `ok`, `missing`, `wrong` or `in the way`; exit 1
when any is not ok. For agents and anfs-ui: a host-wide drift answer.

## Log

### 2026-12-16

- state: ready → done (claude-code)
core@cf08b9f (core/ppm 0.13.0): `ppm check [pkg...] [--all] [--json]` (lib/ppm/check.sh): every
tracker's files: and links: in one yq, every link through one `anfs_link_check`. States: ok,
missing, wrong, in the way, plus **missing src** (the package dropped the file) and **gone** (no
source has the package: a link with the expected text would read ok against a removed home/).
Layer rule: a wrong link owned by `<src2>/packages/<pkg>/home/<path>` whose tracker holds the path
is ok (`layer: src2` in --json) unless both sources are listed and src2 is lower. A terminal lists
what is not ok (--all: every path) plus a summary on stderr; patterns are packages, `--state=` a
filter; exit 1 when a covered path is not ok. Tests: `packages/ppm/tests/check.bats` 10/10.
**Found:** yq 4.55 empties a `filename as $f` variable past the first file in a multi-file run;
`filename` used in each branch instead. This host: 198 paths, 196 ok, 2 gone (core/pvm, which no
source has any more: `ppm remove core/pvm`), exit 1.
