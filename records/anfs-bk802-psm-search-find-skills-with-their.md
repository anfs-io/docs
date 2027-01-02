---
type: item
id: anfs-bk802
title: "psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [security, opening-night]
name: herring
created_at: "2026-12-22T19:02:17+08:00"
generated: {by: claude-code, at: "2026-12-22T19:02:08+08:00"}
---

# psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin

From anfs-ccw7p (2026-12-22): psm has no search (`psm search` is an unknown command); the
evaluation ran `npx skills find` by hand. The person (2026-12-22): psm search, and a psm plugin
for the ui with a search box, to start with.

## The command

1. `psm search <words>`: `npx skills find` non-interactive, `--json`.
2. Each result with its description (the SKILL.md front matter).
3. Each result with its repo's stars, last push and licence.
4. Each result with skills.sh's audit verdicts, when listed.
5. Copies collapsed: one row per SKILL.md content, its copies counted.
6. Install-count anomalies flagged (a new owner, identical counts across a repo's skills).
7. The cut at 100 results said.
8. Results checked against the repo's HEAD: a skill gone is said, not offered.
9. `psm show <address>` for a skill not installed: its SKILL.md and file list, read only.
10. The person's sources and the spaces' skills searched too.

## The ui plugin (first: search)

- A Skills page (as dsm's plugin, the anfs-ui-page skill): a search box over `psm search` through
  RPC (`--grant read`), the results as a list (name, repo, description, stars, licence, audits,
  installed?), a result's page showing its SKILL.md read only, as untrusted text.
- Installing from the ui, in this item (the person, 2026-12-22): the ui is always inside an
  organisation (anfs-ky0g6), so a skill goes into one of that organisation's spaces. Install asks
  which space (the organisation's spaces, from `wsm list` scoped to it, the root space first; the
  active space preselected when the page was reached from one), then shows what will change: the
  `space.yml` entry to add (`repo:` and `skills:`), the skill's SKILL.md and file list, its
  scripts and the tools it asks for. The person confirms; the ui adds the declaration (a write
  method over RPC, `--grant` write, through wsm, which commits it in the space's source) and runs
  `wsm skill install` as a job, its progress shown. Never a bare `npx skills add`.
- Already declared in that space: said, with a link to it; declared in another of the
  organisation's spaces: said too.
- Later: installed skills per space, their state, updates, remove.

**Decided:** (the person, 2026-12-22) installing from the ui is in this item: into a space of the current organisation, the person choosing which.
