---
type: item
id: anfs-e2d76
title: "pim: CI calls pim for infrastructure, later, on a runner of ours in an isolated VM"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-w6lbp]
name: kestrel
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:15:01+08:00"}
---

# pim: CI calls pim for infrastructure, later, on a runner of ours in an isolated VM

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

- Review 11: Atlantis-like (plan on the PR, apply on approval), on a runner of ours in a per-organisation VM, never GitHub's hosted runners for internal infrastructure; Forgejo only if the repos leave GitHub.
