---
type: item
id: anfs-fdl9a
title: "anfs/linger: systemd's linger as a package, shown in the plan and undone by remove and implode"
kind: task
state: draft
unit_id: 6uto690puj
blocked_by_ids: [anfs-k61py]
tags: [fleet]
name: quail
created_at: "2026-12-23T20:38:58+08:00"
generated: {by: claude-code, at: "2026-12-23T20:38:49+08:00"}
---

# anfs/linger: systemd's linger as a package, shown in the plan and undone by remove and implode

After the k61py release (the person, 2026-12-23: "file it for after the release").

## Why

The person's rule (2026-12-23): any change anfs makes to a person's settings must be reversible,
as `anfs implode` promises, and it should be visible when it is made. Linger fails both today:

- Hidden: the install of whichever package first loads a user service (nats, anfsd) turns it on
  inside `anfs_service_linger` (kernel `distro/lib/anfs/service.sh`, anfs-bfq9). The result line
  is printed at the install's end, but the plan never lists it, and `ppm list` never shows it.
- Not reversible: nothing turns it off, neither `ppm remove` nor `anfs implode`. The state file
  `$ANFS_STATE_HOME/linger` already tells "on" (it was on before) from "enabled" (anfs turned it
  on), which is what a reverse needs.

## Spec

1. A package `anfs/linger` (Linux only; nothing on macOS, where launchd user agents need no
   linger). Its install hook calls `anfs_service_linger`, the same tries in the same order
   (loginctl, `sudo -n`, else the one sudo line for the person); it never prompts or fails.
2. nats, anfsd and anfs/herdr depend on it, so it appears in their install plans and in `ppm list`.
3. Its remove hook, and `anfs implode`, turn linger off only when the state file says anfs
   enabled it (`enabled`); `on` (it was already on) is left on. The same tries, or the one
   `sudo loginctl disable-linger $USER` line.
4. `ANFS_LINGER=false` still leaves it alone. `anfs bus status`'s linger row is unchanged.
5. Tests: bats with a loginctl stub (on before, off before, refused, opted out; install then
   remove; implode), in a temp HOME.

## Log

### 2026-12-23

- (claude-code) Built on branch `fdl9a`, not merged (the release freeze; the coordinator merges):
  kernel@9934f632 (~/work/fdl9a-kernel), extensions@aabf3ab (~/work/fdl9a-extensions).
  - `packages/linger` (layer common, 0.1.0-dev.1): `install_check` (the plan's hook line when it
    would turn linger on), `post_install` → `anfs_service_linger`, `post_remove` →
    `anfs_service_linger_off` (new, `lib/anfs/service.sh`): off only when the record says
    `enabled`, the same tries with `disable-linger`, else `sudo loginctl disable-linger <user>`;
    the record goes once it is off, a refusal keeps it. A reinstall (`keep_tracker`) changes
    nothing; ppm's implode does run it.
  - `anfs implode`: a plan line, and after ppm's implode `anfs_service_linger_off` for a record no
    package undid (a machine whose nats turned linger on before this package).
  - nats, anfsd (kernel) and herdr (extensions) `depends: [..., linger]`. `anfs bus status`'s row
    unchanged; `ANFS_LINGER=false` leaves it alone both ways.
  - `anfs_service_load` with no user manager yet now also waits when linger is on already (the
    package's install, just before: su -l), not only when it turned it on itself.
  - Tests: packages/linger/tests/linger.bats 10/10; packages/anfs/tests/service.bats 11/11 (one
    new); packages/anfs/tests/system.bats 13/14, two new implode tests pass, and test 7 (`anfs
    setup: the last step is stm install system`) fails on main as well. `ppm validate` over the
    two worktrees: 74 ok, 11 warn, no fail; `ppm install -n anfs/anfsd` (Linux, loginctl stubbed)
    shows `Install anfs/linger` with its hook line.
- (claude-code) Claude's choice, not confirmed by the person: anfs/linger has no `platforms:`
  (every platform, its hooks do nothing on macOS) rather than `platforms: [linux]`, because ppm's
  `depends:` is one list for every platform and a dependency this machine does not support stops
  the install (installer.sh: "not supported on macos"). So on macOS it is in the plan and `ppm
  list` with no change. The alternative is ppm skipping a dependency whose platforms exclude this
  machine, a change to resolution.
- (claude-code) Claude's choice, not confirmed by the person: layer `common` (any user service's,
  the anfs layer's and the fleet's), not `core` (which would add it to the core formula).
- (claude-code) Claude's choice, not confirmed by the person: with `ANFS_LINGER=false` the remove
  leaves linger on even when the record says anfs turned it on (the person manages it), and keeps
  the record.
- (claude-code) Left for the coordinator: nats, anfsd and herdr's versions are not bumped, so a
  machine gets anfs/linger at their next version (vrm's, after the release). hc (herdr-core) turns
  linger on itself at run time; anfs records nothing for that, so no remove undoes it.
- (claude-code) Merged after 0.51.0: kernel `fdl9a` rebased on main 68ae8c2e (ov2uo's merge) with
  no conflict (9934f632 → 5fbc1940) and merged `--ff-only` into kernel main at 5fbc1940;
  extensions `fdl9a` was on main already, merged `--ff-only` at aabf3ab. Worktrees and branches
  removed, nothing pushed. Tests at the rebased heads: linger.bats 10/10, service.bats 11/11,
  system.bats 13/14 (test 7 fails on main as well: 11/12 there). `ppm validate` over both: 74 ok,
  27 warn, no fail. `ppm upgrade -y` on this Mac installed anfs/linger 0.1.0-dev.1 (no change on
  macOS) with nats and anfsd (0.51.0), which restarted the bus; `ppm check` 240 ok, `anfs bus
  status` ok (the session watch too) but `post-merge core`, an old run's failure (066a667,
  2026-12-15).
