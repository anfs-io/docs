---
type: item
id: anfs-ha6fp
title: "Evaluate: chorus vs Spec Kit, Backlog.md, beads, Linear, again (gaps, compatibility, deps)"
kind: plan
state: draft
unit: chorus
needs: person
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T20:34:06+08:00"}
refs:
  - {store: vl3fvukzbv, id: notes/doc-structure-review.md}
  - anfs-941c
  - anfs-9lut
  - anfs-s148
---

# Evaluate: chorus vs Spec Kit, Backlog.md, beads, Linear, again (gaps, compatibility, deps)

## Spec

The person, 2026-12-19: re-evaluate chorus as it now stands against the tools it was designed to
stay compatible with (FORMAT.md 6, from the original evaluation
[notes/doc-structure-review.md](../notes/doc-structure-review.md), 2026-12-15): where it hits and
misses, the gaps ("beads' dependency graphs on tickets" in particular: `after:`, blocked-by, the
ready queue; is a graph view, a critical path or a `ready` computation worth having), where chorus
is ahead, compatibility as it stands, and per tool adopt, integrate, lift or ignore.
Focus: gaps, lift, incorporate. The research, with the numbers and sources:
[anfs-ha6fp-evaluate-chorus-vs-spec-kit-backlog-md.research.md](anfs-ha6fp-evaluate-chorus-vs-spec-kit-backlog-md.research.md).

## Plan

**Verdict.** Nothing to adopt, and format 2.3 needs no redesign: every concept the tools added
since 2026-12-15 already has a place in it, or a derived equivalent that is better (progress from
trailers beats beads' PR gates and Backlog.md's written history). But chorus is now **behind on
the dependency graph**: beads, Backlog.md 2.0 and Kiro all derive what can start from the
dependencies, and chorus does not. 18 of this store's 123 `ready` items wait on an open item, 3
`done` items have an open `after`, and nothing shows either. Lift that (a derived blocked flag, a
startable queue, cycle and done-but-blocked lint, a text and Mermaid graph, depth and "unblocks N";
no duration-based critical path). Keep compatibility as a format rule and refresh FORMAT 6, but
build no adapter until a project brings a tool: Backlog.md broke its format today (2.0) and beads'
JSON changes at 2.0. If one adapter is ever built, beads export first: beads now syncs Linear,
GitHub and Jira itself.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Ready queue | beads `bd ready`; Backlog.md `--ready` | `state: ready` written; nothing reads `after` (chorus, plan 07 `chorus next` unbuilt) | large | lift | 1 in 7 "ready" items here is blocked |
| Graph view | `bd graph` layers, `dep tree --format mermaid`; Backlog.md Flow; Kiro waves | Blocked by / Blocks links on the item page (anfs-skck) | medium | lift | text and Mermaid; layers show what runs in parallel |
| Critical path | Backlog.md depth and `downstreamCount`; none weighted | none | small | lift (depth, unblocks N only) | no estimates in chorus; weighting would be invented |
| Graph lint | beads refuses cycles at write | `[lint: ref]`, `[lint: blocked]` | small | lift | no cycle check; done-with-open-after unflagged |
| Cross-store deps | beads `external:<project>:<capability>` | `after` same store; refs across stores (anfs-ivt4w) | medium | lift | the org tree makes it the next need |
| Claims | beads `--claim` leases; Backlog.md `--take-over` | `assignee` field (anfs-s148 T007) | medium | lift (as planned) | parallel agents |
| Q&A | Backlog.md inbox, ask/answer, promote-answer to ADR | sidecar, typed, events, wait (anfs-nvjor; anfs-hzhgq) | none; we are ahead on typing | lift promote-answer | an answer that decides should land as `D<n>` or an ADR |
| Status | written (all but Linear sessions) | derived from git (FORMAT 7) | ahead | keep | |
| Governance | none gate | hooks block default-branch edits | ahead | keep | |
| Org | Backlog.md flat workspaces; beads rigs | store tree, refs, register, RACI (anfs-49apq..kkeka) | ahead | keep | no peer has a register |
| Harness breadth | beads ~20, Spec Kit many | 3 (Claude Code, OpenCode, Pi) | medium | watch | add when a harness is used |
| Adapters | beads syncs 6 trackers; Spec Kit extensions mirror Linear, Jira | none (anfs-941c, anfs-9lut) | by design | integrate on demand | decision 17; formats churning |

**Ideas to lift**, each landing in chorus (stack/chorus, FORMAT.md):

1. **Derived `blocked`** (`blocked_by`: the open items of its `after`; a missing or ambiguous id is
   never satisfied) in `list`/`show --json`, the index, the ui's List and Board; `--unblocked`. From
   beads and Backlog.md.
2. **`chorus next`**: startable items (ready, not blocked), by priority, then by how much each
   unblocks. Plan 07 of units/chorus.md; replaces "pick from `--state ready`".
3. **`[lint: cycle]`** (error) and **`[lint: after]`** (warning: a done item with an open `after`).
4. **`chorus graph [<id>|--unit u] [--mermaid]`** and the tree both ways in `chorus show`: direct
   and transitive, `(cycle)` marks, layers; the ui renders the Mermaid on the item and unit pages.
5. **Depth and unblocks N** as derived keys (Backlog.md's step and downstreamCount): no Gantt.
6. **Cross-store `after`** through 2.11's references, read from the other store's index.
7. **Promote an answer**: `chorus answer ... --decide` writes the answer as a unit's `D<n>` (or an
   ADR) and links the question (Backlog.md's promote-answer). For anfs-hzhgq.
8. **Claim leases** stay anfs-s148 T007, unchanged.

**Our distinct ground**: progress derived from git, with `done` refused while unmerged; the guard
that blocks an agent's edit on a default branch; the store tree with read-up, `{store, id}`
references and backlinks; the register with RACI and computed statuses; typed Q&A with events and
`wait`; typed documents with lifecycles; one FTS5 search over work, documents, questions, commits
and events. **Behind**: the dependency graph (above), claims, harness breadth, a terminal board,
and ecosystem (Spec Kit's 219 extensions, beads' trackers).

**Risks.** Building adapters now: maintenance against formats that changed this week. Not building
the ready queue: agents keep starting blocked work, and the person's Board shows it as ready.
Cross-store `after` reads another store's index: a store not cloned here must read as blocked, not
as satisfied. Unsure: beads' 2.0 date; Linear's relation semantics (its docs page returned 404;
taken from search results).

**Needs the person:**

1. Build the derived ready queue now (ideas 1-3: `blocked`, `chorus next`, the two lint rules), as
   one plan item in chorus? Options: now; after the Q&A second pass (anfs-hzhgq); later.
   Recommendation: now; it is small and fixes 18 misleading `ready` items today.
2. The graph view (ideas 4-5): text and Mermaid in the CLI and the ui, depth and "unblocks N", and
   no duration-weighted critical path? Recommendation: yes, after 1.
3. Cross-store `after` (idea 6)? Recommendation: yes, after 1, before an organisation's second
   store depends on another.
4. Keep the compatibility goal as a format rule only: refresh FORMAT 6 for Backlog.md 2.0 and
   beads 1.4 (statuses, types, `completed/`, workspaces, `references`, Q&A, GitHub's
   `blockedBy`; OKF's `x-` naming), and build no adapter until a project adopts a tool (decision
   17, anfs-941c and anfs-9lut stay ideas)? Recommendation: yes.
5. If an adapter is ever wanted, beads export first, as the gateway to Linear, GitHub and Jira
   (beads syncs them), rather than a direct Linear adapter? Recommendation: yes.
6. Promote an answer to a decision (idea 7) folded into anfs-hzhgq? Recommendation: yes.
7. Linear: watch only (it is now an agent platform of its own: Linear Code, Workbench, Documents),
   no integration work? Recommendation: yes.

**Follow-ups proposed** (not filed):

- plan, chorus: the derived ready queue: `blocked`, `--unblocked`, `chorus next`, `[lint: cycle]`, `[lint: after]` (Q1).
- plan, chorus: `chorus graph` and the dependency tree in `show` and the ui, depth and unblocks N (Q2).
- plan, chorus: `after` across stores (Q3).
- task, chorus: FORMAT 6 refreshed for Backlog.md 2.0, beads 1.4, GitHub dependencies, OKF `x-` (Q4).
- task, chorus: a note on stderr when a multi-word `chorus search` phrase finds nothing (not a bug: one quoted argument is one FTS5 phrase, as documented).
- task, chorus: `chorus questions` reads the index (README's Questions row still says "the index once anfs-adru2 lands"; adru2 indexed the questions, `format/qa.sh` still reads the files).

**Follow** (for anfs-pu32, proposed): follow Backlog.md: convergent with chorus (Q&A inbox,
workspaces, CLI over MCP); watch its 2.x format and Flow.

**Sources**: in the research attachment (read 2026-12-19).

**Decided:** by the person (2026-12-19): yes to questions 1-8 as recommended. Built by anfs-ha6fp's follow-up agent: the derived ready queue (blocked, `chorus next`, cycle and after lint), the graph view, the empty-search hint, cross-store `after:`, FORMAT 6 updated (no adapters). beads export first if an adapter is ever wanted; Linear watched only. Promote-an-answer goes with anfs-hzhgq.
