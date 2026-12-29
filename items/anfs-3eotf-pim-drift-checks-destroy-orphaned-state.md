---
type: item
id: anfs-3eotf
title: "pim: drift checks, destroy, orphaned state, import"
kind: plan
state: draft
unit_id: deploy
blocked_by_ids: [anfs-w6lbp]
name: cobbler
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:14:59+08:00"}
---

# pim: drift checks, destroy, orphaned state, import

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

- Review 9: an anfsd rule runs `plan -detailed-exitcode` on a schedule, an event to the inbox; `pim destroy` in reverse order; a list of state with no deployment file; `import` blocks for what exists (the anfs.io zone).
