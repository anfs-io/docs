---
type: item
id: anfs-bk802
title: "psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin"
kind: plan
state: draft
unit: agents
created: 2026-12-22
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
- Installing from the ui: later, and then as a declaration in a space's `space.yml` (installed by
  `wsm skill install`), never a bare install; the person approves.
- Later still: installed skills per space, their state, updates.
