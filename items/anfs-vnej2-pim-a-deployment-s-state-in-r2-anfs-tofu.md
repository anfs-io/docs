---
type: item
id: anfs-vnej2
title: "pim: a deployment's state in R2 (anfs-tofu-state), the backend set on the target"
kind: plan
state: done
unit_id: deploy
needs: person
tags: [opening-night]
name: bubble
created_at: "2026-12-30T05:23:22+08:00"
closed_at: "2026-12-30T10:26:04+08:00"
generated: {by: claude, at: "2026-12-30T05:23:23+08:00"}
---

# pim: a deployment's state in R2 (anfs-tofu-state), the backend set on the target

## Spec

The opening-night slice of sushi (anfs-f1fr3). anfs's tofu state was to be in R2 (`anfs-tofu-state`, an S3 backend: the bucket and its R2 token are the person's one-time dashboard steps in anfs-io/infra's cloudflare/README.md). pim keeps every deployment's state local (`~/.local/state/anfs/tools/pim/<org>/<space path>/<name>/terraform.tfstate`; plan.sh: "where state lives is a policy key, later"), and its root module has no backend block. anfs's zone and website state on one Mac is lost with it, and CI (panda, kestrel) cannot plan.

1. Where a deployment's state lives, set on the target (or the space's policy, anfs-m1y4f): a backend (s3: bucket, key per deployment `<org>/<space path>/<name>`, endpoint; R2's settings: region auto, path style, the skip flags the old versions.tf had), its credentials by reference as the provider's are (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` from `op://shared/cloudflare-anfs-io/r2_*`).
2. pim writes the backend into the root module and inits with it; local stays the default.
3. Encryption (sushi's key per organisation) before the first real saved plan, or the person's call that R2's access boundary does until then.

Done when anfs/cloudflare's deployments keep their state in `anfs-tofu-state` and a second machine plans them with no change.

## Plan

On the job bubble-build (extensions, infra). Spec 1 and 2 built; 3 (encryption) is the person's (Q1).

1. A target's `state:` (catalog.sh): `backend: s3` (local, the default, when there is none), `config:` the backend's arguments (never a secret; `key` is pim's), `credentials:` `{NAME: <reference>}` as the provider's. Any other backend, or a `key`, refused with why.
2. The root module (plan.sh) gets `backend "s3" { <config>, key = "<org>/<space path>/<name>/terraform.tfstate" }`. The plan resolves the provider's and the state's references together: resolved, `tofu init -reconfigure` with the backend, validate, plan; not resolved, `tofu init -backend=false` and validate, status validated (stopped before planning), as today. A local `terraform.tfstate` in the run folder under a remote backend: failed, never migrated by pim (the move is the person's). Apply and its `tofu output` get the state's credentials too.
3. `pim target show`: Backend and State credentials (names only); `pim deployment show`: Backend (`local`, or `s3 <bucket>/<key>`); record.yml the same. README, pim's skill.
4. infra's `targets/cloudflare/target.yml`: the R2 backend (bucket `anfs-tofu-state`, the endpoint with the account id, the old versions.tf's skip flags, the two `op://shared/cloudflare-anfs-io/r2_*` references); its README's steps and Gaps.
5. Tests (pim.bats, offline): the backend block and key written; no credentials, `init -backend=false` and validated; resolved (the fake resolver), init with the backend against a closed loopback port (nothing leaves the machine), the state's names in tofu's environment (a spy); a local state under a remote backend refused; target show's names. `anfs tool validate pim`, layering, ownership, calls.

Undo: `git revert` of the job's commits in extensions and infra (nothing applied, no state moved; a run folder pim wrote is test data under the temp HOME).

## Log

### 2026-12-30

- Built and ff-merged: extensions 2fff0b7 (pim 0.1.3: target state: s3 backend, key per deployment, -backend=false until resolved, local state never moved), infra b4d7527 (R2 anfs-tofu-state); pim.bats 22/23 (#12 on main too); Q1 encryption waits on the person
- state: ready → done (claude)
- Plan written (target state: s3 backend, credentials by reference; key per deployment; init -backend=false when not resolved; local state under a remote backend refused; infra's R2 backend); Q1 encryption to the person

## Built

extensions 2fff0b7 (pim 0.1.3), infra b4d7527, ff-merged, not pushed. A target's `state:` (backend s3, config, credentials by reference) is each deployment's backend, key `<org>/<space path>/<name>/terraform.tfstate`; the plan validates with `-backend=false` and inits with the backend once the references resolve; a local state under it is refused, never moved; apply and its outputs read it with the same credentials; target show and deployment show say where state is kept. infra's `anfs/cloudflare` keeps every deployment's state in R2 `anfs-tofu-state` (the endpoint needs the account id, README step 4). Tests: pim.bats 22/23 (#12 fails on main too), the two new ones offline (a closed loopback port, a tofu spy for the environment's names); anfs tool validate pim, ownership, calls clean.

**Decided:** (the person, 2026-12-30) Q1 a: R2's access controls are the state's boundary until sushi (anfs-f1fr3) encrypts it with a key per organisation; real plans and applies need not wait. The state's backend stays configurable per target (`state:`), as built.
