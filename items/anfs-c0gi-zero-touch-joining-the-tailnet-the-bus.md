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
