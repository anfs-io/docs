---
type: item
id: anfs-sui8l
title: "The website's content shipped on merge, and static-site's assets from another space"
kind: plan
state: ready
unit_id: mgjj62c0y0
tags: [opening-night]
name: blossom
created_at: "2026-12-30T05:24:00+08:00"
generated: {by: claude, at: "2026-12-30T05:24:01+08:00"}
---

# The website's content shipped on merge, and static-site's assets from another space

## Spec

The opening-night slice of panda (anfs-cbi9n) and kestrel (anfs-e2d76). anfs-io/infra's `deployments/website.yml` serves anfs/marketing's website build with static-site: `assets: ../../../marketing/website/dist`, a path from infra's clone into another space's clone, which holds only on a machine with both spaces installed side by side and after `npm ci && npm run build` there. rhubarb (anfs-mu2l) wants a merge to the website's main live in minutes with no hand step; pim runs on the person's Mac only.

1. Where the site's content comes from: the release fills the place pim made (panda: `assets` out of the contract, the Worker's versions uploaded by the website's CI with a deploy-only token, wrangler's preview on a PR), or pim's static-site keeps assets and CI runs pim (kestrel: on a runner of ours). Rec (panda's): pim makes the Worker and its custom domain; the website's GitHub Actions ships the content.
2. Until then, the person's apply of the website builds the site first (the website repository's own pinned node: it has no mise.toml) and the relative path stays.
3. Unverified offline: whether the Cloudflare provider 5.x needs `zone_id` on `cloudflare_workers_custom_domain` (static-site's cloudflare implementation gives none); the first online `pim deployment apply -n` says. A custom domain at the apex also needs anfs.io's apex free of other records (the import shows them).

Done when a merge to the website's main is live on https://anfs.io with no hand step, and pim's plan of the website shows no change after it.
