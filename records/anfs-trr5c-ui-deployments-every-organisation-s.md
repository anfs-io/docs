---
type: item
id: anfs-trr5c
title: "UI deployments: every organisation's deployments across providers, with their health inline"
kind: idea
state: draft
tags: [christmas-2026]
name: plank
created_at: "2026-12-23T02:42:45+08:00"
generated: {by: claude-code, at: "2026-12-23T02:42:45+08:00"}
---

# UI deployments: every organisation's deployments across providers, with their health inline

The person's idea (2026-12-23), as Claude summarised it back:

Once RWS (cim, ctm) is up, every tenant has deployed resources: each organisation's VPC in the
cluster, droplets on DigitalOcean, sites on Cloudflare. The ui shows them:
- Deployments (under Infrastructure, beside Blueprints and Targets: anfs-0qri9): the organisation's
  deployments wherever they run: blueprint, target, state, last change.
- A deployment's page: what it is, its outputs (URLs, addresses), the resources it made.
- Its health inline: errors from GlitchTip (new and open issues, the latest), metrics from Grafana
  (request rate, p95, 5xx), alerts firing; each with a deep link to that deployment's view in
  GlitchTip or Grafana for the detail.

What makes it work: one name. pim labels what it deploys with the deployment's id (OTel
`service.name` and deployment attributes, GlitchTip's project), and the ui asks each tool by it.
CLI then ui: `pim deployment show` (or a health command) gathers it; the page shows it over RPC.

Open: which of the health is gathered by the CLI versus linked out; per-organisation GlitchTip and
Grafana (anfs-4s9vo: one instance, a slice per organisation); deployments pim did not make.
Related: anfs-2krrh (every organisation an RWS tenant), anfs-rdnl3 (pim's milestone,
/anfs/deployments/new), anfs-mszto (telemetry), anfs-aa3l4.
