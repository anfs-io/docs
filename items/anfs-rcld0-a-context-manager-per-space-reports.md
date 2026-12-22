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
