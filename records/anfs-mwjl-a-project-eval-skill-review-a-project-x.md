---
type: item
id: anfs-mwjl
title: "A project-eval skill: review a project X and compare it to ours, one consistent shape"
kind: task
state: done
unit_id: cwsm3qeznf
created_at: "2026-12-17T17:54:42+08:00"
closed_at: "2026-12-17T17:54:42+08:00"
generated: {by: claude-code, at: "2026-12-17T17:48:46+08:00"}
---

# A project-eval skill: review a project X and compare it to ours, one consistent shape

## Spec

The person, 2026-12-17: they often ask "have an agent review project X and compare it to anfs:
gaps, what we can lift, whether to incorporate it", and want it done the same way each time. A
skill, `project-eval`, in stack's skills (`stack/skills/project-eval/SKILL.md`), linked live with
`psm install stack/project-eval`. Learnt from anfs-a36l (Base44), anfs-3cvx (message buses),
anfs-aq89 and anfs-s148 (the Chorus-named projects, ideas lifted), anfs-gvlp (ponytail-audit),
anfs-amrf (host terminal), anfs-whxu (VM images): numbered recommendations answerable "yes to
all", honesty when our assumption was wrong, a follow line for the news item (anfs-pu32).

- The skill reads "our side" from whichever chorus project it runs in (anfs, RWS, LGAT).
- Verdicts per area: adopt, integrate, lift (licence-checked), watch, ignore.
- Output: one item (plan, draft, `needs: person`), a `.research.md` attachment when long, a
  summary table, numbered recommendations, follow-ups proposed not filed, sources; a report of at
  most 12 lines.
- Trial: run it on orca.dev and note here what had to be improvised.

## Log

### 2026-12-17

- state: draft → done (claude-code): skill landed (stack@f2be37c, 7234e03), linked by psm; trial anfs-mwz3
- Wrote `stack/skills/project-eval/SKILL.md` (stack@f2be37c), landed on stack's main with
  `--ff-only`, not pushed; `psm install stack/project-eval` links it live (`~/.agents/skills`,
  `~/.claude/skills`).
- Trial: run on orca.dev, following the skill as written: anfs-mwz3 (integrate as a front end,
  adopt nothing, lift six ideas, six recommendations). What had to be improvised or was unclear:
  - `gh` had no login here: GitHub's numbers came from `curl` on api.github.com; contributors and
    90-day commits from the `Link` header with `per_page=1`. The skill named only `gh`.
  - A secondary page disagreed with the API (stars 12k vs 190.5k); the skill said "unsure" but
    not which figure to give.
  - Orca's docs live in its repo (`docs/site/content/docs/`): a shallow clone read them faster
    and more completely than fetching pages.
  - `chorus new item --needs person` writes an empty `**Needs the person:**` line under the
    title; the skill puts the marker above the recommendations, so it had to be moved.
  - The best baseline was a contract, not an evaluation (`records/op6dkcqdek-orchestrators-eval.md`'s
    orchestrator contract); the skill's grep found it only by guessing a category word.
  - Lint warned that the unit's item list was stale: `chorus units sync` was missing.
  - "Keep the item to the verdict, table, recommendations" still gave about 120 lines; no limit
    was named.
  - FORMAT.md has no research kind (the request said "research or plan"): the skill uses plan,
    as anfs-a36l and anfs-aq89 did.
- Fixed once (stack@7234e03): curl fallback and Link-header counts, the API's figure over a
  secondary one, docs from a shallow clone, the marker moved, a contract as the baseline (scored
  against), `chorus units sync`, the item at most about 130 lines.
