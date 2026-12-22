---
type: item
id: anfs-rdnl3
title: "Milestone: a newcomer deploys a website from the ui (docs, org pages, pim, one Deploy button)"
kind: plan
state: draft
unit: deploy
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T16:51:32+08:00"}
---

# Milestone: a newcomer deploys a website from the ui (docs, org pages, pim, one Deploy button)

The person, 2026-12-22: the cherry on top, and the first infrastructure anfs puts into the world.

## The journey

1. A newcomer opens the ui's Help: the Starlight build of core/docs, served at `/help` (anfs-9s6kb).
2. They find the guide "Deploy a static site"; its button is an action link,
   `/~/deployments/new?blueprint=anfs/static-site`, resolved to their current organisation
   (`/anfs/deployments/new?...`). In the ui's copy of the docs, an island may list the blueprints
   available, from a read-only ui endpoint (optional polish; the public docs show a static list).
3. They land in their organisation's pages (anfs-ky0g6), pim's pages given by pim's ui plugin (as
   dsm's): deployments, targets, blueprints, a new-deployment form prefilled from the link.
4. Deploy: the build, then the plan shown (what will be made: a Worker, a DNS record), then Apply,
   which applies that saved plan. Never a blind apply; the same screen an agent's deployment puts in
   the inbox later.
5. The site is live (docs.anfs.io, anfs.io), and the ui's own Help is the same copy.

**Decided:** (the person, 2026-12-22) this is the milestone the ui work points at.

## How a repository says how it ships (proposed, Claude, 2026-12-22)

The person: the ui must call one command without knowing how a project is built or shipped (npm,
Kamal, a pipeline). The deployment file in the repo says it all:
```yaml
# website repo: deployments/docs.yml
build: npm run docs:build:public        # run in the repo, its mise toolchain
blueprint: anfs/static-site
target: anfs/cloudflare
inputs: {hostname: docs.anfs.io, assets: ./docs-site/dist-public}
```
```yaml
# a Rails app: deployments/production.yml
ship: kamal                             # a shipper, not a blueprint: onto existing hosts
needs: [lgat/app-hosts]                 # the hosts a blueprint deployment provisioned
```
- `pim deploy <deployment>`: the declared build, the plan, the approval, the apply (or the
  shipper's run). The ui's Deploy, an agent's job and CI call exactly that, and know nothing else.
- A deployment ships through a blueprint (pim's OpenTofu, the default) or a shipper (Kamal first;
  an extension point, as providers were in the old model). Infrastructure and the app's release are
  two deployments wired together.
- It refines anfs-mnbg's "pim builds no artifacts": pim implements no build, but a deployment may
  declare its build command, and `pim deploy` runs it first.

## Prerequisites, in order

1. The naming cut's cutover (anfs-2l8z9).
2. Help from the Starlight build, the `~` redirect, the newcomer and admin split (anfs-9s6kb's ui).
3. The organisation-first ui (anfs-ky0g6).
4. `anfs organization new` and its form (anfs-fdmwe).
5. pim's first build (in progress), then `pim deploy` and the build step.
6. pim's ui plugin.
7. The person's Cloudflare token in the vault; credentials per target through fnox.
8. The anfs.io zone on Cloudflare.

## Open

1. The build declared in the deployment file, and `pim deploy` as the one command?
2. Shippers as pim's extension point (Kamal first)?
