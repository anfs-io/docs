---
type: item
id: anfs-2a522
title: "pim: each organisation's tofu runs isolated (a container or user per organisation)"
kind: plan
state: draft
unit: deploy
after: [anfs-w6lbp]
alias: [rhythm]
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T17:14:59+08:00"}
---

# pim: each organisation's tofu runs isolated (a container or user per organisation)

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

- Review 8: one Unix user means any process can read every organisation's state and run folders; run tofu in podman or a per-organisation user with only its run folder; a state key per organisation.
