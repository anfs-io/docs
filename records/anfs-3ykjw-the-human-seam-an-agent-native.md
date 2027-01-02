---
type: item
id: anfs-3ykjw
title: "The human seam: an agent-native department working with departments still at human speed"
kind: idea
state: draft
unit_id: 4oxn1ouk65
name: castle
created_at: "2026-12-21T08:30:57+08:00"
generated: {by: claude-code, at: "2026-12-21T08:30:50+08:00"}
---
# The human seam: an agent-native department working with departments still at human speed

The person, 2026-12-21, from talking with the marketing consultant (anfs-zzmqe): organisations
rarely become agent-native all at once. The seed is one department, say marketing, and it still
depends on departments running at human speed: product information from the product team, how
the technical side works for technical documents, HR to hire. The question is how anfs (or cnfs,
or both) lets the agent-native department work at its own speed with the people around it:
meeting the manual people where they are. Also a strong marketing story: anfs works with the
humans you already have.

## Evaluation (Claude, 2026-12-21)

Two ways across the seam, and a third that makes both work:

1. **Ask: requests to people, in their channel.** The consultant portal's design generalises: a
   question or a document request addressed to a person (dsm's `to: <handle>`, a document
   answer, the author on the reply), answered where the person already is: a portal page, an
   email, a chat message. The records are the same whatever the channel; each channel is an
   adapter (stack), the portal a product (cnfs). Workflow around it (reminders, escalation to the
   department's owner) is agm's or the coordinator's, never dsm's.
2. **Gather: the agents find it themselves.** If product will not answer this week, marketing's
   agents read what product already published: its docs, its tickets, the app itself through a
   login. That is access to another department's systems, so it needs that department's grant,
   an identity for the agent (hrm says agents are not people; a scoped agent identity is the
   later `agents/` type) and a record of what was read. Never scraping around a refusal.
3. **Do not block on human speed.** The agent-native department proceeds on the best available
   information, writes down each assumption as a claim to confirm, and reconciles when the answer
   comes: rsm's claim, evidence and reconcile applied to a dependency on people. A report shows
   what is still assumed and who it waits on.

**The organisation can be modelled before it is adopted.** Each human department can be a space
from day one with a person in its owner seat (hrm) and no agents: requests to it go to that person,
its weekly input to a rollup comes from a form, not from its repos. The CEO's rollup then covers
the whole organisation while only marketing is agent-native, and a department adopts by gaining a
coordinator, not by being reorganised. This is the transition path, space by space.

**Layers.** anfs: the records (requests and answers addressed to a person, authorship), the
contracts for channels and for agent identities, rsm's reconcile of assumptions. Stack: the channel
adapters (email, Slack or Teams). cnfs: the human-facing portal and the business primitives. Roteoh
(the consulting company helping organisations adopt anfs): the adoption playbook built on it.

## Questions for the person

1. Is a human department a space from day one (an owner seat, no agents), so the organisation's
   tree and its rollups exist before adoption?
2. Which channels first: the portal only, or email and chat adapters too?
3. Agents reading another department's systems (docs, tickets, a login to the app): allowed, with
   that department's grant and an agent identity? Which comes first, asking or gathering?
4. The split: anfs the mechanism, cnfs the portal, Roteoh the playbook: agreed?
5. Run the evaluation below now, or after the consultant's portal (anfs-zzmqe) is designed?

## Proposed evaluation

A project-eval: how organisations move to AI- or agent-native work department by department
(maturity models, change-management practice), tools that bridge people and automated teams today
(intake forms, Slack and email workflows, knowledge tools that ingest other teams' documents),
and how agents getting access to another team's systems is governed (service accounts,
computer-use agents, audit). Against this item's three ways across the seam.
