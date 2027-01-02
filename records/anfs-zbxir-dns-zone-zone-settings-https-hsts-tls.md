---
type: item
id: anfs-zbxir
title: "dns-zone: zone settings (HTTPS, HSTS, TLS) and DNSSEC with its DS record"
kind: plan
state: ready
unit_id: mgjj62c0y0
tags: [opening-night]
name: donut
created_at: "2026-12-30T05:23:41+08:00"
generated: {by: claude, at: "2026-12-30T05:23:42+08:00"}
---

# dns-zone: zone settings (HTTPS, HSTS, TLS) and DNSSEC with its DS record

## Spec

Found writing anfs.io's zone as a pim deployment (aspen anfs-yctw). The dns-zone blueprint (anfs/extensions `blueprints/dns-zone`) has one input, `zone`: no zone settings and no DNSSEC. anfs's tofu config set none either (zone.tf: the zone as a data source), so the deployment carries none today, but rhubarb (anfs-mu2l) wants HSTS by the zone setting, and DNSSEC was in the old README's table.

1. The contract: optional inputs for the settings a zone commonly sets (always use HTTPS, HSTS, minimum TLS version, SSL mode), each left as the provider has it when not given.
2. DNSSEC: an input to sign the zone, and an output with the DS record to set at the registrar (beside name_servers); the registrar step the person's.
3. The cloudflare implementation (`cloudflare_zone_setting`, `cloudflare_zone_dnssec`), its tests on a mock provider (the pim-blueprints skill).

Done when anfs/technical/anfs-io can set HSTS and sign the zone by its inputs, and pim validate --strict passes on dns-zone.
