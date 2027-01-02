---
type: item
id: anfs-cifms
title: "pim: import what exists (the anfs.io zone and its records), never create it"
kind: plan
state: done
unit_id: mgjj62c0y0
needs: person
tags: [opening-night]
name: waxwing
created_at: "2026-12-30T05:23:13+08:00"
closed_at: "2026-12-30T10:39:14+08:00"
generated: {by: claude, at: "2026-12-30T05:23:14+08:00"}
---

# pim: import what exists (the anfs.io zone and its records), never create it

## Spec

The opening-night slice of cobbler (anfs-3eotf, its import). anfs.io exists (made in the dashboard), and so do its records; nothing of them is in any state. The dns-zone blueprint's cloudflare implementation creates a `cloudflare_zone`, so the first `pim deployment apply` of `anfs/technical/anfs-io` (anfs-io/infra) would try to make anfs.io again; pim has no import.

1. A deployment says what it adopts: an import of the implementation's resource by its provider id (the zone: its zone id; a record: `<zone_id>/<record_id>`), written by pim as an `import` block in the root module (OpenTofu 1.5+), planned as an import, applied once, then dropped.
2. A way to write today's records as dns-record deployments (`deployments/anfs-io-<name>-<type>.yml`), from the provider's list, for review: the old tofu README's recipe (`tofu plan -generate-config-out`) done as pim's own; get.anfs.io (wrangler's) and anfs.io's apex (the website deployment's custom domain) left out.
3. The first plan of each says import, never create; `No changes` after the apply.

Done when `pim deployment apply -n anfs/technical/anfs-io` plans an import of the live zone (no create) and each record deployment the same.

## Plan

On the job waxwing-build (extensions, infra). Spec 1 and 3 built; 2 (writing today's records from the provider's list) is Q1.

1. A deployment's `imports:` (deployments.sh's keys): `{<resource address in its implementation>: <provider id>}` (the zone: `cloudflare_zone.this: <zone id>`; a record: `cloudflare_dns_record.this: <zone_id>/<record_id>`; the tailnet: `tailscale_acl.this: acl`). pim writes one `import { to = module.<blueprint>.<address>, id = "<id>" }` each into the root module; an address that is not one refused, one the implementation lacks tofu validate's failure. Once applied an import is a no-op (tofu: the resource is in the state), so dropping it from the file is tidy, not needed.
2. The plan's changes, read from the saved plan (`tofu show -json`, in a pipe, never written): the row says `saved plan (N to import, N to add, N to change, N to destroy)`; a resource it imports planned for replacement (delete then create) fails the plan, its saved plan removed ("would replace <address>, which it imports"). CHANGE is `import` for a deployment with imports and no apply yet.
3. `pim deployment show`: its imports. The implementations' main.tf say each resource's import id (dns-zone, dns-record, tailnet). README, the skill.
4. infra: anfs-io.yml's `imports:` with the zone id the person fills in; README's Records and Gaps.
5. Tests (pim.bats, OpenTofu's built-in provider, no network, no account): import planned (no add), applied, planned again no change; an import that would replace refused; a bad address refused; the root module's import block.

The person's steps after it (aspen): the zone id into anfs-io.yml, then `pim deployment apply -n anfs/technical/anfs-io` (import 1, add 0) and the apply; the records and today's tailnet policy each a deployment with its imports, planned import-only, applied at the person's go.

Undo: `git revert` of the job's commits (nothing applied, no state written outside the temp HOME).

## Log

### 2026-12-30

- Built and ff-merged: extensions 8bb1bcb (pim 0.1.5: imports: as import blocks, the plan's counts, a replacement of an import refused), infra a967f1a (anfs-io imports the zone); pim.bats 26/27 (#12 on main too); Q1 (writing the records) waits on the person
- state: ready → done (claude)
- Plan written: a deployment's imports: written as import blocks; the plan's counts from the saved plan, a replacement of what it imports refused; Q1 (records from the provider's list) to the person

## Built

extensions 8bb1bcb (pim 0.1.5), infra a967f1a, ff-merged, not pushed. A deployment's `imports:` is an import block each in the root module (a no-op once in the state); the plan's row says what its saved plan does (`N to import, N to add, N to change, N to destroy`, from `tofu show -json` in a pipe, never written; record.yml's `changes:`); a plan that would replace what it imports is refused, no plan saved; deployment show lists the imports; dns-zone, dns-record and tailnet say their resources' import ids. infra's anfs-io.yml imports `cloudflare_zone.this` (its zone id to fill in). Checked offline: infra's anfs-io through pim in a temp HOME (fake wsm and fnox, the cloudflare provider from the registry): the root module's import block and R2 backend pass `tofu validate`, stopped before planning. Tests: pim.bats 26/27 (#12 fails on main too): an import planned (1 to import, 0 to add), applied, planned again with no change; a replacement refused; bad addresses refused; all on OpenTofu's built-in provider (tofu test's mock providers cannot import: OpenTofu 1.13 panics, "Importing is not supported in testing context"). anfs tool validate pim, ownership, calls clean; pim validate as on main.

How what exists is adopted (the person's steps, tier 3 each apply):

- The zone: its zone id into infra's `deployments/anfs-io.yml` (`imports:`), then `pim deployment apply -n anfs/technical/anfs-io` must say `1 to import, 0 to add`, then `pim deployment apply anfs/technical/anfs-io` at the person's go.
- Its records: one `deployments/anfs-io-<name>-<type>.yml` each with `imports: {cloudflare_dns_record.this: <zone id>/<record id>}` (Q1: how they are written), get.anfs.io and the apex left out; each plan `1 to import, 0 to add`, then applied.
- Today's tailnet policy (badger anfs-gu7u9 Q9, first): `deployments/tailnet.yml` (blueprint anfs/tailnet, the tailnet's target) with today's policy file as `policy` verbatim and `imports: {tailscale_acl.this: acl, tailscale_dns_preferences.this: dns_preferences}` (with the import, `overwrite_existing_policy` stays false); the plan must say `2 to import, 0 to add` and no change to the policy, then applied; every later change a reviewed diff.

**Needs the person:** Q1 (how today's records are written: Rec a, a pim command, its own item after the zone's first apply).
