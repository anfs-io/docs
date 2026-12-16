---
type: item
id: anfs-3p0x
title: "anfs src rename: renaming a source leaves its packages' links and ppm records behind"
kind: bug
state: ready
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

**Log:** 2026-12-16, Sapphire: `ppm remove -y user/<pkg>` then `install -f rjayroach/<pkg>` worked
only for pjm. The other 7 are refused: dependents' claims are recorded against `user/<pkg>`
(user/anfs needed by core/wsm, podman, varlock, pcm, pmm, psm, stack/vsm; claude and git by
stack/firstmate; ssh by stack/git, pikvm, remotefs, 1password; vsm by stack/1password; fnox by
stack/vsm, 1password, tailscale, rjayroach/pjm; tailscale by rjayroach/tailscale). `remove -f`
is too risky (it could remove the tailscale cask and unlink ~/.ssh/authorized_keys). Sapphire
runs through a temporary `sources/user → rjayroach` link until `anfs src rename` exists; it must
rewrite ppm's records **and the claims** from `<old>/` to `<new>/`, relink, and remove nothing.
