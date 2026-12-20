---
type: item
id: anfs-esvxe
title: "rsm: reports as source definitions, the reconcile process, scores and a judge, in core"
kind: plan
state: draft
unit: report
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T05:29:35+08:00"}
---
# rsm: reports as source definitions, the reconcile process, scores and a judge, in core

The person and Claude, 2026-12-20 to 21. Reports leave chorus for a new core tool, **rsm** (report
suite manager), beside dsm. This plan absorbs anfs-2h75h (reports by space, the process, scores),
anfs-xhvlj (release notes and docs drift) and anfs-koj0a (the judge); their decisions stand and
are not repeated here. The definition standard rsm follows is anfs-tq2dn.

## The boundary

**Decided:** (the person, 2026-12-21)

- chorus acts before and during the work (guard, brief, skip, harness hooks); dsm holds the record;
  rsm accounts for what happened afterwards. Reports move out of chorus.
- rsm is core. It depends on core only: dsm's formats and conventions (the store, the
  `Dsm-Item:` trailer, the store tree), git, and bus events (the core event spec). It never reads
  chorus. A fact a workflow wants reported, the workflow publishes as a dsm record or an event.
- rsm knows nothing of wsm's layout. It asks dsm for a space's subspaces and their reports
  (`depends: [dsm]`); dsm finds the stores from `space.yml`, as it already does.

## Definitions: `reports/` in a source

**Decided:** (the person, 2026-12-21)

1. A report is a source definition: `reports/<name>/report.md` (Markdown with front matter: the
   facts it reads, its audience, its checks, its rubric, its prompt), one folder per definition,
   flat. The folder can hold companions: a rubric, examples, the grades that calibrate the judge.
2. core ships `reports/` with rsm's standard definitions, all generic: none declares or implies a
   role. Expected: `weekly-summary`, `rollup` (a parent space's report over its subspaces'
   reports), `release-notes`, `digest` (for an agent starting work, from anfs-2h75h).
3. Opinionated or domain definitions (a finance report with cash runway) come from other sources:
   stack's `reports/`, a library repo, a space's own source. chorus distributes none; it may ship
   a workflow report (the guard report) that reads only what chorus publishes.
4. Same name in several sources: source priority decides. `from: <name>` extends a definition
   without forking it (pmm's convention). Small differences (schedule, audience, subspaces, extra
   sections) are parameters of the `reports:` entry, with no definition.
5. `rsm add <address>` installs one definition from a repo that is not a source, recorded with
   who asked, as psm does for skills (the shared engine, anfs-tq2dn).
6. An `rsm` skill teaches agents to write, run and review report definitions.

## A space's reports

- `space.yml`'s `reports:` (rsm's key) names the definitions that run in the space, their schedule,
  audience and whether they roll up. The repos a report reads are the space's `repositories` and
  `stores`, narrowed by the entry, never the guard's coverage.
- **The people of a space** (**Decided:** the person, 2026-12-21). `space.yml`'s `people:` (hrm's
  key, anfs-ox8dn; rsm, anfsd and the ui ask hrm) is a list of seats, each a role and a person, one of them
  marked `owner: true`, the seat accountable for the space:

  ```yaml
  people:
    - role: CEO
      person: jdoe        # an entry in the organisation's people directory
      owner: true
    - role: EA
      person: asmith
  ```

  A report's audience is a seat's role (`audience: EA`), the owner's when none is given; the
  report shows the role and the person's display name. The same `rollup` reads "for the CEO" in
  lgat and "for the lead" in cnfs. A space with no `people:` is addressed to its owner. A subspace
  is separate work (its own store, reports, guard); a member is another seat at the same work: an
  EA is a seat in the CEO's space, not a subspace. The owner is RACI's Accountable, as the
  register's notices use it. Agents are not seats: the coordinator acts for the owner seat
  (anfs-b5z1z), its run settings in `coordinator:`.
- **The people records** are hrm's (anfs-ox8dn): `people/<handle>/person.yml` in the organisation's root
  source, seen by its spaces: a person's handle, display name, identities, level and, later,
  contact. Real names live only in the organisation's private repo; core's docs and fixtures use
  made-up people. Tying it to the identity provider (authentik) comes later (anfs-zzmqe).
- Output: an ordinary document in the space's own docs store (Markdown with front matter: the
  front matter for agents, the body for people). The reports form the same tree as the spaces
  because each is filed where it was made.
- The window starts where the last report ended (its front matter records the end).
- Schedules run from anfsd's rules (core), not chorus's timer.

## What a report does (anfs-2h75h)

Claim (the store's items, decisions, drops), evidence (the commits by `Dsm-Item:`), reconcile
(each difference a finding with one fix; documented but not built files an item, never edits
code), write (for the audience). Whether a report waits for its findings is a setting. Docs pages
are found by the agent (a trial: misses counted). Counted scores in the front matter: claim
accuracy, docs accuracy, coverage, misses, findings weighted blocking or minor.

## The judge (anfs-koj0a)

A core judge contract: rsm runs whatever command a setting names, with the report, its facts and
the rubric; stack ships the adapters (an LLM judge, Jev). Core names no model, provider or
harness. Scores under `judged:` with the judge, model version and rubric version.

## From chorus

chorus's `report` verbs, `chorus timer`, `chorus.yml`'s `report:` and the formats in
`~/.local/lib/chorus/report/` move to rsm. The hard-coded kinds go: tech and summary become
generic definitions, direction (written for the CEO against DELIVERABLE.md) becomes a role-free
definition or an opinionated one outside core. **Decided:** (the person, 2026-12-21) a clean cut, no
aliases: `chorus report` and `chorus timer` go when rsm lands (no timer is installed on the dev
Mac and nothing outside chorus calls them). The docs that name them move to rsm: core's
`docs/guides/chorus.md` (its reports half; its chorus half arguably belongs in stack's docs), dsm's
FORMAT.md, the chorus skill. cnfs and the other hosts: their migration items say if they use it.

## Slices

1. rsm 0.1: the `reports/` definition type in core, `space.yml`'s `reports:`, the facts (ported
   from chorus's, with the repos from the space), writing to the store with the front matter, the
   counted scores, `rollup` through dsm; chorus's report verbs removed. Needs anfs-tq2dn's
   engine for slice 2, not for this one.
2. `from:`, `rsm add` by address, the rsm skill.
3. Schedules through anfsd's rules; the release-notes definition (the release plan's step 7,
   anfs-lje1i).
4. The judge contract and its stack adapters, once anfs-koj0a's recommendations are answered.

## Open, not decided

1. The people records' shape: now anfs-ox8dn (hrm), which owns `people/` and the `people:` seats.
2. Whether roles feed permissions (anfs-zzmqe); until then a seat's role is only a label.
3. The front matter's fields (anfs-2h75h's sketch is the starting point).
4. anfs-xhvlj's and anfs-koj0a's recommendations (the release-note section, the trailer check at
   push, the judge's calibration and model).
5. `anfs report` (bug reports) keeps its name, or becomes `anfs bug` now that reports are a tool.

## Slice 1: what was delivered (2026-12-21)

core e7650d6, stack 29e7948.

- core/rsm 0.50.0 (lockstep): `rsm list`, `show`, `space`, `facts`, `run`, `check`, `history`,
  `config`, with the topics `reports` and `narrative`. It sources dsm's library for the store, its
  repos (the space's tree and `stores.also`, narrowed by an entry's `repos:`, never the guard's) and
  the spaces below. It names no workflow tool and no harness.
- core's `reports/`: `weekly-summary`, `rollup`, `release-notes`, `digest`, none with a role (a test
  checks them against the layering ratchet's harness and stack-tool lists). `anfs_tool_dir rsm` is
  `reports`, and `anfs src` counts them. wsm's schema marks `reports:` as rsm's.
- The facts, the reconcile (claim, untrailered, unknown-item, undocumented, silent, and the
  narrative's own check findings), the counted scores and the report in the store's `reports/` with
  its front matter. The window chains from `window.to` (the time and each repo's commit). `rollup`
  reads the subspaces' reports' front matter and bodies.
- dsm's `[lint: field]` leaves a report's keys alone (FORMAT.md 2.9.2).
- chorus: `report`, `timer`, their library, settings and tests are gone; both commands exit 64 and
  point at rsm. `report.repos` is a `chorus lint` warning. post_install and post_remove remove the
  old timer and the `CHORUS_REPORT_*` settings. The skill, README and FORMAT.md say reports are rsm's;
  core's chorus guide lost its reports half to a new guide, docs/guides/reports.md.

### Proposals made while building it (the person's to confirm)

1. Front matter: `claims: {done, dropped, added, decisions}` in place of the sketch's `items` map,
   and `items:` holding the done and dropped ids, so dsm lists the report beside them.
2. dsm's `[lint: field]` skips a report's keys (they are the writing tool's), rather than a schema
   of rsm's in dsm.
3. With no `RSM_NARRATIVE`, rsm writes the counted sections itself. The setting has no default; a
   stack package with an agent would set it (none does yet).
4. Defaults: `waits: none`; severity `claim` blocking, every other check minor; `since: 7d`;
   `appendix: findings`; checks `[trace]` (weekly-summary adds `internals`).
5. `docs_accuracy` is null and `docs_checked` empty until the docs-checking step is built.
6. Misses: the previous report's window reconciled again now, compared with its recorded findings.
7. Settings: `RSM_NARRATIVE`, `RSM_NARRATIVE_TIMEOUT` (900), `RSM_RETRIES` (1), `RSM_PLAIN_WORDS`.
8. Files are `reports/<YYYY-MM-DD>THHMM-<entry>.md`; a run with the same end is 73 unless `-f`.
9. rsm is in neither `stacks/system` nor `ANFS_TOOLS` (nothing of it is installed from a source).

### Open points

1. Nothing sets `RSM_NARRATIVE` yet: chorus's old default (a headless agent) is gone with it, so
   reports have only the counted sections until a stack package provides a narrative command.
2. anfs-dev's docs `chorus.yml` still has `report.repos: [cnfs, anfs-dev/events]` (now a chorus
   lint warning). rsm reads only the space's repos and `stores.also`, so those two would need to be
   in `stores.also` (which also counts their commits for items) or an entry would need a way to add
   repos. Which one is the person's call.
3. anfs-dev's `space.yml` has no `reports:` entries yet.
4. Audience is the owner for every report until hrm's seats are read (slice 2).
5. `rsm list` and `show` resolve with resolve.sh directly, not through lib/anfs/definition.sh, which
   landed meanwhile; moving to it belongs with `from:` and `rsm add` in slice 2.
