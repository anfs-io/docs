---
type: item
id: anfs-3p0x
title: "anfs src rename: renaming a source leaves its packages' links and ppm records behind"
kind: idea
state: draft
unit: ppm
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T16:39:23+08:00"}
---

# anfs src rename: renaming a source leaves its packages' links and ppm records behind

Found 2026-12-16 converting Sapphire to YAML lists (anfs-xe2c): it cloned rjayroach/anfs as
`sources/user`; the new user.yml names it `rjayroach`. No `anfs src` verb renames a source, so it
was done by hand: `mv`, a temporary `sources/user` link, then `ppm install -f rjayroach/<pkg>` for
the 8 packages. `-f` did not relink files the old id `user/<pkg>` owned (~/.claude/*,
~/.config/fnox/secrets.toml, vsm, pjm), and ppm kept listing `user/*` as installed beside
`rjayroach/*`; it took `ppm remove user/<pkg>` then `install -f` per package. Wanted:
`anfs src rename <old> <new>` (moves the clone, rewrites ppm's records and relinks), or ppm
treating a link into the same file of a renamed source as its own.
