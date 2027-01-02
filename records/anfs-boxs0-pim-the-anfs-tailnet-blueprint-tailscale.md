---
type: item
id: anfs-boxs0
title: "pim: the anfs/tailnet blueprint (Tailscale's policy, DNS, device tags)"
kind: task
state: done
unit_id: mgjj62c0y0
tags: [fleet, security]
name: jar
created_at: "2026-12-30T04:31:04+08:00"
closed_at: "2026-12-30T04:42:07+08:00"
generated: {by: claude, at: "2026-12-30T04:31:04+08:00"}
---

# pim: the anfs/tailnet blueprint (Tailscale's policy, DNS, device tags)

## Goal

pim's `anfs/tailnet` blueprint in anfs/extensions: a tailnet's policy, its DNS and its devices' tags as one OpenTofu deployment, so a fleet's tailnet is planned and applied by pim like any other infrastructure (the person, 2026-12-30: fleet's infrastructure work through pim, started now).

## Why

The fleet design (badger, anfs-gu7u9; oboe, anfs-mh1cm): the fleet's facts (nodes, services, fleet devices, the tailnet's values) are instances, in an operations space's repository. fleet renders a tailnet deployment's values from them; pim plans and applies it; the person applies. Today the tailnet's policy is edited by hand in Tailscale's admin console: nothing records it, nothing derives it. This blueprint is the seam: what pim takes (the contract), whatever writes the values (fleet, later; a person's deployment now).

## The contract (blueprints/tailnet/blueprint.yml)

Tailscale's official provider, `tailscale/tailscale` (OpenTofu registry), implementation folder `tailscale/`.

Inputs:

- `policy` (required): the tailnet policy file, HuJSON or JSON text (`tailscale_acl`'s `acl`). fleet renders it; a person may write it.
- `magic_dns` (optional, default true): MagicDNS on or off (`tailscale_dns_preferences`).
- `nameservers` (optional, default none): the global nameservers, IPv4 or IPv6 (`tailscale_dns_nameservers`).
- `device_tags` (optional, default none): a map of device id (a node id, `n...`) to its tags (`tailscale_device_tags`, one per device).

Outputs: `magic_dns`, `nameservers`, `device_tags` (as applied).

The implementation's extras: `overwrite_existing_policy` (default false: a tailnet whose policy is not the default needs an import or this, once), `reset_policy_on_destroy` (default false: destroying the deployment leaves the policy as it is).

The target's shape: `provider: tailscale`, `config: {tailnet: <the tailnet's id>}`, `credentials:` a reference only (`TAILSCALE_OAUTH_CLIENT_ID` and `TAILSCALE_OAUTH_CLIENT_SECRET`, an OAuth client with the policy file, DNS and devices scopes; or `TAILSCALE_API_KEY`), never a value.

Left out on purpose:

- Auth keys (`tailscale_tailnet_key`): the key is a secret in the state; its own later step, with encrypted state (sushi, anfs-f1fr3).
- Device authorization (`tailscale_device_authorization`): a join's step, fleet's.
- Tailnet settings (`tailscale_tailnet_settings`): a tailnet-wide change no fleet fact derives yet.

## Tests

`pim validate anfs/tailnet` (static, no network); a `tofu test` suite with a mock provider in the implementation's `tests/` (porthole, anfs-sq1fu), run once the provider is in pim's plugin cache (fetching it is the person's step); pim.bats's own (the target's shape, the blueprint listed and validated). Never against a real tailnet; no credential read.

## Built

On the job jar-blueprint (extensions 002742e, 83f48dc): `blueprints/tailnet/` (the contract, `tailscale/main.tf`, `tailscale/tests/tailnet.tftest.hcl`), the category `network`, the target fixture `lgat/tailscale`, pim.bats (list, validate, target show; the registry test also runs each implementation's `tests/` suite), the skill and README.

Passed: `pim validate --strict` on it (static); pim.bats offline 18 of 21 (the three that reach the OpenTofu registry fail offline on main too). Not run: `tofu validate` and `tofu test`: the tailscale provider is not in any cache here, and fetching it is the person's step.

The person's go (2026-12-30): the providers fetched and the registry test run. tofu test found two things the provider rejects, fixed with their tests (83f48dc): `tailscale_dns_nameservers` takes one nameserver at least, so it is made only when a deployment gives some (none: the tailnet's left as they are); `device_tags`'s output a map. Merged ff-only into extensions main at 83f48dc; not pushed.

## Log

### 2026-12-30

- state: draft → done (claude)
- Registry test passed (init and validate of all 5 implementations, the tailnet suite 4/4 on the mock provider) after 83f48dc's fixes; pim.bats whole 20/21 (12 fails on main too); merged ff-only into extensions main at 83f48dc, not pushed.
- Built on jar-blueprint (extensions 002742e): pim validate --strict ok, pim.bats offline 18/21 (the 3 registry tests fail offline on main too); tofu validate and tofu test wait on the provider's fetch (the person's).
