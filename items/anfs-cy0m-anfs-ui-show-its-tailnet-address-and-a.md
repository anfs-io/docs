---
type: item
id: anfs-cy0m
title: "anfs-ui: show its tailnet address and a QR code to install it"
kind: plan
state: done
unit_id: toolkit-api
created_at: "2026-12-16T10:37:15+08:00"
closed_at: "2026-12-16T10:37:15+08:00"
repo_names: [kernel, extensions]
generated: {by: claude-code, at: "2026-12-16T10:20:00+08:00"}
---

# anfs-ui: show its tailnet address and a QR code to install it

## Spec

The person (2026-12-16), reinstalling anfs-ui as a phone web app: "I don't have the address handy,
and I'm thinking of how a new user would get it in an easy way." The ui says where it is on the
tailnet, with a QR code, and how to add it to the Home Screen.

- When `tailscale serve` publishes the ui's port, System (`/system#phone`, also in System's menu)
  shall show that URL as a link, a QR code, a Copy button, and the iPhone (Safari) and Android
  (Chrome) Home Screen steps; Home shall show a one-line hint, closed for good by its ×.
- The ui's URL is the Serve entry whose target's port is the one the ui is published on
  (`ANFS_UI_PORT`, else `PORT`); other entries (a VM's ui on `:8443`) are listed apart.
- It warns on funnel (the internet), a stopped tailscale, and a name missing from `ANFS_UI_HOSTS`.
- Not served: the command (`tailscale serve --bg <port>`, tailnet only), pointing at anfs-c0gi.
  No tsm: `ppm install stack/tailscale`. The ui never changes tailscale (anfs-4ojg).
- From a terminal: `tsm serve ls` (`--json`: each URL with its target's `port`).

## Log

### 2026-12-16

- **stack/tailscale 0.4.0** (stack@d670577): `tsm serve list` (`ls`) reads `tailscale serve
  status --json` and `tailscale status --json` (the node's name for a TCP forward, `online`): `url`,
  `target`, `funnel`, and in `--json` `port`, `host`, `path`, `kind`, `online`. An empty list,
  never an error, without tailscale, a daemon, or anything served. `meta.rpc: {tool: tsm, read:
  ["serve list"]}`. 3 bats tests (stubbed `tailscale`, temp HOME). yq 4.55 quirk: `.a.Proxy //
  .a.Path` inside an array changed what a later field saw; written with `if` instead.
- **core/anfs 0.35.0** (core@11f5178): meta.rpc was only for the package's own name, so
  stack/tailscale could not declare `tsm`. Now a package may also declare a tool whose
  `.local/bin/<tool>` link its ppm tracker records (one package alone owns that link; stack/x
  still cannot widen chorus). Found on the way, fixed: the cache `tool<TAB>reads<TAB>writes` was
  read with `IFS=$'\t' read`, which folds empty fields, so a tool declaring writes and no reads
  had its writes taken as reads (a write under the read grant). Read field by field now;
  rpc-declared.bats has the case.
- **core/ui 0.13.0** (core@cceec56): `Anfs::Tailnet` (`lib/anfs/tailnet.rb`, kept 60 s,
  revalidated behind the page, the hub's `tailnet` key), `Views::Phone`, `PhoneSetup`,
  `HomeScreenSteps`, `PhoneHint`, `QRCode` (rqrcode 3.2, its modules as one SVG path, black on
  white in both themes), the `copy` and `dismiss` controllers (`public/phone.js`, node tests),
  `ANFS_UI_PORT` passed into the container. Specs through a FakeAPI answering `tsm serve list`.
- **The CLI seam**: `tsm serve ls` alone plus a line in the ui's README; pcm untouched (a
  generic "where is it served" in `pcm show` would be pcm reading tailscale).
- Live on mbp2: `pcm build ui && pcm down ui && pcm up ui`; `/system` over
  `https://roberts-macbook-pro.beardie-kardashev.ts.net/` shows that address and its QR code, the
  VM's `:8443` folded under "Also served from this host". Screenshots 1440 and 390, light and
  dark (Playwright): `/private/tmp/claude-501/s/890545998482/scratchpad/ui-tailnet-shots/`.

