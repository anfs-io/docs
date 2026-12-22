---
type: research
date: 2026-12-23
description: "domain-modeling is a 74-line MIT skill: an inline-updated GLOSSARY.md with Avoid lists, plus ADRs; anfs has no current glossary"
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

- No glossary file in the docs store, kernel docs or extensions (`rg -L -il glossary` over
  `kernel/docs`: nothing). The one `## Glossary` is a 9-row table in
  [AGENT-NATIVE-OVERVIEW.md](../AGENT-NATIVE-OVERVIEW.md) (space, space id, actor, role, scope,
  spool, tenant, run, job), written once on 2026-10-24 (`d8e1f40`) for the event bus and not
  changed since. It lacks organisation, sub-space, source, store, item, unit, harness, agent,
  blueprint, target, deployment, federation.
- Terms are decided in items and their prose, each where it came up: chorus's nomenclature
  (anfs-wcj6, 2026-12-17: "Let's start using the nomenclature"; anfs-yrz1), federation
  (anfs-tbur1), the catalog vocabulary series (anfs-d0jy, anfs-eo6s, anfs-fxou), `links:`,
  `files:`, `platforms:` as one vocabulary (anfs-iy80), the stack rename (anfs-6iad, open), the
  person layer and its context (anfs-3cypa).
- The closest thing to a glossary that is kept: kernel's
  `docs/architecture/communication.md` (anfs-2l8z9, done 2026-12-22): one word per channel
  (callback, event log, bus, toolkit API, signals, hooks) with "we say" verbs and rules
  ("Publish is the bus's word only"). It is the pattern working, for one cluster.
- [notes/old-names.md](../notes/old-names.md): a 5-row rename table (old source names), an
  `_Avoid_` list in another shape.
- Drift a glossary would catch, counted with `rg -i -c` on 2026-12-23: in the docs store
  "organisation" 557, "organization" 210 (some are file names: `organization.yml`,
  `~/.config/anfs/organizations/`); "sub-space" 18, "subspace" 17; kernel docs 61 and 40.
- dsm FORMAT 2.5 has no glossary type. 2.9.1 lets a store add its own (`docs.types`, with a home:
  its example is LGAT's `canon`), and the LGAT vault keeps a binding `canon/glossary.md` whose
  terms cite their sources ([anfs-v19zc](anfs-v19zc-chorus-documents-one-typed-class-beside.research.md)).
- anfs-3cypa (2026-12-23) gives each organisation and space a context, kept with it, a sub-space's
  being its own plus its organisation's; the reports own the file. That layering is the shape of
  `GLOSSARY-MAP.md`: an organisation's terms, and a sub-space's where its words differ.
