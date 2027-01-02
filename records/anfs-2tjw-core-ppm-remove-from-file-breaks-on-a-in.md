---
type: item
id: anfs-2tjw
title: "core/ppm: remove_from_file breaks on a / in the line under GNU sed"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T20:13:32+08:00"
closed_at: "2026-12-16T20:26:58+08:00"
generated: {by: claude-code, at: "2026-12-16T20:10:56+08:00"}
---

# core/ppm: remove_from_file breaks on a / in the line under GNU sed

## Spec

Found fixing anfs-dlnu (for anfs-khyn): `remove_from_file` (core/ppm lib/ppm/core.sh) escapes the
line into bracket expressions inside a `/…/d` address; `[/]` does not hide the delimiter from GNU
sed, which ends the address there, so a line with a `/` (`Include config.d/*.conf`) is never
removed on Linux (BSD sed on macOS takes it). From GNU sed's parsing, not reproduced here (no GNU
sed on this Mac). stack/ssh no longer uses it. Fix: escape `/` as `\/` (or filter with
`grep -vxF` into the file in place).

## Log

### 2026-12-16

- state: ready → done (claude-code)
Fixed in core@8422678 (ppm 0.13.1): `remove_from_file` uses no sed: `grep -vxF` into a temp file,
written back with `cat >` (a link stays a link, the mode is kept). No gsed here: the new test runs
the function with `os` stubbed to linux, the GNU code path, which failed before (BSD sed took the
pattern as `-i`'s suffix) and passes now. Tests: ppm file-lines.bats 5/5.
