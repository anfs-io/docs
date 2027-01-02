---
type: item
id: anfs-xbpk
title: "UX/UI skills for agents: ux-design and ruby-ui in stack"
kind: task
state: done
unit_id: cwsm3qeznf
created_at: "2026-12-16T05:28:21+08:00"
closed_at: "2026-12-16T05:28:21+08:00"
generated: {by: claude-code, at: "2026-12-16T05:21:44+08:00"}
---

# UX/UI skills for agents: ux-design and ruby-ui in stack

The person (a developer, not a designer) wants a UX workflow for agents doing UI work: the
questions to ask, the principles, a review, critique from screenshots, and options with
trade-offs instead of open design questions; and a skill for the stack itself (ruby_ui 1.6,
Phlex, Tailwind 4, Hotwire), shared by anfs-ui (Roda + Phlex, anfs-skck) and cnfs's appwork
(a Rails CRM on ruby_ui).

## Research (2026-12-16)

Read: Anthropic's `frontend-design`, skills.sh's design leaders, and GitHub skills for UX, critique,
accessibility, Tailwind and Rails/Phlex/Hotwire. Nothing covers the brief for this stack: none asks
about frequency, density and devices as a habit, none does CRM/admin patterns (tables, filters,
bulk actions, a status language), none presents options, none writes ruby_ui.

| Skill | Licence | Decision |
| --- | --- | --- |
| `vercel-labs/agent-skills:web-design-guidelines` | MIT | **Adopt as is**: a pinned rules file, `file:line` findings over UI code; declared in the anfs-dev space (npx) |
| `anthropics/skills:frontend-design` | Apache-2.0 | **Adapt**: its words section, the generated-UI tells, plan then critique with screenshots. Aimed at distinctive marketing pages |
| `dammyjay93/interface-design` | MIT | **Adapt**: intent questions for tools (who, the verb), density as a decision, decisions recorded. Its push for a "signature" look does not suit a CRM |
| `pbakaus/impeccable` | Apache-2.0 | **Adapt**: product-UI stance, P0-P3 severities. Heavy (a CLI, ~40 playbooks) |
| `pproenca/dot-skills` (design-review, tailwind-ui-refactor, rails-design-system) | MIT | **Adapt**: the critique table and top-3 fixes |
| `anthropics/knowledge-work-plugins` (design-critique, ux-copy, accessibility-review) | Apache-2.0 | **Adapt**: critique order, error and empty copy, A/B/C alternatives; its a11y is WCAG 2.1, restated against 2.2 |
| `julianoczkowski/designer-skills:design-brief` | Apache-2.0 | **Adapt**: each question asked with a recommended answer |
| `thehotwireclub/hotwire_club-skills` (hwc-ux-feedback, hwc-forms-validation) | MIT | **Recommended** in ruby-ui for a Hotwire app (cnfs/appwork); not declared here (anfs-ui is light on Turbo) |
| ruby_ui's own `.claude/skills` (ruby-ui-stimulus, shadcn-audit) | MIT | **Ignore**: for working on the gem; rubyui.com's `llms.txt` and MCP server are the agent-facing docs, pointed to |
| `ui-ux-pro-max`, `taste-skill`, `rails-application-ui-blocks` (paid templates), Anthropic's artifact/brand skills | | **Ignore**: style catalogues, marketing, or not our medium |

Pointers read and distilled: railsdesigner.com/articles (~200 articles, no licence stated:
ideas and links only, a table of which article for which job) and railsui.com/charts (the
`railsui_charts` gem is MIT and ApexCharts-based; its Pro tier is paid and not copied).

**Decided:** write our own two skills in stack (`skills/ux-design`, `skills/ruby-ui`), each a short
SKILL.md with `references/` for detail, linking every source; adopt Vercel's as is.

## Done

- stack@8c23fe7: `skills/ux-design` (SKILL.md: the workflow, options not open questions, the
  principles in brief; references: questions, principles, checklist, critique, sources) and
  `skills/ruby-ui` (SKILL.md: read first, the rules, choosing a component; references: setup in
  Rails and outside it, components with controllers and the 1.6 gaps, hotwire with the Rails
  Designer guide, charts).
- anfs-dev@0f6729e: the anfs-dev space's `skills:` asks for `stack/ux-design`, `stack/ruby-ui` and
  `{repo: vercel-labs/agent-skills, skills: [web-design-guidelines]}`; `wsm skill install
  anfs-dev` linked them.
- cnfs/appwork gets them from its space (`cnfs/spaces/appwork/space.yml`), not changed here:

  ```yaml
  skills:
    - stack/ux-design
    - stack/ruby-ui
    - repo: vercel-labs/agent-skills
      skills: [web-design-guidelines]
    - repo: thehotwireclub/hotwire_club-skills
      skills: [hwc-ux-feedback, hwc-forms-validation]
  ```

  or user-wide on a host: `psm install stack/ux-design stack/ruby-ui`.
- No skill linter exists (`psm` has no validate): the frontmatter was checked by hand (name matches
  the directory, description under 1024 characters, every referenced file present).

## Log

### 2026-12-16

- state: ready → done (claude-code)
