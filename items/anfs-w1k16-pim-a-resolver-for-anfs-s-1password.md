---
type: item
id: anfs-w1k16
title: "pim: a resolver for anfs's 1Password references, so a plan gets past validated"
kind: task
state: ready
unit_id: deploy
tags: [opening-night]
name: cheese
created_at: "2026-12-30T05:23:32+08:00"
generated: {by: claude, at: "2026-12-30T05:23:33+08:00"}
---

# pim: a resolver for anfs's 1Password references, so a plan gets past validated

## Spec

tablet's question 4 (anfs-bgaos), now on the path of the first apply. anfs's target (anfs-io/infra `targets/cloudflare/target.yml`) names its token by reference, `op://shared/cloudflare-anfs-io/credential`, the reference fnox.toml has resolved for tofu and wrangler until now. pim's resolver (`ANFS_PIM_RESOLVER`) is empty by default, fnox's, which "cannot resolve one reference for one process yet": every `pim deployment apply -n` of anfs's stops before planning (status validated), and `pim deployment apply` is refused.

1. The resolver pim uses on the person's Mac for 1Password references: fnox resolving one reference for one process (fnox and vsm's part), or a wrapper that never hands pim the value (tablet's lean). Not `op read` set by hand in pim.env: the person's choice.
2. The same for the R2 state's two keys once pim keeps state there.

Done when `pim deployment apply -n anfs/technical/anfs-io` resolves the token (Touch ID once) and saves a plan.
