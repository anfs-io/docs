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
finds neither (lgat/spikes has the same gap, anfs-kk68). anfs has no glossary: a 9-row table in
AGENT-NATIVE-OVERVIEW.md untouched since 2026-10-24, and terms decided item by item. Lift the
idea, the format and the moves; write our own skill over dsm rather than adopt or wrap, because
its paths (a root `GLOSSARY.md` and `docs/adr/` in the working repo) fight the docs store, dsm's
ADRs and the guard. Adopt `grilling` as is.

### The table

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Glossary file and format | `GLOSSARY.md`, `_Avoid_`, 1-2 sentences, domain terms only | none: OVERVIEW's 9 rows (2026-10-24), communication.md for channels (anfs-2l8z9) | large | lift | the format is right and small; ours gets a dsm type and anchors |
| Inline updates, challenge, sharpen, scenarios, check code | `domain-modeling`'s prompt | terms settled in items (anfs-wcj6, anfs-yrz1, anfs-tbur1, anfs-iy80) | medium | lift | the moves, with dsm as where they land |
| Multi-context map | `GLOSSARY-MAP.md` | organisation, space, sub-space (anfs-3cypa); stores and cross-store refs (FORMAT 2.11) | small | lift | dsm already knows the stores: the layering is derived, no map file |
| ADRs | `docs/adr/NNNN`, 1-3 sentences, three-gate bar | `adr/<prefix>-NNN` MADR 4, unit `D<n>` (FORMAT 3) | none | ignore the format, lift the bar | ours is richer; the three gates are a good test for `dsm new doc --type adr` |
| The interview | `grilling` | the person's numbered questions with a recommendation (project-eval, dsm questions) | small | adopt | writes nothing, MIT, the same shape we use |
| `grill-with-docs` | grilling + domain-modeling | installed alone in space.yml | broken | fix | it cannot work without its two siblings |
| Readers (`triage`, `wait-what`, ...) via `docs/agents/domain.md` | use glossary terms, never an avoided one | none | medium | lift | one line in AGENTS.md and the brief: read the store's glossary |
| Lint | none; size is the known failure (500-3,000 lines) | `dsm lint` | n/a | ours | a shape rule and a vocabulary rule keep it short and used |

### Ideas to lift

1. The format: one word per concept, what it is in one or two sentences, `Avoid:` synonyms,
   only the organisation's own terms (FORMAT 2.9, a `glossary` type).
2. Inline, the moment a term settles, in the commit of the item that settled it (`Dsm-Item:`),
   so `git log GLOSSARY.md` is the history of the language (as a standard's is, FORMAT 2.9.4).
3. The four moves (challenge, sharpen, scenarios, check the code), plus one they lack: check the
   store's items, so a term settled in an item is not reopened (their #717).
4. "Glossary and nothing else": definitions only; the why stays in the item, the term links it.
5. "An unreviewed, agent-authored glossary is worse than none": an agent proposes a term as a
   question; the person settles it.
6. The three-gate bar for ADRs, in the dsm skill's advice on when `dsm new doc --type adr` is due.

### Our distinct ground, and where we are behind

Ours: a docs store with items, decisions and trailers, so each term can cite where it was decided
and lint can check both; organisations and sub-spaces as real scopes, so layering needs no map
file; one word per channel already written for one cluster (communication.md). Behind: no file, no
type, no rule, and drift a glossary would catch ("organisation" 557 times in the store,
"organization" 210, some file names; "sub-space" 18, "subspace" 17).

### Risks

Bloat (upstream's most-reported failure): keep definitions to two sentences and lint it. Agent
authorship: proposals only, the person settles. Staleness: tied to items by trailer and lint. A
fork of a fast-moving skill: ours copies only the idea (74 lines, MIT, attribution), so upstream
churn costs nothing. Upstream needs no service, credentials or network.

**Needs the person:** answer each; "yes to all" takes every recommendation.

1. The broken install: `grill-with-docs` is declared without `grilling` and `domain-modeling`.
   (a) add `grilling` now, interview only; (b) add both upstream siblings (writes `GLOSSARY.md` and
   `docs/adr/` in whatever repo it runs in, outside dsm); (c) remove `grill-with-docs`.
   Recommendation: (a), and `/grilling` used directly; revisit once 4 exists.
2. anfs's glossary: one `GLOSSARY.md` at the docs store's root, a new document type `glossary` in
   dsm's FORMAT (kernel, so every store has it; one per store, its home the root), each term a
   `### <term>` heading (linkable, `GLOSSARY.md#sub-space`), one or two sentences, an `Avoid:` line,
   and the item or decision that settled it. Seeded from OVERVIEW's table (replaced by a link),
   communication.md's words (which stays the long form for channels), old-names.md and the decided
   items. Kernel's `docs/reference/` gets a copy at release for users without the store.
   Recommendation: yes.
3. Kept current and checked: `dsm lint` gains [glossary] (the shape: unique terms, definitions
   of at most two sentences, an avoided word never itself a term, each source resolves) and
   [vocabulary] (a warning when an item not done, a unit, a standard or a guide uses an avoided
   word outside code spans, links and quotes; done items are history, as [retired] treats them);
   `dsm glossary [term]` reads it; a ui page after the command, per the space's rule. A term is
   changed in the commit of the item that decides it. Recommendation: yes.
4. Offering it to organisations: (a) adopt upstream `domain-modeling` as is; (b) wrap it with a
   `docs/agents/domain.md` pointing it at the store; (c) our own skill on its idea, in
   anfs/extensions beside project-eval, crediting it: the moves of idea 3, writing the store's
   glossary through dsm, decisions through dsm (`D<n>`, an ADR, an item's log), the interview
   through `grilling`. Recommendation: (c); (a) and (b) leave its hard-coded paths in charge.
5. Its name: (a) `glossary`; (b) `domain-modeling`, a drop-in, so upstream `grill-with-docs`,
   `wayfinder` and `triage`, which call it by that name, use ours (upstream says a skills.sh copy
   may be renamed; anfs-kk68's option (c) then writes into the store). Recommendation: (b), its
   description saying it is anfs's, and no space declaring upstream's.
6. Where an organisation's glossary lives: its docs store's root `GLOSSARY.md`; a sub-space's store
   holds only the terms that differ or are its own, read on top of its organisation's (anfs-3cypa's
   layering; the stores' references, FORMAT 2.11). Recommendation: yes.
7. The space context file of anfs-3cypa: kept apart from the glossary. The context says what the
   organisation or space does, and the reports refresh it; the glossary is its words, settled by
   people, and links nothing back. The context links the glossary; the reports may propose terms
   as questions, never write them. Recommendation: yes.
8. Installing it: declared through `space.yml`'s `skills:` (`anfs/domain-modeling`, like
   `anfs/anfs-tool`) in this space first, then offered at onboarding (anfs-5993) as a first
   grilling session that seeds the organisation's glossary; the space's AGENTS.md and the chorus
   brief gain one line: use the store's glossary terms. Recommendation: yes.
9. The first session for anfs: a grilling over the drift (organisation or organization in prose,
   sub-space or subspace, and the terms the person named: organisation, space, sub-space, source,
   harness, agent, blueprint, target, deployment, federation, store, item, unit), file and key names
   (`organization.yml`) left to a rename item of their own. Recommendation: yes, after 2.

### Follow-ups proposed (not filed)

- plan, unit docs-cleanup: dsm's `glossary` type, `dsm glossary`, [glossary] and [vocabulary] (2, 3).
- task, unit docs-cleanup: seed anfs's `GLOSSARY.md`, retire OVERVIEW's table (2, 9).
- plan, unit harnesses: the anfs `domain-modeling` skill in anfs/extensions (4, 5, 8).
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
  kernel `docs/architecture/communication.md`, dsm FORMAT 2.5 (2.9, 3, 4), anfs-kk68, anfs-3cypa,
  anfs-v19zc, anfs-2l8z9
