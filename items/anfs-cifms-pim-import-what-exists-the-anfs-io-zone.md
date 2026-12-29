---
type: item
id: anfs-cifms
title: "pim: import what exists (the anfs.io zone and its records), never create it"
kind: plan
state: ready
unit_id: deploy
tags: [opening-night]
name: waxwing
created_at: "2026-12-30T05:23:13+08:00"
generated: {by: claude, at: "2026-12-30T05:23:14+08:00"}
---

# pim: import what exists (the anfs.io zone and its records), never create it

## Spec

The opening-night slice of cobbler (anfs-3eotf, its import). anfs.io exists (made in the dashboard), and so do its records; nothing of them is in any state. The dns-zone blueprint's cloudflare implementation creates a `cloudflare_zone`, so the first `pim deployment apply` of `anfs/technical/anfs-io` (anfs-io/infra) would try to make anfs.io again; pim has no import.

1. A deployment says what it adopts: an import of the implementation's resource by its provider id (the zone: its zone id; a record: `<zone_id>/<record_id>`), written by pim as an `import` block in the root module (OpenTofu 1.5+), planned as an import, applied once, then dropped.
2. A way to write today's records as dns-record deployments (`deployments/anfs-io-<name>-<type>.yml`), from the provider's list, for review: the old tofu README's recipe (`tofu plan -generate-config-out`) done as pim's own; get.anfs.io (wrangler's) and anfs.io's apex (the website deployment's custom domain) left out.
3. The first plan of each says import, never create; `No changes` after the apply.

Done when `pim deployment apply -n anfs/technical/anfs-io` plans an import of the live zone (no create) and each record deployment the same.
