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

## Plan

On the job cheese-build (extensions, infra). The direction (the coordinator's brief, 2026-12-30, after parade anfs-mrzy0): today's `op://` references through fnox as infra does, manager-agnostic in shape; the organisation's own store is sardine's (anfs-ftkl4) later. The unit's line: pim has fnox resolve exactly that target's references into the one tofu process's environment.

1. pim's resolver when `ANFS_PIM_RESOLVER` is empty (the default): fnox. The references of one plan or apply (the provider's, the state's, the sensitive inputs) in one fnox call, `fnox -c <config> export -f json <names>`: a private temporary config naming each reference and its secrets manager by the reference's scheme (`op://` is fnox's `1password` provider: one line a manager), never a value, removed after. One call, one Touch ID. The values stay as the seam keeps them (credentials.sh: exported in tofu's subshell alone, masked in its log).
2. A reference no manager in the table takes, or no fnox: not resolved, the why said (stopped before planning), as today.
3. `ANFS_PIM_RESOLVER` stays the seam for any other command (one reference, its value on stdout).
4. pim.env, README, the skill; infra's README (no step but Touch ID). Tests (pim.bats): a fake `fnox` on PATH (it checks the config: the provider's type, the references; made-up values), never the real fnox or op; every test's PATH has a fnox that refuses unless a test sets one up.
5. The wrapper (pim runs tofu under `fnox exec`, never holding a value): cheese Q1, not built.

Undo: `git revert` of the job's commits (no secret read; nothing applied).

## Log

### 2026-12-30

- Plan written: fnox as pim's default resolver (one fnox export per plan, a private config of references by scheme, op:// the 1password provider); ANFS_PIM_RESOLVER kept as the seam; tests on a fake fnox; Q1 the wrapper to the person
