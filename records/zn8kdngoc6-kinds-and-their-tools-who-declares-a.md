---
type: item
id: zn8kdngoc6
title: "Kinds and their tools: who declares a kind, which kinds a store takes, delivery across spaces"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: caddy
created_at: "2027-01-02T06:00:47+08:00"
generated: {by: claude, at: "2027-01-02T06:00:48+08:00"}
---

# Kinds and their tools: who declares a kind, which kinds a store takes, delivery across spaces

## What

The person, 2027-01-02: which tool supports which Quire type and kind, where a kind's schema
lives, how a new producer (hrm, fleet) adds its kinds, which kinds each space's store takes (ADRs
belong to technical, not marketing), and how a document made in one space reaches another (a
weekly technical summary to marketing). Commands and placement come after spigot's build
(43zj1tmiuo), which keeps Quire's schemas in the quire package for now.

## Today (read-only research, 2027-01-02)

| Type / kind | Declared by | Writer |
|---|---|---|
| item: plan, bug, idea, task, epic | wim's record kind `items` | wim (through dsm record) |
| document: unit, its feature and decision parts | wim `units` | wim |
| document: report | rsm `reports` | rsm |
| document: release | dsm's docs glob; Quire's `generated.by: vrm` | vrm (`dsm doc create`) |
| document: context | dsm's docs glob; Quire's `generated.by: cxm` | cxm |
| document: adr, standard, guide, note, roadmap, deliverable, glossary | dsm `docs` | `dsm doc` |
| document: research, review, findings, log, transcript | none (attachments) | `dsm doc create --attach`, by hand |
| notice, question (not Quire's) | dsm `register`, `questions` | `dsm notice`, `dsm ask` |

- Every schema is the quire package's; no tool ships its kinds' schema. The tool of a kind is in
  Quire's `generated.by` for report, release and context, not in the tool's package.yml (concert,
  anfs-860hm Q9, decided package.yml). dsm hard-codes six kinds' directories (`docs.sh:68-80`,
  moot after spigot) and keeps ADR and glossary logic (cream, anfs-d9ylx, kiv).
- A new producer today edits quire (its kind and fields) and registers a record kind in its
  package.yml, as rsm does. hrm and fleet write no records: hrm keeps people and seats, fleet its
  nodes as instances.
- Scoping: a store can add document kinds (`docs.types`), never restrict them: an ADR in
  marketing's store passes dsm validate. venture Q28 decided an organisation's valid values (its
  kinds, its states) are the store's; pasture Q6 a put them in `quire.yml`, built for states and
  tags only.
- Routing: the register's notices (FORMAT.md 2.12) are the one built-in channel across spaces,
  pull and a badge; rsm's `audience` is a seat in the report's own space and rsm delivers nothing;
  agm messages reach a coordinator. Nothing sends a report's entry to another space.

## Log

### 2027-01-02

- Q29 kept in view until the builds land
  - Q29 kept in view (the person, 2027-01-02: 'let everything here land and then come back to it later'). The sketch must be redone then: depends: not requires: (sage Q2 a), dsm item commands not wim's (caddy Q25, beret stage 6).
- Pocock's skills' outputs researched, for kinds from third parties (2027-01-02)
  Upstream mattpocock/skills at 558baad (v1.3.2, 17 commits since kk68's read). None of his outputs has front matter (teach's learning records' optional Status aside); what an output is comes from its path or a label. Tracker-routed skills (wayfinder, to-spec, to-tickets, triage, implement-spec, code-review) write through docs/agents/issue-tracker.md: kk68 decided (2026-12-16, option c) to give them dsm as their tracker (a tracker doc, a frontier list); not built, and now wim's. Fixed-path skills that match our kinds: domain-modeling (glossary, adr: our derived skill), research. New kinds: to-questionnaire (questionnaire), teach (learning record, lesson), loop-me (workflow), triage's .out-of-scope notes. Ephemeral or conversation only: grilling, handoff, prototype, improve-codebase-architecture's HTML (kept out of the repo). skill.yml (psm) has no kinds today (additionalProperties false); our domain-modeling's upstream names no path or commit, so drift (e.g. upstream #1642) is not seen. Recommended routes: tracker doc on wim for the tracker skills; derived wrappers for the fixed-path ones; a declared kind (and its handler) for new kinds; no generic foreign kind.
- the person's direction: skills as a source of kinds, a registry of what is installed (2027-01-02)
  The person: a skill's manifest (psm's skill.yml, beside SKILL.md; upstream: names a third party's repo for an adopted or derived skill) says which kinds the skill produces; our tools are skills too. A registry of the kinds installed (machine-wide, or per space from what is installed for it) says what is available; the space declares the kinds it uses, and its store the kinds it takes. Notes: skill.yml's `kind:` already means original/derived/adopted, so the produced kinds need another key (produces:); a third party's skill installed by npx has no skill.yml of ours, so its kinds come through an adopted or derived skill of ours; psm's record (~/.local/state/anfs/tools/psm/skills.yml) and ppm's declarations cache are where such a registry would be computed from. Waiting on the research on Pocock's skills' outputs before the questions are revised.
