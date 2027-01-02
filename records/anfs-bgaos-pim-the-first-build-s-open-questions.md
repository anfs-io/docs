---
type: item
id: anfs-bgaos
title: "pim: the first build's open questions (targets' shape, references, account ids, exits, resolver)"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-w6lbp]
name: tablet
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:15:01+08:00"}
---

# pim: the first build's open questions (targets' shape, references, account ids, exits, resolver)

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

From anfs-w6lbp, with Claude's leans (not decided):
1. Targets as `targets/<name>/target.yml` (the resource standard) or single files: lean the folder.
2. Cloudflare's `account_id` as the target's `inputs:`: lean yes.
3. References: explicit `{from: site.origin}` rather than any whole value: lean explicit.
4. The resolver: a wrapper that never hands pim the value, fnox's and vsm's to settle: lean the wrapper.
5. `pim plan` exits 75 when waiting or stopped before planning: lean fine.
6. The older pdm plans (anfs-nrjj, anfs-cajq, anfs-2hxg): lean dropped as superseded; cajq to revisit for VMs.
