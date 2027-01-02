---
type: item
id: anfs-z8v5
title: "anfs.io's features from the reports, published by an agent"
kind: idea
state: draft
unit_id: rrj1q1u17g
name: leather
created_at: "2026-12-16T02:11:07+08:00"
generated: {by: claude-code, at: "2026-12-16T02:11:06+08:00"}
---

# anfs.io's features from the reports, published by an agent

## Spec

**The person's idea, 2026-12-16.** Not designed.

anfs.io's site is `anfs-io/website` (cloned at ~/spaces/core/website: Astro 5, Tailwind 4,
GitHub Actions on main; package name still `cnfs-web`, pages `index` and `architecture`). The idea:
- **Features from the record.** What anfs can do is already written down: done items (kind plan,
  state done), the units, DELIVERABLE.md's milestones, the CHANGELOGs, `rsm facts`.
  A step (`rsm facts --json` grows a `features` view, or a small extractor) turns
  them into a feature list for the site: a person's name for each, the milestone, the date, which
  package. No AI for the facts, as rsm does; an agent writes the words.
- **A publishing skill.** A skill (the website repo's own `skills/`, or stack's) that tells an
  agent how the site is built and changed: where pages and content live (Astro content
  collections for features and the changelog), the voice and what never goes public (internals,
  hosts, people's names), `npm run build` must pass, a branch and a PR (or a push when the person
  allows it per site), and the deploy. Then "publish what's new" is a dispatch rule on
  `report.closed` / a release, or a weekly run, with the person approving the PR.
- **Start small:** a features page generated from done plans per unit; the agent's PR reviewed by
  the person; full automation only once a few runs look right.

**Agnostic (the person, 2026-12-16):** for anfs, cnfs and lgat alike: see anfs-oqlu.
