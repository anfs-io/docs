---
type: item
id: anfs-zu0n9
title: "Policy enforced in each harness: anfsd applies the merged policy per harness"
kind: plan
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-m1y4f]
tags: [security, opening-night]
name: terrier
created_at: "2026-12-22T18:44:54+08:00"
generated: {by: claude-code, at: "2026-12-22T18:44:45+08:00"}
---

# Policy enforced in each harness: anfsd applies the merged policy per harness

Split from anfs-m1y4f (the person, 2026-12-22): the kernel side (the file, its schema, the merge
of four layers, `anfs policy show|check`, the tests, the kernel default) is anfs-m1y4f; enforcing
it in each harness is this item, after the end-to-end work and with the security review
(anfs-ca45b).
- anfsd applies the merged policy to each harness through the harness's own mechanism
  (permission settings, sandbox profiles, hooks); the kernel names no harness: extensions adapt.
- What each harness can and cannot enforce, said on the Security page.
- The coded `Denied` list retired once every harness reads the policy.
