---
type: item
id: anfs-sq1fu
title: "pim: contract tests for blueprints (tofu test, mock providers, a suite per contract)"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-w6lbp]
name: porthole
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:15:00+08:00"}
---

# pim: contract tests for blueprints (tofu test, mock providers, a suite per contract)

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

- Review 10: beside `pim blueprint check`: `tofu test` with mock providers per implementation, one suite per contract run against every implementation, tflint or trivy, a scheduled apply and destroy on a sandbox target.
