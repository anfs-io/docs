---
type: item
id: anfs-l6q2n
title: "Evaluate: river's Quire contract against Backlog.md 2.1.1 and our code (critical)"
kind: plan
state: dropped
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-wlhl8]
name: trowel
created_at: "2026-12-28T16:16:58+08:00"
closed_at: "2026-12-28T16:38:29+08:00"
generated: {by: claude-code, at: "2026-12-28T16:12:17+08:00"}
---

# Evaluate: river's Quire contract against Backlog.md 2.1.1 and our code (critical)

**Verdict: go narrower.** No-go on phase 1, Backlog.md as a live task backend: by river's own rule
("a format that cannot hold the core is no task backend", Q2) it is not one, since its ids are
reused, renamed and renumbered by design. Go on two narrow things: Quire written down as the item
model (small, worth it alone), and Backlog.md reached by `wim export|import`. The contract, its
capabilities and the id pattern wait for a remote system with a named user (Jira), with that
system's own critical eval first. Evidence, cited file and line: the
[research](anfs-l6q2n-evaluate-river-s-quire-contract-against.research.md).

## Spec

The person, 2026-12-28 (lamb's log): "assign an agent to do a critical evaluation, really looking
at it in detail with the proposed Quire format, looking at the details of backlog.md ... Is this
really a thing we're talking about, or is this crazy ... I want him to be very critical and tough
on the eval." Focus: replace (gate A for [river (anfs-wlhl8)](anfs-wlhl8-wim-s-task-contract-capabilities.md)).
Read only: Backlog.md 2.1.1's source and `git log`, never run; kernel 5f02bda4; the store.

## Plan

**The three strongest reasons**

1. **Ids** (research 1, 2). A deleted task's id goes to the next task (`CLI-INSTRUCTIONS.md:180`,
   `:198`); `doctor --fix` gives a colliding task a new id (`:200`; a 1,134-line repair module, 55
   commits on duplicate ids); drafts change id on promotion; ids are upper case and subtasks dotted
   (151 of Backlog.md's own 1,188 records), and dsm reads `<id>.` as an attachment (`format.sh:205`).
   River guards only wim's writes (Q11, "wim never makes drafts"), but B8's whole point is the person
   in Backlog.md's ui, which does all three. Then a `Dsm-Item: TASK-12` counts for the wrong task,
   and nothing says so. Making ids a store's pattern touches about 45 code sites in dsm, wim, rsm,
   agm and two Ruby apps (river: 4-6 days).
2. **Conformance by blob** (research 3). In our store 440 of 535 open items are draft and 601 of
   990 are plans or ideas. On Backlog.md both live in the extension, which its JSON, terminal ui and
   browser never show. Its task view gives its own blocks, not our `## Spec` and `## Plan` (*unsure*:
   not run). The person sees To Do tasks with a title. In the other direction a real Backlog.md
   project (its own: acceptance criteria on 82% of tasks, Definition of Done 65%, final summary 61%,
   subtasks 13%) uses fields Quire does not have. The "union" is one way, and gate B never tests a
   Backlog.md user's project.
3. **Fragility** (research 5). 71 releases in 2026, nine in the last nine days; one author made 500
   of the last 527 commits. In those nine days: 2.0 moved folders and rewrote projects on first run;
   2.1.0 changed the questions block and the JSON schema; and the revision check behind river's
   `atomic` was added the day before 2.1.1 (657f8a0d). Nothing upstream tests key-keeping (305cf212).
   `operations.ts` took 52 commits in 90 days.

**The table**

| Area | They (Backlog.md 2.1.1) | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Quire's definition | n/a | FORMAT 2.3-2.5, 2.10; the sdk's `wim.item.show` schema (dsm, river) | small | **adopt** (ours) | Mostly written already; one source for the sdk and a remote backend |
| A live in-repo backend | its CLI, files, ui | river phase 1, spectrum (anfs-tm7x2) | large | **ignore** | Breaks the id core; the blob; weekly churn |
| Export and import | its files | spectrum's second half | medium | **integrate** | One-way each time; the adoption direction; no id work in dsm |
| Its terminal ui and board | the pull the person felt | emblem (anfs-hobec), elk (anfs-m8uj0) | medium | **lift** (ideas; MIT) | What the person liked, on our side |
| Remote contract (Jira) | n/a | river phase 2, moon (anfs-1edxb) | large | **watch** | Earns its keep only against a shared remote with a user |
| dsm's write boundary | n/a | river Q17 | small | **adopt** (ours) | Useful for dsmd, apart from backends |

**What river gets right, confirmed**: the key-keeping code (`frontmatter.ts:88-128`,
`serializer.ts:132`, `operations.ts:1150-1187`, `:1643-1655`); its test was deleted (305cf212); nine
releases in nine days; the extension never shows in its JSON; the revision is 12 hex of SHA-256; the
`<prefix>-*.md` glob; `autoCommit` off by default; risk 1 (the blob) and its "only B8 measures it".

**Refuted or optimistic** (research 4): blocked is **not** "the same as ours" (a dropped
dependency still blocks there, `CLI-INSTRUCTIONS.md:194`; it unblocks here, FORMAT 7.1);
`documentation` takes a path or URL, not only document ids (`cli.ts:1832`). Optimistic rows:
- The log loses its dates through the CLI (`cli.ts:3255`) and refuses `---` lines.
- Done and dropped tasks are read only to the CLI after cleanup (`CLI-INSTRUCTIONS.md:194-196`),
  so Q8 (c) cannot write to them.
- Questions have no withdrawn or discuss state.
- Every comment write collapses blank lines across the body (`structured-sections.ts:1423-1433`).
- Every id allocation runs `git fetch` by default (`backlog.ts:1416-1450`), so the network is in
  our write path.
- Lamb Q2's "union" is one way.
- Q11 cannot stop Backlog.md's own delete.
- B5's 1,009 items are 990 to wim.

**Gate B** (research 6): B1-B7 measure plumbing and can all pass by blob; B8 alone measures value
and is not measurable. Missing: a real Backlog.md project, the next upstream release with no code
change, and an id deleted, recreated or renamed under an existing trailer.

**Effort** (research 7): the rows sum to 21-33 days, as river says. Missing from them: the reverse
mapping, the ui's facets, the grammar's copies outside dsm and wim, a package to pin a Bun binary,
a faithful fake `backlog`, and upkeep at about 1.4 releases a week. *Unsure*: 7-10 weeks, then upkeep.

**Risks of the narrower path**: export and import lose live two-way use (the one thing a live
backend gives); a Quire spec beside FORMAT.md can drift unless the schema is the one source; Jira
without a named installation is the same "maintenance with no user" FORMAT 6 warned of.

**Needs the person:** trowel Q1-Q8 (answer `y all`, or by number).

1. Gate A says no to phase 1: no live Backlog.md backend (river Q7-Q9, Q11 and gate B dropped).
   Rec: yes.
2. Spectrum narrowed to `wim export` and `wim import` for Backlog.md, import first. Its ids and
   types go into `alias` and the body, its checklists stay body blocks, and a report lists what was
   lost. Nothing changes in dsm's id grammar. Rec: yes.
3. Kelp's trial becomes the export (RWS's copy in Backlog.md's app, one way) plus an import of a
   copy of Backlog.md's own `backlog/` into a scratch store. Rec: yes.
4. River Q1-Q3 (Quire's definition, its core, binding to categories) done now, as the item model:
   one JSON Schema the sdk already has the shape of, FORMAT 2.3 pointing at it; no conformance
   suite until a second backend is real. Rec: yes.
5. River's contract, capabilities, extension, id pattern and remote errors (Q5, Q6, Q10, Q12-Q14,
   Q16) wait for a remote backend with a named user; then Jira gets its own critical eval first.
   Rec: yes.
6. Any future backend's gate adds a real project of that tool, the next upstream release with no
   code change, and id reuse and rename under a trailer; a person's click-through never stands
   alone. Rec: yes.
7. FORMAT 6's rule ("no adapter until a project adopts a tool") restored for formats in the
   repository; lamb's reversal kept for remote systems only. Rec: yes.
8. River Q4 (wim fronts questions and attachments) and Q17 (dsm's write boundary): Q4 deferred
   (no second backend needs it), Q17 its own small task under dsm. Rec: yes.

**Follow-ups proposed** (not filed): task, dsm: dsm's write boundary and its ratchet (river Q17);
plan, dsm: rewrite spectrum to export and import; task, dsm: rewrite kelp to the one-way trial;
idea, dsm: moon's Jira eval when an installation is named.

**Follow** (for anfs-pu32, proposed): Backlog.md stays on the follow list: its task file's blocks,
its folders and its id rules on each release, for the export and import.

**Sources**: the research's list (read 2026-12-28).

## Log

### 2026-12-28

- state: draft → dropped (claude-code): dropped (the person, 2026-12-28): task backends for Backlog.md and Jira closed after trowel's (anfs-l6q2n) critical eval; the Quire idea goes on in an item of its own
