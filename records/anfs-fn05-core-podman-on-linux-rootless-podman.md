---
type: item
id: anfs-fn05
title: "core/podman on Linux: rootless podman fails until relogin (no user dbus)"
kind: bug
state: done
unit_id: 2fsc6hvq0z
created_at: "2026-12-16T05:39:29+08:00"
closed_at: "2026-12-16T07:37:59+08:00"
generated: {by: claude-code, at: "2026-12-16T05:32:28+08:00"}
---

# core/podman on Linux: rootless podman fails until relogin (no user dbus)

## Spec

Found 2026-12-16 trying anfs-c0gi's option B (a fresh core/debian-13 machine; the toolkit by pmm's
`anfs` provisioner, then `anfs install chorus -y`).

core/podman declares `dbus-user-session` (debian), and apt installs it while the user's systemd
manager is already running (in the trial: `user@1000` up at 21:29:10, the package at 21:29:33).
That manager never gets `dbus.socket`, so there is no `/run/user/<uid>/bus`, and every rootless
podman call warns "The cgroupv2 manager is set to systemd but there is no systemd user session
available" and falls back; a build's `RUN` then fails:

```
error running container: ... crun creating container ...: sd-bus call: Interactive authentication required.: Permission denied
```

So the chorus stack's `core/ui` failed (`pcm up ui` builds anfs-ui:dev), and nothing works until
the person logs out of every session (lingering keeps the manager: a reboot, really) or runs
`systemctl --user start dbus.socket`.

Fix: core/podman's Linux install (or post_install), after the packages: when the user manager is
running and `dbus.socket` is not active, `systemctl --user start dbus.socket` (and say so); a
`podman info` check that the cgroup manager is systemd. `anfs doctor` could check the same.

After a reboot (the bus there), what the fallback made stays broken: the pod `pod_ui` made under
cgroupfs (`CgroupParent: /libpod_parent`) fails every later `pcm up ui` with `pod ... cgroup is
not set: internal libpod error`, until `podman pod rm pod_ui`. pcm could recognise and remake it.

## Log

### 2026-12-16

- state: draft → done (claude-code): core a3c60fe; seen on a fresh core/debian-13 guest: dbus-user-session installed 23:36:08 under a manager up since 23:34:12, dbus.socket started 23:36:27 by core/podman's hook, podman info says systemd, pcm up ui built and runs
- (claude-code) Fixed in core a3c60fe, merged: core/podman 0.2.0's Linux hook, when a user manager
  runs and dbus.socket is not active, reloads the manager's units, starts the socket, runs `podman
  system migrate` and checks `podman info`'s cgroup manager is systemd (said; else the install
  fails saying what to do); pcm up removes a pod none of whose containers is left before compose
  makes it again. Tested with stubs (packages/podman/tests/podman.bats, pcm's up.bats). **Left:**
  the end-to-end check on a fresh core/debian-13 guest (`pcm up ui` builds; `podman info` says
  systemd) did not get that far: the host's disk filled and qemu paused the guest (anfs-f73n).
