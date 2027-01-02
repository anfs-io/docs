---
type: item
id: d2amfc9ca7
title: "Identity and access for roles: agent principals and their operational capabilities"
kind: idea
state: draft
unit_id: 6ee2b9sfi6
name: city
created_at: "2027-01-02T18:05:51+08:00"
generated: {by: claude, at: "2027-01-02T18:05:52+08:00"}
---

# Identity and access for roles: agent principals and their operational capabilities

## What

The person, 2027-01-02, on basin's roles (99da0b2c6m Q18): identity and access for agents as for people. A role in a space is a principal (type agent; a person's is type human), and roles differ in operational capabilities: may SSH to which hosts, deploy, push, merge, spend, read which secrets, reach which networks. Not file read/write (the harness's) but what anfs brokers.

## Where it fits (notes, not decided)

- The role is the principal: `roles.<role>` gets an `access:` key later, a list of named capabilities with their scope (`ssh: [cherry]`, `deploy: [rochester]`, `push`, `secrets: [<names>]`), enforced where anfs already brokers: anfsd's approvals (`anfsd.approvals`, `access`, `rules` in space.yml), the RPC grants (read and write methods), agm's guard, the sandbox's network policy.
- Actors today: ANFS_ACTOR (`shell:<user>`, `claude:<session>`); a role's specialist would act as `agent:<space>/<role>`.
- cnfs's partitia-iam (partitia/iam) already models accounts, human and machine principals, credentials, URNs and identity links: the business-side model to align with (a principal per role, access keys for machine principals), so anfs's shape and cnfs's meet.
- Deferred until roles exist and people are onboarded (hrm seats): design with the person then.
