---
type: item
id: anfs-kgb74
title: "The catalog as a hosted app on anfs.io, released by vrm and deployed by pdm: dogfooding both"
kind: idea
state: draft
unit_id: shqle1y94k
name: towpath
created_at: "2026-12-21T08:32:51+08:00"
generated: {by: claude-code, at: "2026-12-21T08:32:43+08:00"}
---
# The catalog as a hosted app on anfs.io, released by vrm and deployed by pdm: dogfooding both

The person, 2026-12-21, the complement to anfs-ujoh1 (a curated, rated catalog of resources for
subscribers): the catalog runs as an app on anfs.io, deployed the way cnfs's consultant portal
(consult.cnfs.io, anfs-zzmqe) will be. Both are public apps, so both need the deployment tools,
and building them dogfoods vrm (anfs-s1gc3) and pdm (the `deploy` unit).

## Shape (Claude, 2026-12-21, proposed)

- **The app:** anfs's own, so Roda with Phlex. It serves the catalog's resources (each catalog a
  source, anfs-ujoh1's layers), subscribers' sign-in (OpenID Connect, so the provider is a
  setting; authentik planned), their ratings and contributions. A subscriber's identity is an hrm
  record (anfs-ox8dn). Public-facing, so separate from the anfs ui, which stays operators-only.
- **Its release:** a vrm release resource (`releases/catalog/release.yml`): the app's repo and
  the catalogs it serves, reconciled and frozen like any release, its notes from rsm.
- **Its deployment:** a pdm deployment (`deployments/catalog/`) on a target, run from the
  release's act stage through pdm's vrm plugin (vrm slice 2, pdm's plugin slice 3).
- **What it shares with consult.cnfs.io:** a public host or platform as a pdm target, OIDC
  sign-in, a GitHub App (or equivalent) for writes to the catalog repos, so contributions land as
  reviewed pull requests with their author.

## What it needs first

1. pdm resumed: the `deploy` unit is paused (2026-12-14); its name to settle (`pdm` a placeholder,
   `pim` suggested in the roadmap) and its `deployments/` reconciled with anfs-vkaq's
   `blueprints/` (was `resources/`).
2. vrm slice 2 (the plugin contract) and the website release, which is the first deployment.
3. anfs-ujoh1's open questions: who operates the service, usage reporting, rewards, curation.

## Questions for the person

1. Where does it run: Cloudflare (as the website), an RWS host, or a small VPS? The same target
   as consult.cnfs.io?
2. Its address: catalog.anfs.io, or under anfs.io itself?
3. Resume the deploy unit (pdm) now, with the website release as its first deployment and this
   app as its second?
