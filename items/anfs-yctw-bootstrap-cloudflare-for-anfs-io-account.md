---
type: item
id: anfs-yctw
title: "Bootstrap Cloudflare for anfs.io: account, R2 state, token, DNS under tofu"
kind: plan
state: ready
unit_id: website
created_at: "2026-12-16T08:21:47+08:00"
generated: {by: claude-code, at: "2026-12-16T08:21:47+08:00"}
needs: person
tags: [opening-night]
name: aspen
---

# Bootstrap Cloudflare for anfs.io: account, R2 state, token, DNS under tofu

## Spec

Make anfs-io/infra able to apply, then bring the zone under it (infra/cloudflare/README.md has every step):

1. **The person, once, in the dashboard**: the R2 bucket for tofu state and its R2 token; the scoped API token (never the Global API Key); the 1Password item fnox.toml names; the account id into `mise.toml` (not a secret).
2. Agent: `mise trust && mise install`; `fnox exec -- tofu -chdir=tofu init`, `plan` (the zone data source resolves).
3. Agent: the README's import recipe: the existing records into `dns.tf` (generated, reviewed), `plan` until **No changes**, `apply` (records only enter the state), `imports.tf` deleted. Zone settings likewise into `settings.tf` if any differ from defaults.
4. Every apply is the person's go until CI applies (a later item).

**Needs the person:** steps 1 and the go for the first `apply`.

Done when `fnox exec -- tofu -chdir=tofu plan` says No changes against the live zone, and a record added in `dns.tf` reaches the zone with one apply.
