---
type: item
id: anfs-f1fr3
title: "pim: encrypted remote state, a key per organisation (before the first real saved plan)"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-w6lbp]
tags: [security]
name: sushi
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:14:57+08:00"}
---

# pim: encrypted remote state, a key per organisation (before the first real saved plan)

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

- Review 4: the NAS's S3 (anfs-en8v), OpenTofu native encryption of state and plans with an OpenBao key per organisation (anfs-2ee4), OpenTofu 1.11+, ephemeral resources and write-only attributes for secrets. Local state only for a sandbox target.
- Where state lives becomes a policy key later (anfs-m1y4f).
