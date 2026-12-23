---
type: item
id: anfs-591ku
title: "agm work merge: fast-forward a job into its sources' main, checked, with source.updated"
kind: task
state: draft
unit: agents
after: [anfs-k3ehi]
needs: person
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:06+08:00"}
---

# agm work merge: fast-forward a job into its sources' main, checked, with source.updated

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 5 (§3, landing) and the migration's step 11.3, following
the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: `agm work merge <job>` fast-forwards a job's branches into its sources' main, with the
checks of anfsd's `land/perform.go` moved from Go to agm, and publishes `source.updated`. Push
stays the person's.

Why: landing is the work, not the bus's; the coordinator lands a fix with the tools.

**Needs the person:** `agm work merge` reads no `approvals:` policy (that is anfs-iwpr3's, the
inbox in agm): whoever runs it merges. The bug-fix skill tells the coordinator to run it only
under `merge: auto` and otherwise to give the person the line, but anfs/coordinator's `tools:`
allow `Bash(agm work merge:*)`, so until anfs-iwpr3 the fence is the skill's word alone.
Recommendation: take `Bash(agm work merge:*)` out of anfs/coordinator's `tools:` until anfs-iwpr3,
so the harness's permission prompt is the person's approval in an interactive session.
Also not ported, for anfs-iwpr3's request: the lander's list of the `space.yml` keys a merge
changes, shown with the approval.

## Log

- Built (claude-code, 2026-12-24): `agm work merge <job>`, kernel cda6e69c
  (`packages/agm/home/.local/lib/agm/work.sh`, `packages/agm/tests/work.bats`, agm's README,
  AGENTS.md's Jobs line). Every repo is checked before any merges (the worktree committed and at
  the branch's tip; the clone on main, its tracked tree clean; the branch a fast-forward of main,
  else rebase), then `git merge --ff-only` of the commit checked; a later failure names what
  merged before it, nothing rolled back. `source.updated` in the machine scope for each source
  that moved (`from`, `to`); a space's repository has none. A table REPO STATUS AHEAD FROM TO
  SOURCE, `--json` adds `main`, `base`, `head`. Never pushes. The bug-fix skill lands with it
  (extensions 1d76d5a, with `ppm changed` for the install; anfs/coordinator's comment), and the
  anfs space's AGENTS.md says so (anfs/anfs 42cb334). Tests: work.bats 31/31, agents.bats 4/4;
  `anfs tool check` no new fail. The SDK's generated `agm.rb` gets the method when next
  regenerated.
