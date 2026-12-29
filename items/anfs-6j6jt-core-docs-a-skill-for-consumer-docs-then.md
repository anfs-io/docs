---
type: item
id: anfs-6j6jt
title: "core/docs: a skill for consumer docs, then an audit that documents organisations, spaces, policy"
kind: plan
state: draft
unit_id: docs-cleanup
blocked_by_ids: [anfs-2l8z9]
tags: [opening-night]
name: grapevine
created_at: "2026-12-22T15:03:57+08:00"
generated: {by: claude-code, at: "2026-12-22T15:03:47+08:00"}
---

# core/docs: a skill for consumer docs, then an audit that documents organisations, spaces, policy

The person, 2026-12-22: after the organisations refactor (anfs-25m4x), the naming cut (anfs-2l8z9)
and the policy (anfs-m1y4f), core/docs needs pages a person can approach: how organisations,
sources, spaces and the machine fit (`machine.yml`, `organization.yml`, `space.yml`, addresses,
`resolve:`, priorities), and Security (anfs-m1y4f's page). Earlier docs written by agents were "not
what I wanted really".

**Decided:** first a skill, then the docs (the person, 2026-12-22):
1. A skill for writing core/docs pages (kernel's `skills/`, e.g. `anfs-docs`), made with the person:
   what a page is for, its voice and shape, drawn from what the person has asked before (core/docs
   is for consumers: only what is true now, the friendly voice; the document store is for developers;
   architecture, concepts, guides, reference: what goes where, core/docs's README), with a sample
   page the person reviews and evals before it is used for more.
2. Then an agent, through the skill, audits the changes and the configs (the three files, the
   commands' help, the READMEs) and writes or rewrites the pages; it lists what it would write
   first, and the person picks.

**Decided:** the Help split by reader and a Getting started tutorial are part of this (the person,
2026-12-22); how the pages are published is anfs-9s6kb's eval.

**Decided:** the skill waits for the framework (the person, 2026-12-22): once anfs-9s6kb's choice
lands (Starlight recommended), an agent proposes the skill from it (the page shape the framework
wants, the action links, the sidebar from README), and the person reviews that, rather than listing
what was wrong before piecemeal.
