---
type: item
id: anfs-6t7b
title: "A ctm plugin for the anfs ui: a tenant operator's pages"
kind: idea
state: draft
unit: deploy
after: [anfs-4wig]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T10:26:13+08:00"}
---

# A ctm plugin for the anfs ui: a tenant operator's pages

The person, 2026-12-17: "CTM plugin for ANFS UI"

## What it means today

ctm, the tenant operator (a tenant's slice of a cim site: its network leg, token, quotas and what
runs in it), is not built: it is named in cim's files and settled as a layer in
[notes/cim-eval.md](../notes/cim-eval.md); its contract with cim is
[anfs-4wig](anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md) (draft). The ui takes plugins from
packages (`meta: {ui: {plugin: <dir>}}`, core `containers/ui/README.md` "Plugins"; stack/chorus's
Items is the one there is). So: ctm's package ships a ui plugin, its pages a tenant's state (its
network, quotas, deployments) read from ctm's `--json` lists, and its actions ctm's commands.

## Depends on

- ctm's contract with cim, then ctm itself: [anfs-4wig](anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md)
- ui plugins as they are (anfs-skck, done); plugins in a shipped image: [anfs-lm04](anfs-lm04-ui-plugins-in-a-shipped-image-versions.md)

## Open questions

1. Does cim get a plugin too (a site's devices, networks, hosts), with ctm's beside it, or one
   operator plugin for both?
2. A tenant operator is often not on the site's host: is this the tailnet ui of
   [anfs-n9lr](anfs-n9lr-tailnet-ui.md), and who may act from it ([anfs-4ojg](anfs-4ojg-anfs-ui-who-may-write-from-the-tailnet.md))?
