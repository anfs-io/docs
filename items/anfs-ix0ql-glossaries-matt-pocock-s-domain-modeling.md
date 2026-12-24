---
type: item
id: anfs-ix0ql
title: "Glossaries: Matt Pocock's domain-modeling skill, for anfs's terms and each organisation's"
kind: idea
state: draft
needs: person
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T04:54:58+08:00"}
---

# Glossaries: Matt Pocock's domain-modeling skill, for anfs's terms and each organisation's


## Spec

The person, 2026-12-23: one of Matt Pocock's skills is about coming up with definitions, a
glossary and nomenclature for a domain (perhaps "ubiquitous language", from domain-driven design):
find which, what it does and how, its licence, how it relates to `grill-with-docs` (installed in
this space) and Wayfinder ([anfs-kk68](anfs-kk68-wayfinder-matt-pocock-s-skills-and.md)); compare
how anfs establishes its own nomenclature; then (1) how anfs could refine its own with it, and (2)
how to offer it to organisations as a skill so each defines its own taxonomy. Focus: lift,
incorporate. Read-only; nothing installed. The research, the skill's prompts and our side in
detail: [the attachment](anfs-ix0ql-glossaries-matt-pocock-s-domain-modeling.research.md).

## Plan

### Verdict

The skill is `domain-modeling` (MIT, 74 lines plus two format files). It was `ubiquitous-language`
until 1.2.0 and wrote `CONTEXT.md` until 1.3.0; it now keeps a `GLOSSARY.md` updated the moment a
term is settled: one canonical word per concept, one or two sentences of what it is, the rejected
synonyms under `_Avoid_`, nothing about implementation. It challenges a word used against the
glossary, sharpens vague ones, tests boundaries with invented scenarios and checks the code. It
does not interview: `grilling` does, and `grill-with-docs` is the two together. Our install is
broken: this space declares `grill-with-docs` alone, so its "call grilling and domain-modeling"
finds neither (lgat/spikes has the same gap, anfs-kk68). anfs has no glossary file, but it has
much decided vocabulary, and already by audience: consumers read kernel's `docs/` (the catalog's
words, organisations and sources, the communication words, the ui's Help), developers read the docs
store (the catalog unit's D2, CHORUS.md's words, FORMAT's types), agents read both (anfs-6uzof).
What is missing is one place per audience to find a term, a rule that keeps it current, and a
check. Lift the skill's idea, format and moves into our own skill over dsm; adopt `grilling` as
is. (Revised 2026-12-23 after the person pointed at the terminology the first pass missed.)

### What exists (detail in the attachment, 4)

| Terms | Where | Audience | Current |
|---|---|---|---|
| source, catalog, resource, kind, the kinds (blueprint among them) | catalog unit D2; anfs-l2q6l; kernel `docs/concepts/` | developers; consumers | yes, 2026-12-22 |
| organisation, default source, `<org>/<label>` | kernel `docs/concepts/sources-and-the-catalog.md` | consumers | yes |
| Help (was the Resource hub) | anfs-l2q6l, kernel 05931e2 | consumers (the ui) | yes, 2026-12-22 |
| callback, event log, bus, toolkit API, signals, hooks, and their verbs | kernel `docs/architecture/communication.md` (anfs-2l8z9) | consumers | yes, 2026-12-22 |
| chorus, section, voice, section leader, lead, crew | CHORUS.md "The words" (anfs-yrz1) | developers | 2026-12-18, partly planned |
| consumer, developer, the docs' layout | anfs-6uzof, kernel `AGENTS.md`, the store's README | both | yes, 2026-12-23 |
| space, actor, role, scope, spool, tenant, run, job | AGENT-NATIVE-OVERVIEW.md | developers | no, 2026-10-24 |
| old names; dsm's types, item, unit, store | notes/old-names.md; dsm FORMAT 2.9.1 | developers | yes |
| federation, target | anfs-tbur1, anfs-0qri9 | developers | open |

Collisions a glossary would show: "job" (an `anfs work` workspace in OVERVIEW, one streaming call
in communication.md), "consumer" (an audience, a NATS consumer, a pcm bind consumer), "target"
(anfs-0qri9 and pim). Drift: "organisation" 557 and "organization" 210 in the store, "sub-space"
18 and "subspace" 17. Not yet defined: sub-space, harness, agent, deployment.

### The table

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Glossary file and format | `GLOSSARY.md`, `_Avoid_`, 1-2 sentences, domain terms only | ten tables and pages, by audience, none an index | medium | lift | the format is right; ours gets an audience, a dsm type and anchors |
| Inline updates, challenge, sharpen, scenarios, check code | `domain-modeling`'s prompt | terms settled in items and unit decisions (catalog D2, anfs-l2q6l, anfs-2l8z9, anfs-yrz1) | small | lift | we do the deciding already; the skill adds the habit and the check |
| Audiences | one: the team (and the agent) | consumers, developers, agents (anfs-6uzof) | they lack it | ours | a consumer's word and a developer's history belong in different files |
| Multi-context map | `GLOSSARY-MAP.md` | organisation, space, subspace (anfs-3cypa); cross-store refs (FORMAT 2.11) | small | lift | dsm knows the stores: the layering is derived, no map file |
| ADRs | `docs/adr/NNNN`, three-gate bar | `adr/<prefix>-NNN` MADR 4, unit `D<n>` | none | lift the bar only | ours is richer |
| The interview | `grilling` | numbered questions with a recommendation (project-eval, dsm questions) | small | adopt | writes nothing, MIT, our shape |
| `grill-with-docs` | grilling + domain-modeling | installed alone in space.yml | broken | fix | it cannot work without its two siblings |
| Readers via `docs/agents/domain.md` | use glossary terms, never an avoided one | AGENTS.md says where docs go, not which words | medium | lift | one line in AGENTS.md and the brief |
| Lint | none; bloat is the known failure | `dsm lint`; the ui's `help_contents_test.rb` for Help | n/a | ours | shape and vocabulary rules keep it short and used |

### Ideas to lift

1. The format: one word per concept, what it is in one or two sentences, `Avoid:` synonyms,
   only the organisation's own terms; ours adds the audience.
2. Inline, the moment a term settles, in the commit of the item that settled it (`Dsm-Item:`),
   so `git log` of the glossary is the history of the language.
3. The four moves (challenge, sharpen, scenarios, check the code), plus one they lack: check the
   store's items and unit decisions, so a settled term is not reopened (their #717).
4. "Glossary and nothing else": definitions only; the why stays in the item or decision.
5. "An unreviewed, agent-authored glossary is worse than none": an agent proposes, the person
   settles.
6. The three-gate bar for ADRs, in the dsm skill's advice on `dsm new doc --type adr`.

### Our distinct ground, and where we are behind

Ours: audiences decided and enforced (consumer docs current with the code, developer docs with the
history); vocabulary decided by the person as unit decisions with a rename carried through every
repo (anfs-l2q6l); a store whose items, decisions and trailers each term can cite; organisations
and subspaces as real scopes. Behind: no index per audience, no type, no rule, a stale table in
OVERVIEW, the collisions and drift above.

### Risks

Bloat (upstream's most-reported failure): two sentences a term, linted. Agent authorship:
proposals only. Staleness: the consumer glossary is under kernel's rule that a change updates
`docs/` in the same commit; the developer one is tied to items by trailer. Two files drifting apart:
a term lives in one of them only. A fork of a fast-moving skill: ours copies only the idea (MIT,
attribution).

**Needs the person:** answer each; "yes to all" takes every recommendation.

1. The broken install: `grill-with-docs` is declared without `grilling` and `domain-modeling`.
   (a) add `grilling` now, interview only; (b) add both upstream siblings (they write `GLOSSARY.md`
   and `docs/adr/` in whatever repo they run in, outside dsm); (c) remove `grill-with-docs`.
   Recommendation: (a), and `/grilling` used directly; revisit once 5 exists.
2. Three audiences: a glossary serves the consumer (the end user of anfs, in the docs and the ui),
   the developer, and agents, who work as both and read both. (a) one glossary, an audience on each
   term, the consumers' part generated into kernel's docs; (b) one per audience: consumers' terms
   in kernel `docs/`, developers' in the docs store, agents pointed at both, no third file.
   Recommendation: (b): consumer docs allow no history and no item ids, the developer glossary needs
   both (where a term was decided, its old names), and (b) is the split anfs-6uzof made.
3. The consumers' glossary: kernel `docs/concepts/glossary.md`, listed in `docs/README.md` so Help
   shows it, in the consumer voice: each term what it is for a person with a goal, one or two
   sentences, an `Avoid:` line, linking the concept page that explains it (sources-and-the-catalog,
   communication, the guides). Every word a consumer meets in the docs, the commands' help or the
   ui: organisation, space, subspace, source, resource, kind, blueprint, target, deployment,
   harness, agent, chorus, the docs store, item, unit, Help. Kept current by kernel AGENTS.md's
   rule (a change that renames updates it in the same commit). Recommendation: yes.
4. The developers' glossary: `GLOSSARY.md` at the docs store's root, a new dsm document type
   `glossary` (kernel's FORMAT, one per store): only developers' terms (FORMAT's, chorus's sections
   and voices, internals), each `### <term>` with one or two sentences, `Avoid:` and old names,
   and the decision that settled it (`units/catalog.md#d2`, an item); a consumer term is linked to
   kernel's glossary, never defined twice. Seeded from OVERVIEW's table (replaced by a link),
   CHORUS.md's words, old-names.md and the catalog's D2; CHORUS.md and communication.md stay the
   long forms. Recommendation: yes.
5. Checked: `dsm lint` gains [glossary] (the shape: unique terms, at most two sentences, an avoided
   word never itself a term, each source resolves, no term in both glossaries) and [vocabulary] (a
   warning when an open item, a unit, a standard, a guide or a page of a source the store counts,
   kernel's `docs/` among them, uses an avoided word outside code spans, links and quotes; done
   items are history, as [retired] treats them); `dsm glossary [term]` reads both; a ui page
   after the command. Recommendation: yes.
6. Offering it to organisations: (a) adopt upstream `domain-modeling` as is; (b) wrap it with a
   `docs/agents/domain.md`; (c) our own skill on its idea, in anfs/extensions beside project-eval,
   crediting it: the moves of idea 3, asking for each term which audience it is for, writing the
   right glossary through dsm, decisions through dsm, the interview through `grilling`.
   Recommendation: (c); (a) and (b) leave its hard-coded paths in charge and know one audience.
7. Its name: (a) `glossary`; (b) `domain-modeling`, a drop-in, so upstream `grill-with-docs`,
   `wayfinder` and `triage`, which call it by that name, use ours (anfs-kk68's option (c) then
   writes into the store). Recommendation: (b), its description saying it is anfs's.
8. Where an organisation's glossaries live, the same split: its consumers' (the people who use
   what it makes: LGAT's users, RWS's tenants) in the user docs of its product's source; its
   developers' in its docs store's root `GLOSSARY.md`; a subspace's store only the terms that
   differ, read on top of its organisation's (anfs-3cypa's layering, FORMAT 2.11). An organisation
   with no user docs yet keeps one glossary in its store, terms marked consumer, moved out later.
   Recommendation: yes.
9. The space context file of anfs-3cypa: kept apart. The context says what the organisation or
   space does, and the reports refresh it; the glossaries are its words, settled by people. The
   context links them; the reports may propose terms as questions, never write them.
   Recommendation: yes.
10. Installing it: `space.yml`'s `skills:` (`anfs/domain-modeling`, like `anfs/anfs-tool`) in this
    space first, then offered at onboarding (anfs-5993) as a first session that seeds an
    organisation's glossaries; the space's AGENTS.md and the chorus brief gain one line: use the
    glossaries' terms. Recommendation: yes.
11. The first session for anfs: a grilling over the collisions and drift (job, consumer, target;
    organisation or organization in prose, sub-space or subspace) and the undefined terms
    (sub-space, harness, agent, deployment), file and key names (`organization.yml`) left to a
    rename item of their own. Recommendation: yes, after 3 and 4.

### Follow-ups proposed (not filed)

- task, unit docs-cleanup: kernel's `docs/concepts/glossary.md` for consumers (3).
- plan, unit docs-cleanup: dsm's `glossary` type, `dsm glossary`, [glossary] and [vocabulary]; seed
  the store's `GLOSSARY.md`, retire OVERVIEW's table (4, 5).
- plan, unit harnesses: the anfs `domain-modeling` skill in anfs/extensions (6, 7, 10).
- task: `grilling` in space.yml's `skills:` (1).

### Follow

For anfs-pu32: "follow mattpocock/skills domain-modeling: the glossary format and its readers
(GLOSSARY-FORMAT.md, setup's domain.md); #717, a term checked against the tracker".

### Sources

Read 2026-12-23:
- [mattpocock/skills](https://github.com/mattpocock/skills) at `6634aff`: `LICENSE` (MIT),
  `README.md`, `CHANGELOG.md`, `GLOSSARY.md`, `.out-of-scope/harness-name-collisions.md`
- [domain-modeling](https://github.com/mattpocock/skills/tree/main/skills/engineering/domain-modeling):
  `SKILL.md`, `GLOSSARY-FORMAT.md`, `ADR-FORMAT.md`; its page
  [docs/engineering/domain-modeling.md](https://github.com/mattpocock/skills/blob/main/docs/engineering/domain-modeling.md)
- [grill-with-docs](https://github.com/mattpocock/skills/blob/main/skills/engineering/grill-with-docs/SKILL.md)
  and [its page](https://github.com/mattpocock/skills/blob/main/docs/engineering/grill-with-docs.md);
  [grilling](https://github.com/mattpocock/skills/blob/main/skills/productivity/grilling/SKILL.md);
  [wayfinder](https://github.com/mattpocock/skills/blob/main/skills/engineering/wayfinder/SKILL.md);
  [setup's domain.md](https://github.com/mattpocock/skills/blob/main/skills/engineering/setup-matt-pocock-skills/domain.md)
- Issues [#557](https://github.com/mattpocock/skills/issues/557) (closed),
  [#717](https://github.com/mattpocock/skills/issues/717) (open); the repo's API (stars, commits,
  contributors, releases)
- Ours: `space.yml` (anfs-io/.anfs), `skills-lock.json`, AGENT-NATIVE-OVERVIEW.md, notes/old-names.md,
  CHORUS.md, units/catalog.md (D1, D2), the store's README.md; kernel `AGENTS.md` (Documentation),
  `docs/README.md`, `docs/architecture/communication.md`, `docs/concepts/sources-and-the-catalog.md`,
  `docs/concepts/resources.md`, commit 05931e2; extensions' `AGENTS.md` and the ux-design skill's
  `references/principles.md`; dsm FORMAT 2.5 (2.9, 3, 4); anfs-kk68, anfs-3cypa, anfs-6uzof,
  anfs-l2q6l, anfs-2l8z9, anfs-yrz1, anfs-0qri9, anfs-v19zc

**Decided:** (the person, 2026-12-23) the revised recommendation, all five points: one glossary per audience (consumers in kernel docs/concepts/glossary.md, shown in Help; developers in a GLOSSARY.md, a new dsm type), dsm lint checks for each, add grilling, our own domain-modeling skill, organisations follow the same split. Start now.

## Built (2026-12-23)

- The consumers' glossary: kernel `docs/concepts/glossary.md`, listed in `docs/README.md`'s
  Concepts (so Help shows it), its last section saying organisations follow the same split.
- The developers' glossary: [GLOSSARY.md](../GLOSSARY.md), dsm's type `glossary` (FORMAT.md 2.13);
  OVERVIEW's table retired into a link. Each term in one of the two.
- `dsm lint`: [glossary] (the shape) and [vocabulary] (an avoided word in open work and the
  consumers' docs), its severity `glossary.vocabulary`; this store sets it to `info` (8 findings:
  open items naming "Resource hub"), `dsm lint --info` lists them.
- `grilling` and `anfs/domain-modeling` declared in the anfs space's `space.yml`; the person runs
  `wsm skill install`. Our `domain-modeling` is extensions' `skills/domain-modeling`.
- Left out of both glossaries until the questions below are answered: job, consumer, target, and
  the second meanings the seeding found (stack, chorus, guide, state, role); still to grill (11):
  organisation or organization in prose, sub-space or subspace, harness, agent and deployment
  for developers.

## The overlaps (questions Q1 to Q4)

1. **job**: an `anfs work` workspace (OVERVIEW, `~/work/<job>`, dispatch's `job:`, overview.md's
   "in a job of its own") and, on the dashboard, the tracker of one streaming call
   (communication.md). Proposed: job is the workspace (a consumers' term: they meet `anfs work`
   and dispatch); the dashboard's is a "streaming call", the API's word already.
2. **consumer**: the audience (anfs-6uzof), a NATS JetStream consumer, a pcm bind consumer
   ("Binding a consumer outside pcm"). Proposed: consumer is the audience (developers' glossary);
   NATS's is always "a JetStream consumer", a vendor's word in neither glossary; pcm's becomes
   "client" (a program outside pcm that binds to a service).
3. **target**: pim's and the catalog's `targets/` (a place, an account at a provider, and how to
   reach it) and anfs-0qri9's Infrastructure "Targets" (the tailnet's other hosts). Proposed:
   target is pim's (a consumers' term, beside blueprint and deployment); the ui lists the hosts
   as Machines, and a host is a target only once a blueprint can deploy to it.
4. **The others the seeding found**: stack (a kind, and the layer), chorus (the package, and every
   agent on every machine), guide (a consumers' page, and a developers' document type), state (an
   item's intent, and a machine's working data), role (what an actor acted as, the `roles/` kind,
   an agent's role in a space). Proposed: qualified headings in the developers' glossary for now
   ("stack (the layer)"), each one a grilling round of its own (11).
