---
type: item
id: anfs-wliw
title: "One bus, after remote-agents/03"
kind: task
state: draft
unit_id: remote-agents
needs: person
tags: [fleet]
name: junction
created_at: "2026-12-15T19:32:15+08:00"
---

# One bus, after remote-agents/03

**One bus, after remote-agents/03** (2026-12-15; `anfs-l00k-one-bus.log.md`):
- **Needs the person:** release runtime v0.5.0, then pin it. Tag and release runtime; then
  core/anfsd's `pins.yml` gets its four sums (`packages/anfsd/tests/pins --print`) and a version
  bump. Until then core pins v0.4.0, which has no host extension, sourcing or foreign guard, so
  the live test needs `ANFSD_BIN`.
- **Needs the person:** this Mac's runtime clone is behind. It does not have agents/04a, 06b or
  06c (anfsd's notify, the inbox, the lander: 470ec5a and dc510d3 are not here), although core's
  anfsd.env and `anfs bus status` already use them. Those commits are probably unpushed on the
  other Mac. Push them, then rebase runtime's main (with the one-bus commits) onto them before
  the v0.5.0 tag.
  - anfsd's 06c notifier then needs the same foreign-host guard as dispatch and the sink
    (`Event.Foreign(cfg.Host)`), or a hub notifies of a leaf's events twice: once through
    `chorus-notify` and once through anfsd.
- The leaf's `deny_imports`/`deny_exports: ["anfs.>"]` are defensive only: the embedded test
  passed without them. nats-server takes no per-user `permissions` on a leafnode user, so a
  leaf's credentials give it the hub's account. A separate account per leaf, with exports of
  `$JS.<domain>.API`, would narrow that; revisit with a third host or a host not the person's.
- `chorus notify` on a leaf reads the hub's stream through the hub. While the hub is down there
  are no notifications, not even of the leaf's own events: they come when the hub is back.
  Falling back to the leaf's own `ANFS` would need a second consumer and a dedup across the two.
- The two-server test lives only in the session's scratchpad (`two-hosts.sh`): it spans core,
  stack and runtime, and no repo's test runner holds all three. A home for it, for example
  anfs-dev's e2e scripts, would let it run before a release.
- Linux: notify-send and the systemd units are written and unit-tested, not run on a Linux host
  (the VM phase).
- Found while testing (not this plan's): core's `packages/anfsd/tests/inbox.bats` test 9 ("the
  toolkit API: ... refused under --grant read") fails on main 86e17ae, before this change too.
  `ppm/tests/exit-trap.bats` 1 times out under a full parallel run and passes alone.
