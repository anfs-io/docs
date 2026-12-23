---
type: item
id: anfs-fdl9a
title: "anfs/linger: systemd's linger as a package, shown in the plan and undone by remove and implode"
kind: task
state: draft
unit: ppm
after: [anfs-k61py]
created: 2026-12-23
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
