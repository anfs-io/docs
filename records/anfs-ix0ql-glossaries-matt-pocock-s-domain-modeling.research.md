---
type: document
kind: research
created_at: "2026-12-23T04:57:23+08:00"
description: "domain-modeling is a 74-line MIT skill: an inline-updated GLOSSARY.md with Avoid lists, plus ADRs; anfs has decided vocabulary in ten places by audience, no glossary file"
generated: {by: claude-code, at: "2026-12-23T04:55:01+08:00"}
---

# Research: Glossaries: Matt Pocock's domain-modeling skill, for anfs's terms and each organisation's

For [anfs-ix0ql](anfs-ix0ql-glossaries-matt-pocock-s-domain-modeling.md).

Read 2026-12-23 from a shallow clone of [mattpocock/skills](https://github.com/mattpocock/skills)
at `6634aff` (2026-12-19, release v1.3.2 of 2026-10-29); numbers from GitHub's API the same day.
Baseline: [anfs-kk68](anfs-kk68-wayfinder-matt-pocock-s-skills-and.md) (wayfinder and chorus,
read at `4cf254e`, 2026-12-15), whose mapping table already found `GLOSSARY.md` "no home yet: a
gap". Nothing installed or run.

## 1. The repo

- MIT, © 2026 Matt Pocock (the `LICENSE` file). Markdown skills for Claude Code, Codex
  (`agents/openai.yaml` per skill) and others; installed with `npx skills add mattpocock/skills`
  (skills.sh, which anfs's `skills:` uses) or as a Claude Code plugin (`.claude-plugin/`).
- Maturity: created 2026-02-03; 146 commits in the last 90 days; 10 contributors (anon included);
  v1.3.0 and v1.3.1 on 2026-10-04, v1.3.2 on 2026-10-29, changesets queued since; 233 open
  issues and PRs. Stars 355k, forks 30k (weak signal). One maintainer in practice.
- Its own root `GLOSSARY.md` (30 lines) is the skill used on itself.

## 2. The skill: `domain-modeling` (was `ubiquitous-language`)

The person remembered the name right for its first form. `ubiquitous-language` (Evans's DDD term,
quoted in the README) dumped a glossary out of one conversation; it was removed in 1.2.0, not
deprecated, its job moved into `domain-modeling` (added in 1.0.0), which "maintains the whole model
continuously". Until 1.3.0 the file was `CONTEXT.md` (and `CONTEXT-MAP.md`); 1.3.0 (#1120) renamed
it `GLOSSARY.md`, because "the file is a glossary and nothing else" and "with ai agents everything
is context". `setup-matt-pocock-skills` offers to `git mv` an old `CONTEXT.md`.

Files: `SKILL.md` (74 lines), `GLOSSARY-FORMAT.md` (61), `ADR-FORMAT.md` (50). Model-invoked:
"Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or
editing an ADR." The upstream docs page admits automatic invocation is "the weakest part": models
load `grilling` and skip it, so the glossary is never written.

What it does during a session (its prompt, in short):
- Challenge against the glossary: a term used against its definition is called out at once ("Your
  glossary defines 'cancellation' as X, but you seem to mean Y").
- Sharpen fuzzy language: propose one canonical term for a vague or overloaded one ("account":
  the Customer or the User?).
- Discuss concrete scenarios: invent edge cases that force the boundaries between concepts.
- Cross-reference with code: when the person says how something works, check the code and say
  where they disagree. It reads code and the committed glossary and ADRs only, not the tracker
  (#717, open: a term settled in a closed issue is raised again).
- Update `GLOSSARY.md` inline, the moment a term resolves, never batched. The file holds no
  implementation detail, spec or scratch: the most-reported failure is models turning it into a
  running spec (files of 500 to 3,000 lines).
- Offer an ADR only when all three hold: hard to reverse, surprising without context, a real
  trade-off. `docs/adr/NNNN-slug.md`, one to three sentences; a changed decision is a new ADR and
  the old one deleted (git keeps it).
- Files are created lazily: no glossary until the first term is settled.

The format (`GLOSSARY-FORMAT.md`):

```md
# {Context Name}

{One or two sentence description of what this context is and why it exists.}

## Language

**Order**:
{A one or two sentence description of the term}
_Avoid_: Purchase, transaction
```

Rules: be opinionated (one word per concept, the rest under `_Avoid_`); one or two sentences,
what it is, not what it does; other terms bolded inside a definition; only terms specific to this
context, never general programming concepts; subheadings for clusters. One bounded context: a
root `GLOSSARY.md`. Several: a root `GLOSSARY-MAP.md` listing each context's `GLOSSARY.md` and
how the contexts relate (events, shared types). The advice is to count bounded contexts, not
packages, and to split only once the file is lean and one word means two right things in two
places.

How it interviews: it does not, alone. The interview is `grilling` (rounds over the frontier of a
design tree, numbered questions each with a recommended answer, worded so "yes" accepts it;
facts are looked up by subagents, decisions are the person's; done when the frontier is empty).
For a repo with no glossary the documented route is `/grill-with-docs help me scaffold my existing
repo with a GLOSSARY.md`; one user reported more than 50 questions. The docs are candid that a
glossary mainly aligns the humans with the agent, and that "an unreviewed, agent-authored
glossary is worse than none".

## 3. The skills around it

- `grill-with-docs` (installed in this space): its whole body is "Call the Skill tool twice, for
  'grilling' and 'domain-modeling'." User-invoked only. The docs: "Installing `grill-with-docs`
  alone gets you a skill that does not work"; partial loading gives "a good interview with no
  paper trail".
- `wayfinder` (anfs-kk68): every grilling ticket, and naming the destination, call `grilling` and
  `domain-modeling`; so the glossary is wayfinder's vocabulary layer too.
- Readers of the glossary: `triage`, `tdd`, `diagnosing-bugs`, `improve-codebase-architecture`,
  `codebase-design`, `pr`, `wait-what` (re-pitch a message in the glossary's words), each through
  `docs/agents/domain.md`, which `setup-matt-pocock-skills` writes: read `GLOSSARY.md` (or the
  map) and `docs/adr/` before exploring; use its terms in titles, test names and proposals; never
  a synonym it avoids; a missing concept is a signal for `/domain-modeling`.
- Splitting the glossary from the ADR half was #557 ("Decouple ADRs from domain-modelling"),
  closed; the docs page still calls it open. A team with its own ADR format overrides it in its
  agent docs or copies the skill.

## 4. anfs's nomenclature today

Revised 2026-12-23 after the person's correction: the first pass looked for the word "glossary"
and found none, and missed the terminology the person and Claude decided in documents, by
audience. There is no single glossary file; there is a lot of decided vocabulary, in ten places.

### 4.1 The audiences are already decided

[anfs-6uzof](anfs-6uzof-core-docs-user-documentation-in-core.md) (2026-12-18, the person's
correction the same day) splits the documentation by reader, and kernel's `AGENTS.md`
("Documentation: docs/ is for consumers, anfs-io/docs for builders", changed 2026-12-23), the docs
store's `README.md` and extensions' `AGENTS.md` repeat it:
- consumers, the people who use the toolkit: kernel's `docs/`, always current, no history, no item
  ids, a voice "written for a person with a goal", each tool "introduced in plain words the first
  time"; its `README.md` sections are the ui's Help in the rail (checked by the ui's
  `test/help_contents_test.rb`);
- builders, the people who build or extend anfs: the docs store, with conventions, internals and
  how it got here (plans, decisions and why);
- a tool's reference: its package's README, linked, never copied.
Agents read both, through AGENTS.md, the skills and the chorus brief. The ui's copy has its own
rule in the ux-design skill (`references/principles.md`, "Words"): name things by what the person
knows, the domain's words, the same word everywhere.

### 4.2 Where terms are decided, by audience

| Terms | Where | Audience | Current |
|---|---|---|---|
| source, the catalog, resource, kind; the kinds (package, container, skill, space, machine, image, role, blueprint, stack) | the catalog unit's D2 (`65lk9j8d32`), replacing D1 (2026-12-17); renamed everywhere by the series anfs-r353 ... [anfs-l2q6l](anfs-l2q6l-catalog-vocabulary-g-definitions-become.md) | builders (the decision); consumers in kernel `docs/concepts/sources-and-the-catalog.md` and `resources.md` | yes: 2026-12-22, a clean cut, `git grep` checked |
| organisation, source, default source, `<org>/<label>` | kernel `docs/concepts/sources-and-the-catalog.md` | consumers | yes (2026-12-22) |
| Help (the ui's documentation hub, was the Resource hub, `/resources`) | anfs-l2q6l's log, kernel 05931e2: renamed because "resource" became the catalog's word | consumers (the ui) | yes (2026-12-22) |
| callback, the event log, the bus, the toolkit API, signals, hooks; publish, emit, log, call, request, response, job | kernel `docs/architecture/communication.md` ([anfs-2l8z9](anfs-2l8z9-how-the-parts-talk-one-word-per-channel.md)) | consumers | yes (2026-12-22) |
| chorus, section, guest section, voice, sitting, section leader, lead, crew | [CHORUS.md](https://github.com/anfs-io/docs/blob/40ccd2307c184aace1a2d10b3d4b764b9da33461/CHORUS.md) "The words", from anfs-yrz1 (2026-12-17; the item is dropped, its vocabulary kept in CHORUS.md) | builders | 2026-12-18; several terms marked planned |
| consumer, builder; the docs' kinds (architecture, concepts, guides, reference) | anfs-6uzof, kernel `AGENTS.md`, the store's `README.md` | builders (the rule), consumers (the layout) | yes (2026-12-23) |
| space, space id, actor, role, scope, spool, tenant, run, job | [AGENT-NATIVE-OVERVIEW.md](hnvnmb4si4-agent-native-overview.md) "Glossary" | builders | no: 2026-10-24, never changed |
| old source names | [records/ux1njp9s30-old-names.md](ux1njp9s30-old-names.md) | builders | 2026-12-18 |
| document types (adr, standard, guide, research, review, ...), item, unit, store, kind, state | dsm `FORMAT.md` 2.9.1 | builders, and consumers of dsm | yes (format 2.5) |
| federation, target, blueprint as a destination | anfs-tbur1, [anfs-0qri9](anfs-0qri9-ui-navigation-by-purpose-a-spaces.md) | builders | open: "targets" is also pim's word for a deployment destination |

### 4.3 What a glossary would catch

- Collisions across audiences: "job" is an `anfs work` workspace in OVERVIEW's table and "one
  streaming call" on the dashboard in communication.md; "consumer" is an audience, a NATS
  JetStream consumer and a pcm bind consumer (kernel `AGENTS.md`); "resource" in its other senses
  (anfs-l2q6l kept a list); "target" (anfs-0qri9).
- Drift, counted with `rg -i -c` on 2026-12-23: in the docs store "organisation" 557,
  "organization" 210 (some are file names: `organization.yml`, `~/.config/anfs/organizations/`);
  "sub-space" 18, "subspace" 17; kernel docs 61 and 40.
- Terms the person named that no table defines yet: sub-space, harness, agent, deployment, store
  (outside FORMAT), item and unit for consumers.

### 4.4 What the format offers

dsm FORMAT 2.5 has no glossary type. 2.9.1 lets a store add its own (`docs.types`, with a home:
its example is LGAT's `canon`), and the LGAT vault keeps a binding `canon/glossary.md` whose terms
cite their sources ([anfs-v19zc](anfs-v19zc-chorus-documents-one-typed-class-beside.research.md)).
anfs-3cypa (2026-12-23) gives each organisation and space a context kept with it, a sub-space's
being its own plus its organisation's; the reports own that file. That layering is the shape of
`GLOSSARY-MAP.md`.
