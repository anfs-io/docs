---
type: item
id: anfs-s1y2f
title: "pim-blueprints feedback from cnfs/server on AWS: 11 points (data: replaced, state credentials)"
kind: task
state: draft
needs: person
unit_id: agents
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
