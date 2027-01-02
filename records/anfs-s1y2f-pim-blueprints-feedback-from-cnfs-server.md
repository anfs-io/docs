---
type: item
id: anfs-s1y2f
title: "pim-blueprints feedback from cnfs/server on AWS: 11 points (data: replaced, state credentials)"
kind: task
state: draft
needs: person
unit_id: 4oxn1ouk65
name: mainsail
created_at: "2026-12-31T03:41:48+08:00"
generated: {by: claude, at: "2026-12-31T03:41:49+08:00"}
---

# pim-blueprints feedback from cnfs/server on AWS: 11 points (data: replaced, state credentials)

## Why

cnfs/technical (report fb7fb96e, 2026-12-30; the person asked for it): feedback on the pim-blueprints skill from writing cnfs/server on AWS, 11 points and what was useful, in cnfs-x33c's "Feedback for anfs" (`dsm show cnfs-x33c`). None blocks cnfs. Their first:

- 4: a plan that replaces a resource named under `data:` is saved like any other (plan.sh guards imports only); it should be refused, as `data:` is what a destroy keeps (cobbler anfs-3eotf Q3).
- 10: a target's state credentials may not share the provider's names, so an AWS target seems unable to keep state in S3 or R2 under other keys.
- 2 and 1: what `data:` keeps and drops around a server.

4, 5 and 10 were read from the code, not tried.

## What

Read all 11, reproduce 4, 5 and 10 in a temp HOME, fix each with a test (pim and the skill), and note cnfs.

## Where it stands

Landed in anfs/extensions (pim 0.3.0 e33b918, pim-blueprints 0.2.0 ecb8dab): points 1, 2, 4, 5,
6, 9, 10 and 11 fixed; 8 in the skill; 3 and 7 are the person's (Q1, Q2), and Q3 and Q4 go with
8 and 4. 4, 5 and 10 were reproduced in a temp HOME first (each new test fails on main).

**Needs the person:** Q1-Q4 (`dsm question list anfs-s1y2f`): a deployment's own disposable
(Rec: yes), the checks' runner for another source (Rec: a, `pim validate --tofu`), `pim tofu`
(Rec: no), `apply -n --include-data` (Rec: yes).

## Log

### 2026-12-31

- Landed pim 0.3.0 (e33b918) and pim-blueprints 0.2.0 (ecb8dab), point by point below; Q1-Q4 asked
  - 1 (data: and a server's disk): skill: name the data on a volume of its own, the server only when its disk is the data.
  - 2 (what is kept around it): confirmed with tofu -exclude (what it depends on kept, what depends on it or stands beside goes); skill says so; destroy's rows now say it (5).
  - 3 (disposable per deployment): the person's, Q1 (Rec: yes, `disposable: [...]` in the deployment's file).
  - 4 (a plan replacing data:): reproduced (saved on main); pim refuses a plan that would replace or destroy a data: resource (not disposable), no plan saved, naming the ways (ignore_changes, disposable, destroy --include-data). Test "data: a plan that would replace or destroy...". A way through at plan time: Q4 (Rec: yes).
  - 5 (destroy's "they hold data" for all): reproduced (2 kept said to hold data); kept rows now "holds data" or "kept: what holds data depends on it", the counts too. Test "destroy keeps what holds data and what it depends on...".
  - 6 (what must not be replaced): skill: most_recent lookups, ignore_changes; 4 refuses the rest.
  - 7 (no checks runner for another source): the person's, Q2 (Rec: a, `pim validate --tofu`); skill says to carry a bats file meanwhile.
  - 8 (tofu not on PATH): skill gives `mise x opentofu@1.13.9 -- tofu` and where the pin is; `pim tofu` is Q3 (Rec: no).
  - 9 (tofu test vs terraform test, mocks): skill: no state_key (checked: OpenTofu refuses it), mock_data / override_data / override_resource example (override_data and override_resource checked with tofu 1.13.9).
  - 10 (state credentials, an AWS target): reproduced (a state credential named as the provider's refused). The state's keys now reach tofu as PIM_STATE_<NAME>, read by the s3 backend through a profile (aws-state.config in the run folder, a credential_process: lib/anfs/tools/pim/state-credentials; no value in a file; OpenTofu refuses sensitive backend arguments and stores them in plan files, so not those). Test with a fake S3: every request signed by the state's key, never the provider's. Skill: an AWS target example, state on R2.
  - 11 (categories across sources): checked: a blueprint names its source's and those below it (anfs's), not a sibling organisation's; skill says so; test "categories: a blueprint names...".
  - pim's suite: 37 of 38; the one failure (apply -n, no credentials: the summary line) fails on main too, not this work.
