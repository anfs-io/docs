---
type: item
id: anfs-vnej2
title: "pim: a deployment's state in R2 (anfs-tofu-state), the backend set on the target"
kind: plan
state: ready
unit_id: deploy
tags: [opening-night]
name: bubble
created_at: "2026-12-30T05:23:22+08:00"
generated: {by: claude, at: "2026-12-30T05:23:23+08:00"}
---

# pim: a deployment's state in R2 (anfs-tofu-state), the backend set on the target

## Spec

The opening-night slice of sushi (anfs-f1fr3). anfs's tofu state was to be in R2 (`anfs-tofu-state`, an S3 backend: the bucket and its R2 token are the person's one-time dashboard steps in anfs-io/infra's cloudflare/README.md). pim keeps every deployment's state local (`~/.local/state/anfs/tools/pim/<org>/<space path>/<name>/terraform.tfstate`; plan.sh: "where state lives is a policy key, later"), and its root module has no backend block. anfs's zone and website state on one Mac is lost with it, and CI (panda, kestrel) cannot plan.

1. Where a deployment's state lives, set on the target (or the space's policy, anfs-m1y4f): a backend (s3: bucket, key per deployment `<org>/<space path>/<name>`, endpoint; R2's settings: region auto, path style, the skip flags the old versions.tf had), its credentials by reference as the provider's are (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` from `op://shared/cloudflare-anfs-io/r2_*`).
2. pim writes the backend into the root module and inits with it; local stays the default.
3. Encryption (sushi's key per organisation) before the first real saved plan, or the person's call that R2's access boundary does until then.

Done when anfs/cloudflare's deployments keep their state in `anfs-tofu-state` and a second machine plans them with no change.
