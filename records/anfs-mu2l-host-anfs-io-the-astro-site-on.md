---
type: item
id: anfs-mu2l
title: "Host anfs.io: the Astro site on Cloudflare, deployed on merge"
kind: plan
state: ready
unit_id: iqcl717dw4
blocked_by_ids: [anfs-yctw, anfs-sui8l]
created_at: "2026-12-16T08:21:49+08:00"
generated: {by: claude-code, at: "2026-12-16T08:21:49+08:00"}
needs: person
tags: [opening-night]
name: rhubarb
---

# Host anfs.io: the Astro site on Cloudflare, deployed on merge

## Spec

anfs-io/website (anfs/marketing's `website`) builds (`npm run build` to `dist/`, GitHub Actions uploads an artifact) and deploys nowhere. Host it on Cloudflare beside the zone, through pim (the person, 2026-12-30: the zone, its records and the website are pim deployments in anfs-io/infra, before the first apply):

- **Where**: the deployment `anfs/technical/website` (infra's `deployments/website.yml`): blueprint static-site, its cloudflare implementation, a Worker `anfs-io-website` with the build as its static assets and the custom domain `anfs.io` (the Worker makes that record; no record deployment owns it). `assets` is `../../../marketing/website/dist`, the website clone beside this space, built first. www.anfs.io redirects to the apex: no blueprint does it yet (hornet, anfs-8ryaj).
- **Deploy on merge**: not by pim on the person's Mac. Blossom (anfs-sui8l) settles it: Rec (panda's, anfs-cbi9n) pim makes the Worker and its domain, the website's workflow ships the content with a deploy-only token (Workers Scripts Edit on the account, nothing else) as a repository secret, a preview on each pull request (`wrangler versions upload`).
- Tool versions pinned in the website repo (`mise.toml`: node, wrangler), as infra does; Node from mise in CI too, not a second pin.
- Security headers (CSP; HSTS by the zone setting: donut, anfs-zbxir), a 404 page (static-site's `404-page`), `robots.txt`, `sitemap` (Astro's integration).

## Plan

1. After aspen (anfs-yctw) applies the zone: the website built (`npm ci && npm run build` in its clone), then `pim deployment apply -n anfs/technical/website`, reviewed, then `pim deployment apply anfs/technical/website` (the person's go).
2. Blossom: shipping on merge, as it decides; hornet: www.anfs.io.

**Needs the person:** the go for `pim deployment apply anfs/technical/website` once aspen's zone is applied; then the deploy token as the website's repository secret, as blossom decides.

Done when a merge to website's main is live on https://anfs.io within minutes, with no hand step.

## Log

### 2026-12-30

- The website is the pim deployment anfs/technical/website in anfs-io/infra (infra b40395b; the person, 2026-12-30): static-site on anfs/cloudflare, hostname anfs.io, assets the website clone's dist/ beside this space, Worker anfs-io-website. Spec and Plan rewritten for it; blocked by aspen and blossom (anfs-sui8l: content shipped on merge); www.anfs.io is hornet (anfs-8ryaj), HSTS donut (anfs-zbxir). Unverified offline: whether provider 5.x wants zone_id on the custom domain (blossom).
