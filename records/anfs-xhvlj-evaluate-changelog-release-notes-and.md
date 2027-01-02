---
type: item
id: anfs-xhvlj
title: "Evaluate: changelog, release-notes and docs-drift practice vs our claim, evidence, reconcile process"
kind: idea
state: draft
unit_id: rrj1q1u17g
needs: person
name: magic
created_at: "2026-12-20T17:25:12+08:00"
generated: {by: claude-code, at: "2026-12-20T17:23:46+08:00"}
refs: [anfs-2h75h, anfs-lje1i, anfs-dcp1f]
---

# Evaluate: changelog, release-notes and docs-drift practice vs our claim, evidence, reconcile process

**Folded into anfs-esvxe** (rsm, 2026-12-21): the plan for reports now; what is decided here stands.

## Spec

The person (2026-12-20), through the session working on anfs-hgiui: compare how other projects
build changelogs and release notes and keep docs true across a release, against our planned
process (anfs-2h75h, "One process under every report: claim, evidence, reconcile"; anfs-lje1i
step 7; core's `release.yml` and `docs/releases/0-50.md`). Survey widely, not only Rails;
include what generalises to non-code teams' periodic reports. Recommend adopt / lift / ignore for
each, and whether one should replace part of our process (e.g. news fragments per item vs
deriving from commits). Focus: lift, replace.

## Plan

**Verdict.** Nothing to adopt, and nothing should replace the claim/evidence/reconcile spine: every
tool surveyed does one half. Fragment tools (towncrier, changesets, CPython's blurb) collect
authored claims and never look at what shipped; commit-derived tools (release-please,
semantic-release, git-cliff, Kubernetes' release-notes) render what shipped and never check it
against a plan. The two that come closest to reconciling are processes run by people: Kubernetes'
Enhancements team (KEPs tracked, then removed from the milestone when their code is not merged at
Code Freeze) and Rust's relnotes tracking issues. Jira and GitLab do a sliver in tools (done with
an open PR; a JSON evidence snapshot). Our item is already the fragment and the `Dsm-Item:`
trailer already the link, so news fragments would duplicate the item. What we lack, and should
lift: an authored user-facing note on the item (or "none"), the missing-trailer finding moved
from release time to commit time, a planned set at the window's start, a stored evidence
snapshot, and docs whose commands run as tests. Research, sources and the per-tool detail:
[the research](anfs-xhvlj-evaluate-changelog-release-notes-and.research.md).

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| News fragments (towncrier, changesets, blurb) | a file per change, `check` in CI | the item is the claim (2h75h step 1) | small | lift, not replace | the "note or none" field, not a second file |
| Note in the PR (Kubernetes) | `release-note` block, `NONE`, merge blocked | none | medium | lift | authored text beats an agent guessing from titles |
| Commit-derived (release-please, semantic-release, conventional commits) | type prefixes drive version and notes | trailers (2h75h step 2) | none | ignore | lockstep versions; subjects are for developers, not users |
| git-cliff | templated log, footer regex, `include_paths` | none (step 2 is the agent) | small | ignore | `git log --format='%(trailers:key=Dsm-Item)'` does it with no new tool |
| Lockstep (changesets fixed, Rails gems) | fixed groups bumped together | `release.yml`, lje1i | none | ignore | confirms our choice |
| Per-package CHANGELOG (Rails) | hand entry per gem, PR adds it | runtime, events only | small | ignore | derive per-package sections from trailers and paths |
| Release guide (Rails, CPython What's New) | hand-written per release | `docs/releases/0-50.md` | none | ignore | already ours |
| Tracking as source of truth (Rust relnotes) | issue holds the text; edits fed back | none | small | lift | an edit to the notes goes back to the item |
| Planned vs shipped (Kubernetes Enhancements) | tracked, at risk, removed at freeze | none: claim is only "done" | medium | lift | the axis a CEO's weekly report needs |
| Done but unmerged (Jira release page) | warnings: done with open PR | progress from git (dsm) | small | lift | a reconcile finding dsm can compute now |
| Evidence snapshot (GitLab) | JSON at release: milestones, issues, tests | none | small | lift | an audit record and the next window's start |
| Executable docs (rustdoc, Doc Detective) | examples run as tests | none | medium | lift | catches "documented but not built" before the agent reads |
| Code-coupled docs (Swimm) | docs name the code they cover; CI flags | 2h75h open Q3 | small | lift | answers Q3: pages declare their paths |
| Prose lint (Vale) | style rules in CI | none | none | ignore | style, not truth; the voice is AGENTS.md's |

## Ideas to lift

1. **A note on the item.** A `## Release note` section (or `note: none`) written when the item is
   done, as Kubernetes' block and towncrier's fragment are written with the change. Step 4 quotes
   it; an item done without one, in a repo that ships, is a reconcile finding. Lands: dsm FORMAT
   (core), 2h75h step 1.
2. **Missing trailer at commit time.** "Evidence with no item" found when it is made, as
   `towncrier check` and Kubernetes' do-not-merge label do: a governed repo's pre-push (or the
   guard) refuses or warns on a commit with no `Dsm-Item:`. lje1i: "a rule that can be a check
   becomes one". Lands: agm's guard or anfs-dev's pre-push hook.
3. **Planned set at the window's start.** The items targeted for a release (or a week) recorded at
   cut; reconcile reports planned/shipped/slipped, as the Enhancements team does. Lands: 2h75h
   step 1, lje1i step 1.
4. **Edits flow back.** A wording fix in the release notes is made in the item's note, then
   rendered again (Rust). Lands: 2h75h step 4.
5. **Evidence snapshot.** The reconciled facts (items, commits, findings, checks run) written as a
   JSON beside the report, as GitLab's release evidence; its end commit is the next window's start.
   Lands: 2h75h open Q2.
6. **Docs run as tests.** The shell blocks in core/docs and the READMEs run (or are at least
   checked against `--help`) in a bats file, as rustdoc runs examples. Doc Detective is AGPL:
   ideas only. Lands: core tests, lje1i step 3.
7. **Pages declare their paths.** A docs page names the paths it covers in front matter; reconcile
   reads it, the agent derives the rest (Swimm; proprietary, ideas only). Lands: 2h75h open Q3.
8. **"Done but not merged"** (Jira): an item `done` whose progress is `active`. Lands: dsm lint.

**Our distinct ground**: one process for release notes and a department's weekly report; the
record store and the evidence in git, read by the same tool; a roll-up through child spaces. No
project surveyed does the docs-against-code direction ("documented but not built") as a filed
finding. **Behind**: no authored user-facing text per change; findings only at release time; no
planned set, so no "slipped".

**Risks.** Authored notes are one more thing to forget: only enforceable if idea 2's check and
lint carry it. A refusing pre-push on a missing trailer blocks quick fixes: warn first. Executable
docs need a temp HOME and must not touch the live system (brief-common's rules). Lifting ideas
only: no code taken (Doc Detective AGPL, Swimm proprietary).

**Needs the person:**

1. Keep deriving notes from items and trailers, with no separate news fragments? Recommendation:
   yes; the item is the fragment.
2. Add a `## Release note` section (or `note: none`) to items, required when done in a shipping
   repo (idea 1)? Options: required / optional / no. Recommendation: required, warn-only in lint.
3. Find missing `Dsm-Item:` trailers at push time in governed repos (idea 2)? Options: warn /
   refuse / release-time only. Recommendation: warn now, refuse after 0.51.
4. Record a planned set at each report's start, so reports show planned/shipped/slipped (idea 3)?
   Recommendation: yes, for releases and weekly reports alike.
5. Answer 2h75h's open questions with these: Q1 a release waits on blocking findings, a weekly
   report lists them; Q2 a tag plus the evidence snapshot (idea 5); Q3 pages declare their paths,
   the agent derives the rest (idea 7)? Recommendation: yes.
6. Docs run as tests, starting with core/docs' shell blocks checked against `--help` (idea 6)?
   Recommendation: yes, before 0.51.

**Follow-ups proposed** (not filed): plan, dsm: the note section and the done-unmerged lint;
task, agm: the trailer warning on push; plan, report: planned set and evidence snapshot in the
release format; task, audit: a docs-commands bats file in core.

**Follow**: none worth a news line; towncrier and Kubernetes' release-notes are stable, settled
practice.

**Sources**: in [the research](anfs-xhvlj-evaluate-changelog-release-notes-and.research.md).
