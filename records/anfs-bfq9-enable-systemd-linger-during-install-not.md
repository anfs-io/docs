---
type: item
id: anfs-bfq9
title: "Enable systemd linger during install, not by hand (polkit, then sudo -n, else print)"
kind: task
state: done
unit_id: v2w88ouq21
created_at: "2026-12-16T21:50:23+08:00"
closed_at: "2026-12-16T21:56:51+08:00"
generated: {by: claude-code, at: "2026-12-16T21:50:22+08:00"}
---

# Enable systemd linger during install, not by hand (polkit, then sudo -n, else print)

The person's request, 2026-12-16 (relayed from bp1 by Rws-sg-main): after bp1's upgrade the bus
showed `linger off`; the person doesn't want to copy a command at install. Today it's manual
(core AGENTS.md "Services": "by hand; `anfs bus status` says so"; packages/nats/README.md:56;
lib/anfs/service.sh:145).

Shape: in lib/anfs/service.sh on Linux/systemd, when a unit is enabled and `loginctl show-user
"$USER" -p Linger --value` isn't yes: try `loginctl enable-linger "$USER"` (polkit's
set-self-linger often allows it without sudo), else `sudo -n loginctl enable-linger "$USER"`, else
print the one-line command as today, never failing the install or prompting. Opt-out
`ANFS_LINGER=false` in anfs.env. Docs (AGENTS.md, nats README) and bats (bus.bats stubs loginctl).
Maybe also lets the `su -l` "no user manager" case (anfs-2y2l) recover on a retry. Test on bp1
afterwards (sudo needs a password there: the polkit path).

## Log

### 2026-12-16

- state: ready → done (claude-code)
- core@2d393ad core/anfs 0.39.0, anfsd 0.8.0: `anfs_service_linger` (lib/anfs/service.sh), run after
  a Linux unit is enabled and started: `loginctl --no-ask-password enable-linger $USER`, then
  `sudo -n` the same, else `sudo loginctl enable-linger $USER` through ppm's `user_message` (the
  install's output, not only the run log); never a prompt or a failure. `ANFS_LINGER=false`
  (anfs.env, documented) opts out. Outcome in `~/.local/state/anfs/linger`
  (`enabled|refused|optout TAB epoch TAB how-or-why`); a refusal under a minute old is not retried,
  so nats's and anfsd's hooks say it once. `anfs bus status`'s linger row: `ok`, or `off` with
  `sudo loginctl enable-linger <user>` and `(install tried <when>: loginctl: <why>; sudo -n: <why>)`,
  `(install turned it on <when> through <how>; it is off now)`, `(install has not tried: ...)`;
  soft `off` for `ANFS_LINGER=false`. Bats: packages/anfs/tests/service.bats (new, 8), bus.bats,
  nats.bats (loginctl and sudo stubbed everywhere a Linux load runs; anfsd.bats too).
- anfs-2y2l (`su -l`, no user manager): now handled in the same install, not only on retry: when
  `daemon-reload` fails, the load tries linger first and, if it turned on, waits up to 10s for the
  user manager it starts (XDG_RUNTIME_DIR=/run/user/<uid> when unset), then enables and starts.
  It helps only where `sudo -n` works (pmm guests with NOPASSWD sudo): polkit refuses `su -l`,
  which is not an active session. Otherwise it fails as before, naming `sudo loginctl enable-linger`.
- Test on bp1 (sudo needs a password there, so the polkit path), after the push:
  `anfs src update core && ppm upgrade`, then from bp1's own login (ssh, not `su -l`):
  `sudo loginctl disable-linger $USER` (to test from off), `ppm install -r core/nats`. Expect the
  install to say `linger on for <user> (loginctl): the bus runs without a login`;
  `loginctl show-user $USER -p Linger` → `Linger=yes`; `cat ~/.local/state/anfs/linger` →
  `enabled <epoch> loginctl`; `anfs bus status` → `linger ok the bus runs without a login`. If polkit
  refuses there, the install prints `linger is off ... sudo loginctl enable-linger <user> (tried:
  loginctl: ...; sudo -n: ...)`, exit 0, and `anfs bus status` shows `linger off ... (install tried
  <when>: loginctl: <why>; sudo -n: <why>)`.
- Found, not fixed (pre-existing on main): anfsd.bats 1-6 fail (it expects v0.5.0, pins.yml is
  v0.6.1); settings.bats: anfs.env lacks ANFS_LOCK_WHY, pmm.env PMM_REMOTE_PATH/PMM/RSYNC/SSH.
- 2026-12-16, **bp1: pass** (Rws-sg-main). Linger turned on **without sudo** during `ppm upgrade`
  (the anfs/anfsd hook, before core/nats's): `Linger=yes`, `/var/lib/systemd/linger/rws` created,
  `~/.local/state/anfs/linger` = `enabled … loginctl` (the polkit path: plain loginctl was
  allowed), `anfs bus status`: `linger ok`. Follow-up: it was enabled silently; print one
  "linger enabled (the bus runs without a login)" line in the install output. (anfsd's package 0.8.0 running binary v0.6.1 is the pin, as on mbp2.)
- 2026-12-16, **the silent enable fixed** (core 1e0730f anfs 0.39.1 / ppm 0.13.5, 1b2dae6 ppm
  0.13.6; not pushed). It was never the message: service.sh already said "linger on for ..."
  through user_message, but bp1's enable ran in `ppm upgrade`, whose reinstall runs cmd_install
  inside anfs_run, so its flush printed the note into the run's log; and `anfs install` runs ppm
  with `-q`, which drops every note (the refusal too). Now: the line is "linger enabled: the bus
  runs without a login (<user>, <how>)", said with ppm's new `user_notice` (a note `-q` still
  prints; the refusal too), and ppm upgrade leaves the reinstall's notes for its own flush, after
  its summary. Tests: messages.bats, service.bats, upgrade.bats (new case failed before).
