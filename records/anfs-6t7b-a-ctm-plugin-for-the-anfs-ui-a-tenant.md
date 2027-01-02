---
type: item
id: anfs-6t7b
title: "A ctm plugin for the anfs ui: a tenant operator's pages"
kind: idea
state: dropped
unit_id: mgjj62c0y0
priority: 4
blocked_by_ids: [anfs-4wig, anfs-bb2n]
name: hiking
created_at: "2026-12-17T10:27:08+08:00"
closed_at: "2026-12-30T14:22:49+08:00"
generated: {by: claude-code, at: "2026-12-17T10:26:13+08:00"}
---

# A ctm plugin for the anfs ui: a tenant operator's pages

Proposed to be reshaped (2026-12-17): the tenant-facing console as its own app, [anfs-vg36](anfs-vg36-ctm-s-tenant-console-its-own-app-not-an.md).

The person, 2026-12-17: "CTM plugin for ANFS UI"

## What it means today

ctm, the tenant operator (a tenant's slice of a cim site: its network leg, token, quotas and what
runs in it), is not built: it is named in cim's files and settled as a layer in
[records/kwby7lxkjb-cim-eval.md](kwby7lxkjb-cim-eval.md); its contract with cim is
[anfs-4wig](anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md) (draft). The ui takes plugins from
packages (`meta: {ui: {plugin: <dir>}}`, core `containers/ui/README.md` "Plugins"; dsm's
Items is one). So: ctm's package ships a ui plugin, its pages a tenant's state (its
network, quotas, deployments) read from ctm's `--json` lists, and its actions ctm's commands.

## Depends on

- cim's plugin first (the person's order, 2026-12-17): [anfs-bb2n](anfs-bb2n-a-cim-plugin-for-the-anfs-ui-the-first.md)
- ctm's contract with cim, then ctm itself: [anfs-4wig](anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md)
- ctm itself, its commands, `meta.rpc` and the ui's identity (proposal): [anfs-8om8](anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.md)
- ui plugins as they are (anfs-skck, done); plugins in a shipped image: [anfs-lm04](anfs-lm04-ui-plugins-in-a-shipped-image-versions.md)

## Open questions

1. A tenant operator is often not on the site's host: is this the tailnet ui of
   [anfs-n9lr](anfs-n9lr-tailnet-ui.md), and who may act from it ([anfs-4ojg](anfs-4ojg-anfs-ui-who-may-write-from-the-tailnet.md))?

## Log

### 2026-12-30

- state: draft → dropped (claude): moved to rws/technical: rws-um8t (talc Q12; ctm and cim are rws's)

### 2026-12-17

**Decided:** cim gets a ui first, then ctm (the person: "CIM should be the first to get a UI."): cim's plugin is [anfs-bb2n](anfs-bb2n-a-cim-plugin-for-the-anfs-ui-the-first.md), and this item is `after:` it. That answers the old question 1 (two plugins, cim's first); ctm's reuses its patterns.

Reshaped 2026-12-17 (anfs-vg36 point 8, the person's yes): the operator's ctm pages in anfs-ui
(all tenants, quotas, drift: host-facing, like cim's anfs-bb2n); low priority. Tenants' pages are
the console's (anfs-hky9).
