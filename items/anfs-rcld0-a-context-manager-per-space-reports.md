---
type: item
id: anfs-rcld0
title: "A context manager per space: reports become one output of it"
kind: idea
state: draft
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T05:16:12+08:00"}
---

# A context manager per space: reports become one output of it

The person's idea (2026-12-23): the reports command is really building context over time; a
report (activity summarised, how things are going, sent up the chain when configured: marketing
to the CEO) is one way it does it. As context builds in a space (e.g. LGAT's technical space,
which writes Solana programs), it could recommend skills: "you are doing Solana contracts"
(the Solana Foundation publishes skills), or "build a skill for marketing outreach". Perhaps the
reports manager becomes a context manager, reporting one of the things it does.

Claude's view (proposed, not decided): context is the asset; a report is one view of it.
- Inputs: the space's docs store (items, decisions, documents), git activity across its repos,
  events on the bus, what its repos are made of (languages, dependencies, frameworks: an
  Anchor.toml and Solana crates say LGAT technical writes Solana programs).
- Outputs: (1) reports, up the chain when configured; (2) the space's context file (anfs-3cypa:
  the reports own it); (3) a feed that grows more relevant (anfs-3cypa); (4) skill
  recommendations: an existing skill found through psm's search (anfs-bk802), or a skill to
  draft in the workbench (anfs-euh1y); (5) glossary candidates: terms that keep appearing,
  proposed for the glossary (anfs-ix0ql).
- Recommendations are proposals, never actions: an item or a notice for the person in that
  space's store; installing goes through space.yml and psm.
- It answers part of the workflow revisit (anfs-1cmao): reports leave chorus as one function of
  the context manager.
Open: its name and short command; core or an extension; how often it runs and what it costs (an
agent per space: agm's, anfs-1msga, with a budget); how a recommendation is accepted or declined
(and remembered, so it is not proposed again).
Related: anfs-2h75h (reports defined by each space), units/workflow.md (plan 01-report).

The person (2026-12-23), more: perhaps `scm` (space context manager), not committed; the names of
the tool and its resources frame the thinking, so they matter. Walking back a little: reports
may stay first-class, and context be first-class too, interoperating like the other tools; or
context be only a skill. The distinction between a skill and a tool: how formalised the process
should be.

Claude (proposed, not decided): agreed on the test, made sharper: a tool when it owns state
(files with a schema, records with a lifecycle), runs unattended (a timer, events), is called by
others (tools, RPC, the ui: a contract), and must be repeatable and auditable; a skill is the
judgement an agent applies in a session. Good pairs are both (dsm and its skill, pcm and
pcm-containers, anfs tool and anfs-tool). Context passes all four (a file per space, a schedule,
read by the feed, ui and reports, recommendations with a lifecycle): a tool, its noticing a skill
its agent uses. Reports pass too (definitions, dated outputs, delivery up the chain): first-class.
Two resources interoperating (reports read the context; the context manager takes reports as an
input), as one tool or two: the naming question. `scm` reads as source control management to
most developers; the name goes through the glossary's process (anfs-ix0ql).

**Decided:** (the person, 2026-12-23)
1. The context manager is `cxm`.
2. Reports stay a first-class resource, alongside the new contexts; the two interoperate like the other tools (reports read a space's context; cxm takes reports as one input).

**Decided:** (the person, 2026-12-23) where a space's context lives:
1. Next to the space's space.yml, in its source (as AGENTS.md is today: wsm links it into the
   space), not in a contexts/ resource folder, which would be ambiguous.
2. AGENTS.md is written by people (the space's rules); cxm never edits it, and proposes a missing
   rule as an item. It points to CONTEXT.md in one line.
3. CONTEXT.md is written by cxm: the space's current summary (what it is, what is active, what was
   decided lately), short, replaced each time, not appended. It is a view of cxm's records in the
   space's docs store; the definition of what cxm gathers is a resource (space.yml).
cxm commits CONTEXT.md with the --commit convention (anfs-cgaui); pushing stays the person's go.

**Decided:** (the person, 2026-12-23, the open questions)
1. cxm is in the kernel (its judgement runs as an agm agent through a harness, which the kernel
   does not name).
2. It runs on a configurable schedule declared in space.yml, within agm's budget.
3. How a recommendation is accepted, declined and remembered: deferred.
