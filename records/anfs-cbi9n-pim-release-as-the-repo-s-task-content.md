---
type: item
id: anfs-cbi9n
title: "pim: release as the repo's task, content by CI, assets out of the static-site contract"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-w6lbp]
name: panda
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:14:56+08:00"}
---

# pim: release as the repo's task, content by CI, assets out of the static-site contract

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

- Review 1: drop `build:` and `ship:`; a deployment may name `release:` (the repo's `mise run release`), run after apply with outputs and credentials.
- Review 2: anfs's sites ship content with GitHub Actions on merge (extend `build.yml`), calling that task; pim provisions zone, Worker, DNS.
- Review 3 and first-build question 2: `assets` out of the contract (DigitalOcean App Platform builds from git); the blueprint makes the place, the release fills it (wrangler versions: preview and rollback).
- The person's point: internal infrastructure (the lab, the tailnet) is never applied from GitHub's runners.
