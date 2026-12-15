---
type: item
id: anfs-c0gi
title: "Zero-touch joining: the tailnet, the bus, and onboarding at package install"
kind: idea
state: draft
unit: setup
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T01:59:07+08:00"}
---

# Zero-touch joining: the tailnet, the bus, and onboarding at package install

## Spec

**The person's ideas, 2026-12-16** (after the first two-Mac bus over the LAN; not designed yet).

1. **chorus joins the bus by itself on a tailnet.** Installing the chorus stack (or `chorus`'s own
   onboarding) sees this host is on a tailnet (`tailscale status --json`), finds the hub (a peer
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

Together: install the tailscale package, get asked to join the tailnet (2, via 3); install the
chorus stack on a tailnet machine, get asked to join the bus (1, via 3). The standard secret names
need a home (a list in vsm's README or FORMAT-like spec), so other packages follow it.

Open: the hub's discovery (tag vs setting); whether chorus's step is the chorus package's or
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
