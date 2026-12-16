---
type: item
id: anfs-2tjw
title: "core/ppm: remove_from_file breaks on a / in the line under GNU sed"
kind: bug
state: ready
unit: ppm
created: 2026-12-16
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
