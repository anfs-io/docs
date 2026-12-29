---
type: item
id: anfs-mu2l
title: "Host anfs.io: the Astro site on Cloudflare, deployed on merge"
kind: plan
state: ready
unit_id: website
blocked_by_ids: [anfs-yctw]
created_at: "2026-12-16T08:21:49+08:00"
generated: {by: claude-code, at: "2026-12-16T08:21:49+08:00"}
needs: person
tags: [opening-night]
name: rhubarb
---

# Host anfs.io: the Astro site on Cloudflare, deployed on merge

## Spec

anfs-io/website builds (`npm run build` to `dist/`, GitHub Actions uploads an artifact) and deploys nowhere. Host it on Cloudflare beside the zone:

- **Where**: Workers static assets (wrangler, `assets.directory = dist`), the project in infra (`cloudflare/workers/site/` or in the website repo, recommended: the website repo, so a content change is one repo) with custom domains `anfs.io` and `www.anfs.io` (www redirects to the apex). wrangler owns those records, as for get.anfs.io; tofu's import leaves them out.
- **Deploy on merge**: the website's workflow runs `wrangler deploy` on main with a deploy-only token as a repository secret (Workers Scripts Edit on the account, nothing else); pull requests get a preview (`wrangler versions upload`) linked in the PR.
- Tool versions pinned in the repo (`mise.toml`: node, wrangler), as infra does; Node from mise in CI too, not a second pin.
- Security headers (CSP, HSTS via the zone setting), a 404 page, `robots.txt`, `sitemap` (Astro's integration).

**Needs the person:** the deploy token as a repository secret (or the go for an agent to make it through the dashboard steps in the README).

Done when a merge to website's main is live on https://anfs.io within minutes, with no hand step.
