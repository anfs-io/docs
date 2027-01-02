---
type: item
id: anfs-c0gi
title: "Zero-touch joining: the tailnet, the bus, and onboarding at package install"
kind: idea
state: draft
unit_id: 4s0uotm6r0
tags: [fleet]
name: cotton
created_at: "2026-12-16T01:59:07+08:00"
generated: {by: claude-code, at: "2026-12-16T01:59:07+08:00"}
---

# Zero-touch joining: the tailnet, the bus, and onboarding at package install

## Spec

**The person's ideas, 2026-12-16** (after the first two-Mac bus over the LAN; not designed yet).

1. **A host joins the bus by itself on a tailnet.** Installing core's `bus` stack (or core/nats's
   own onboarding) sees this host is on a tailnet (`tailscale status --json`), finds the hub (a peer
   tagged for it, e.g. `tag:anfs-hub`, or the project's setting), and looks for this host's leaf
   secret under the standard name (`ANFS_NATS_LEAF_<HOST>`, already the name core/nats reads) in
   the person's vaults through vsm. Found: it asks once ("Join the bus on <hub>?") and writes
   `nats.local.env`, restarts the bus and checks the link. Not found: it says how to make it.
   Today that is the eight manual steps of anfs-l00k's live test.
2. **Onboarding offers the tailnet.** After vsm's step (accounts and vaults known), a stack/tailscale
   onboard step looks for its auth credential under a standard name (an OAuth client secret or an
   auth key, e.g. `TAILSCALE_OAUTH_CLIENT_SECRET` / `TS_AUTHKEY`: tsm's config already handles the
   kind, `tsm info` names it) and, when found, asks "Join this machine to your tailnet?" then
   `tsm join --yes`. Fits the existing contract: `onboard:` steps in package.yml, `after: [vsm]`, a
   `confirm` question, `onboard_<step>_detect`.
3. **Onboarding at package install.** Onboarding is per package already (`onboard:` steps, run by
   `anfs onboard [step...]`), but only when the person runs the walk. `ppm install <pkg>` (and
   `anfs install <stack>`) could run the steps of the packages it just installed that aren't done
   (`_detect`), at a terminal, behind `--onboard` (or by default when interactive, `--no-onboard`
   to skip; never without a terminal: then a `next: anfs onboard <steps>` line). So a person who
   skipped tailscale during onboarding gets asked when they install it later.

Together: install the tailscale package, get asked to join the tailnet (2, via 3); install
core's `bus` stack on a tailnet machine, get asked to join the bus (1, via 3). The standard secret names
need a home (a list in vsm's README or FORMAT-like spec), so other packages follow it.

Open: the hub's discovery (tag vs setting); whether the step is the `bus` stack's or
core/nats's; the default of 3 (ask or flag); keys with an expiry (tailscale auth keys) vs OAuth.

## The ui on the tailnet (the person, 2026-12-16)

Joining the tailnet should also make the host's ui reachable from the person's devices (the phone),
as one automated step, not commands the person types:
- `tailscale serve --bg <ANFS_UI_PORT>`: the ui stays on loopback, tailnet-only HTTPS with
  Tailscale's certificate. The first use on a tailnet needs Serve enabled once in the admin console
  (`tailscale serve` prints the link and waits: automation must detect that, say it, and not hang).
- the ui's `ANFS_UI_HOSTS` gets the host's MagicDNS name (`tailscale status --json` `.Self.DNSName`),
  written by the command that turns this on (a declared setting: pcm's `local.env` for ui), then
  `pcm up ui`.
- Serve's traffic reaches the ui from loopback, so the ui cannot tell the phone from this Mac: a
  tailnet browser gets full actions. Fine on a tailnet of the person's own devices; the automation
  says so, and a shared tailnet needs a login first (anfs-n9lr).
- **Automated is safer than by hand**: a person following a how-to can type `tailscale funnel`
  (the public internet) for `serve`, or bind the ui to 0.0.0.0 (the LAN). The automation only ever
  uses `serve`, never funnel, and keeps `ANFS_UI_BIND` on loopback; `anfs doctor`/the join check
  warns when a funnel or a non-loopback bind publishes the ui.
- Undo: `tailscale serve reset` (only the ui's entry) and the setting removed.
- Done by hand on mbp2 on 2026-12-16 (the first trial); the phone-wide multi-host view is anfs-n9lr.

## VMs (the person, 2026-12-16)

A VM can join too, and its ui be seen from the phone. Two ways:
- **A. The VM joins as its own device** (long-lived VMs): stack/tailscale in the guest (`TSM_AUTOJOIN`),
  an **ephemeral, tagged pre-auth key** (`tag:anfs-vm`; gone from the tailnet with the VM; from
  vsm, never typed), then the ui steps above inside it (its own `<vm>.<tailnet>.ts.net`), and the
  bus as a leaf over the tailnet. The automation of this item.
- **B. The host publishes it** (throwaway VMs): pmm forwards the guest's ui port to the host's
  loopback, the host's Serve publishes it on another HTTPS port (`tailscale serve --bg --https=8443
  <port>`). No new device, no key. Tried on mbp2 2026-12-16 (see Log).
- **A macOS VM cannot run the ui**: containers need hardware virtualization, which a Mac guest lacks
  (`pcm machine supported` is 69). Linux VMs (pmm's debian-13) only.

## Log

### 2026-12-16

The URL step, for the automation (anfs-cy0m): after `tailscale serve --bg <ANFS_UI_PORT>`, the
address is `tsm serve ls --json`'s row whose `port` is the ui's (stack/tailscale 0.4.0, a read of
the toolkit API through its `meta.rpc`). The ui shows it on System with a QR code and the Home
Screen steps, and warns when `ANFS_UI_HOSTS` lacks its host, so the join command's last step is to
print that row's `url` (and write its `host` into the ui's `local.env`), and the person scans it.
Not served, the ui points here.


Option B (the host publishes a VM's ui) tried on mbp2. It works: the VM's ui is on the tailnet at
`https://roberts-macbook-pro.beardie-kardashev.ts.net:8443/` (200 over Tailscale's certificate;
its Overview is the guest's: 2 sources, 1 container running, pmm not installed), beside the Mac's
own ui on 443, untouched.

- **The wiring.** A pmm project, `~/scratch/vm-ui/pmm.yml`: machine `vm-ui/ui` on core/debian-13
  (4 cpus, 4G, 40G; the image was `stale` and rebuilt in 56 s), `ports: ["19292:9292"]` (the
  guest's 9292 on the host's 127.0.0.1:19292), and two provision steps: `anfs: {sources: host}`
  (the toolkit from mbp2's clones) and `sh: provision/ui.sh` (the ui's `local.env`, then
  `anfs install chorus -y` as the user). In the guest, `~/.config/pcm/containers/ui/local.env` has
  `ANFS_UI_BIND=0.0.0.0` (the forward must reach it; the guest's only exposure is pmm's forward on
  the host's loopback) and `ANFS_UI_HOSTS=roberts-macbook-pro.beardie-kardashev.ts.net`. On the
  Mac: `tailscale serve --bg --https=8443 http://127.0.0.1:19292` (tailnet only). Serve was already
  enabled on the tailnet, so no admin-console step.
- **The Host check ignores the port**: the request's Host is `...ts.net:8443` and the name alone in
  `ANFS_UI_HOSTS` answers (Roda's host_authorization compares the host without its port).
- **Undo**: `tailscale serve --https=8443 off`; `pmm down ui` / `pmm remove vm-ui/ui` (in
  `~/scratch/vm-ui`). The VM is left running.
- **It took five bugs to get there** (each filed; none worked around in code):
  - anfs-njkz: pmm's push from macOS copies AppleDouble `._*` files (bsdtar), and `sources: host`
    then fails in stow. Run with `COPYFILE_DISABLE=1 pmm provision ui` after removing the copies.
  - anfs-l64j: stack/bash's `.bash_profile` gives a non-interactive login shell no PATH (Debian's
    `.profile` no longer read), so `su -l user -c 'anfs ...'` and `pmm exec m -- anfs` find no
    tool; anfs-5if9: `anfs install` then blames `stack.yml is not a map` for a missing yq. The
    step runs `bash -i -c` instead.
  - anfs-fn05: core/podman installs `dbus-user-session` under a running user manager, so rootless
    podman has no user bus and the ui's build fails (`sd-bus call: Interactive authentication
    required`) until a reboot (`pmm down`/`up`), and the pod made meanwhile must be removed.
  - anfs-p81v: `pcm up ui` says `started` (exit 0) with the build failed and no container;
    `anfs install chorus` exits 0 after `14 of 15`.
  - anfs-2y2l: the bus and anfsd's user services could not be loaded in the first (no-session)
    install, were recorded installed anyway, and a re-install skipped them: `ppm install -r
    core/nats core/anfsd`.
  - anfs-zwoc: on Linux (rootless pasta) the ui container cannot reach the bus on the guest's
    127.0.0.1 (`host.containers.internal` is not the host's loopback), so the VM's ui shows "Bus
    unreachable"; the lists and pages work. Open.
- **For the automation**: a provision step for the guest needs a real login session (pmm exec's
  ssh as the user, not `su -l` from root) for anything that touches systemd user units; option B
  needs no key and no new device, but each VM needs its own Serve port and a forward chosen free.

### 2026-12-16 — Penpot's Serve port (anfs-kc4b)

For the automation: Penpot on Sapphire is served on the tailnet at HTTPS **8444**
(`tailscale serve --bg --https=8444 http://127.0.0.1:9001`; 443 is the ui, 8443 mbp2's VM ui
above), and its `PENPOT_PUBLIC_URI` (`~/.config/pcm/containers/penpot/local.env`) must be the same
`https://<host>.<tailnet>.ts.net:8444`. A container that is served needs both written together: the
Serve entry and the URL it builds links from. Today both are by hand (the person runs the serve).
