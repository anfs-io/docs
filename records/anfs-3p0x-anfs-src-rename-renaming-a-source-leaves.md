---
type: item
id: anfs-3p0x
title: "anfs src rename: renaming a source leaves its packages' links and ppm records behind"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T16:39:24+08:00"
closed_at: "2026-12-16T17:09:05+08:00"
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

**Log:** 2026-12-16, core@0040b54 (core/anfs 0.37.0): `anfs src rename [-n] <old> <new>`
(lib/anfs/rename.sh). It moves the clone (or finishes one moved by hand: `sources/<old>` a link to
`sources/<new>`), renames the user.yml key when it lists `<old>`, moves ppm's trackers to
`installed/<new>/` (a tracker under both names is merged: by, files, links, resources and software
the union) and rewrites `<old>/` to `<new>/` in every tracker's `by:` (dep:, stack:, container:,
any --by label), claims.yml, the backup manifest, anfs's callbacks and stack records, psm's
skills.yml and pmm's machine state; moves `~/spaces/<old>`; relinks every link into
`sources/<old>/` relative into `sources/<new>/`; then removes the `sources/<old>` link. No install,
no remove, no hook. Tests: packages/anfs/tests/src-rename.bats (5, pass). On Sapphire, once core is
pushed and pulled (`anfs src update core`):

    anfs src rename -n user rjayroach      # the plan: 7 trackers merged, 1 moved, the labels, the links
    anfs src rename user rjayroach
    anfs src ls                            # no user; rjayroach a clone
    ppm list | grep '^user/'               # nothing
    ppm show rjayroach/anfs                # by: dep:core/wsm, dep:core/pcm, ... (the claims followed)
    grep -rlE '(^|[^A-Za-z0-9_.-])user/|sources/user' ~/.local/state/ppm ~/.local/state/anfs/stacks ~/.local/state/anfs/callbacks ~/.local/state/psm   # nothing
    find ~/.claude ~/.config ~/.local/bin ~/.local/lib ~/.ssh -maxdepth 3 -type l -lname '*sources/user*'   # nothing

Then `ppm remove -y`, `ppm install -f` and stacks see `rjayroach/*` only; `state: done` when it
checks out there.

- 2026-12-16, Sapphire (sapphire-main): `anfs src rename user rjayroach` ok 0, 13 s, 6 changes, nothing removed (7 trackers merged, 1 by: rewritten, ~/spaces/user moved, 14 links relinked, the temporary link gone). Checks pass: no `user` in `src ls`, ppm or the state dirs; rjayroach/anfs carries the dep:core/... claims; secrets.toml, ~/.claude/CLAUDE.md and authorized_keys resolve into sources/rjayroach; ssh to GitHub works.

## Log

### 2026-12-16

- state: ready → done (claude-code)
