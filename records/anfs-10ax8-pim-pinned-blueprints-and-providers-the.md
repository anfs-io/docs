---
type: item
id: anfs-10ax8
title: "pim: pinned blueprints and providers; the orchestrator and its Terragrunt tripwire"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-w6lbp]
name: teacup
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:14:57+08:00"}
---

# pim: pinned blueprints and providers; the orchestrator and its Terragrunt tripwire

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

- Review 5: blueprint versions pinned per deployment, provider lock files committed and carried into the root module; upgrades as reviewed changes.
- Review 6: no planning placeholders (done in the first build: waiting); generated Terragrunt units when parallel runs, mocks or ordered destroy are first needed; compare Atmos's stack YAML before freezing the deployment file.
- First-build question 7: a one-shot apply that re-plans a waiting deployment (each plan its own approval).
