---
type: document
kind: research
created_at: "2026-12-19T20:36:41+08:00"
description: "Format 2.3 still holds every tool's data and needs no redesign, but two of the tools changed their formats in four days (Backlog.md 2.0, beads 1.4) and chorus is now behind on one thing all the local tools have: a ready queue and a dependency view derived from after:. Build that; keep the adapters on demand."
generated: {by: claude-code, at: "2026-12-19T20:34:09+08:00"}
---

# Research: chorus vs Spec Kit, Backlog.md, beads, Linear, again (2026-12-19)

For [anfs-ha6fp](anfs-ha6fp-evaluate-chorus-vs-spec-kit-backlog-md.md). The baseline is the
original evaluation, [records/2wtwf4lucb-doc-structure-review.md](2wtwf4lucb-doc-structure-review.md) (2026-12-15:
sections 4.2 spec-kit and Kiro, 4.3 MADR, 4.5 beads and Backlog.md, 4.6 GitHub and Linear, 4.1 OKF;
recommendation 0 and the format 2 decision), and what came of it: FORMAT.md 6 (the mapping) and
6.1 (GitHub issue forms), anfs-941c and anfs-9lut (adapters, not built: decision 17 in
`records/mwuwe6que9-chorus.md`), anfs-aq89's section 3.2 (beads gates and claims) and anfs-s148 T007 (typed
waits, claim leases).

Our side, read today: FORMAT.md 2.3 in full; stack/chorus README (0.29.1); the built items
anfs-49apq, hw0r8, ivt4w, zil8n, kkeka (the store tree, read-up, refs, the register, the LGAT
fixture), anfs-nvjor (Q&A; anfs-hzhgq is its draft second pass), anfs-adru2 and anfs-yntw1 (the
index, search), anfs-v19zc (documents), anfs-skck (the ui); the org design anfs-ici0c; chorus's
lib (`format/format.sh`, `format/write.sh`, `index/index.sh`, `ui/`). Theirs: shallow clones of
each repository (read, nothing installed or run), the GitHub API, and the vendors' pages; sources
at the end.

## 1. What changed since 2026-12-15

| Tool | Then (FORMAT 6, read 2026-12-15) | Now (2026-12-19) |
|---|---|---|
| **Backlog.md** (MIT, TypeScript, 7.8k stars) | 1.57, MCP server, `backlog/tasks/`, `project:` a field | **2.0.0 released today**: the MCP server removed (agents use the CLI and `backlog agent-instructions`, which writes a managed block in AGENTS.md and CLAUDE.md); **multi-repo workspaces** (a project per folder, `--project`; the old `project:` became a label); `completed/` beside `archive/`; a **"Waiting for you" inbox with `task ask` / `answer` / `promote-answer`** (a question's answer promoted to an ADR); **Dependency Flow and `--ready`**; a derived dependency graph in every task view; claims by assignee with `--take-over`; `field_updated_at` and `workflow_history` in front matter; `references`, `modified_files`, `type`; JSON schema 2 (`schemaVersion`, `kind`); `## Questions & answers` and `<!-- SECTION:...:BEGIN -->` markers in the body. Daily commits; ids `BACK-1002` (prefix + a counter) |
| **beads** (MIT, Go, 29.7k stars, 1,903 open issues) | 1.3/1.4-rc, Dolt, hash ids | 1.4.0 (2026-12-10), 1.4.1-rc.2 today. Same model. New or newly documented: lease TTLs on claims (`--ttl`, `bd reclaim --dry-run`), BDP (an experimental protocol on `bd serve` / `bd connect`), a JSON envelope (default in 2.0), **two-way sync with Linear, GitHub, GitLab, Jira, Notion and Azure DevOps** (`bd linear sync --pull/--push`, relations as dependencies), an Obsidian export, ~20 harness integrations. Statuses now `open, in_progress, blocked, deferred, closed, pinned, hooked`; types add `spike, story, milestone, decision, gate, message, molecule` |
| **Spec Kit** (MIT, Python, 156k stars) | spec/plan/tasks per feature | 1.5.1 (2026-12-15), a release every few days. **The file format is unchanged** (`specs/NNN-feature/{spec,plan,tasks}.md`, `**Status**: Draft`, `T001 [P] [US1]`). It has become a platform: extensions (5 core, 219 community, among them **Linear and Jira mirrors**: a spec an issue, a task phase a sub-issue), presets (governance packs), workflows, hooks, `converge` (append unbuilt work to tasks.md), `checklist`, an experimental read-only MCP server, `specify artifact` (JSON only) |
| **Linear** (proprietary SaaS) | Issues, Projects, agent sessions, delegation | Moving into agents' work itself: **Linear Documents** (2026-12-03), Automations (were Loops), MCP limited per team, **Workbench** and **Linear Code** (issues to PRs by its own cloud agent, 2026-12-17), durable readable ids for projects and initiatives (2026-09-24). Agent sessions' state still **derived from the agent's last activity**, never written. Relations unchanged: blocks, blocked by, related, duplicate |
| **OKF** (Apache-2.0) | v0.3 | still v0.3 (last commit 2026-12-09). It asks for extension keys as `x-<producer>-<name>`; FORMAT 2.9.2 says `x-<name>` |
| **GitHub Issues** | sub-issues, types, issue fields | **issue dependencies** (blocked by, blocking; `gh issue create --blocked-by`, `view --json blockedBy,blocking`); 6.1's forms carry no `after` |
| **Kiro** | requirements, design, tasks; steering | adds `bugfix.md` specs; "run all tasks" builds a dependency graph from tasks.md and runs it in **waves** (wave 1 no dependencies; a wave's tasks concurrently) |

MADR was not re-read: nothing in chorus depends on more than its front matter.

## 2. Concept by concept: hits and misses

| Concept | chorus 0.29 | Spec Kit | Backlog.md 2.0 | beads 1.4 | Linear | Verdict for chorus |
|---|---|---|---|---|---|---|
| Record of work | item, one file, kind plan/bug/idea/task | a feature folder | a task file | a Dolt row (JSONL export) | an Issue | **hit**: the same grain as Backlog.md, readable as Spec Kit's |
| Long spec | `## Spec`, `## Plan`, `## Tasks` in one file; attachments | three to six files | sections in one file | `description`, `design`, `acceptance_criteria` fields | description, Documents | **hit** |
| Id | `<prefix>-<base36>`, random, never changes | `NNN` (counter) | `PREFIX-n` (counter) | `<prefix>-<base36>` adaptive | `TEAM-n` | **hit** with beads; a counter elsewhere goes to `aka` |
| Status | `state` (intent) + progress from git | `**Status**:` prose | status, written; history in front matter | status, written; gates to bridge to git | workflow state; agent sessions derived | **ahead**: only chorus and Linear's sessions derive it |
| Dependencies | `after:` (same store), `blocks` derived, `**Blocked by:**` linted | phases, `[P]`, "depends on T012" in prose | `dependencies`, `--ready`, Flow, graph | typed edges, `ready`, `blocked`, `graph`, cycles refused, cross-rig | blocks / blocked by | **miss**: see 3 |
| Claim | `assignee`, a field | | assignee with a take-over check | atomic `--claim`, leases, heartbeat | assignee / delegate | **miss** (anfs-s148 T007) |
| Questions to the person | Q&A sidecar, typed (bool/select/multi/text), events, `wait`, ui panel and inbox | `clarify` (in chat) | **inbox, ask/answer in the body, promote an answer to an ADR** | `human` gate | elicitation activity | **hit**, convergent with Backlog.md; lift promote-answer |
| Decisions, documents | typed documents, ADR lifecycle, standards, units' `D<n>` | constitution | `decisions/`, `docs/` | `decision` issues | Documents | **ahead** on typing and lifecycle |
| Many repos | the store governs a space tree's repos | an extension | workspaces | routing, federation | teams | **hit** |
| Many stores, org | store tree, read up, `{store,id}` refs, backlinks, register with RACI | none | workspace = flat union | rigs, external deps by capability | workspace, teams | **ahead** |
| Guarding the agent | hooks block a default-branch edit (3 harnesses) | none | none | git hooks (export, not policy) | none | **ahead**: nobody else gates |
| Agent integration | brief at session start, skill, hooks, CLI `--json` | slash commands for many agents, MCP (read-only) | CLI + agent-instructions (dropped MCP) | `bd prime`, hooks, ~20 harnesses, MCP | MCP, agent API, own agent | **hit** in kind (Backlog.md dropping MCP for the CLI is our bet); **behind** in breadth (3 harnesses) |
| UI | anfs ui: list, board, search, docs, register, Q&A | none | web, TUI, static export | `bd serve` dashboard | the product | behind Linear and Backlog.md (no TUI, no flow view); fine for the person |
| Search | FTS5 over items, docs, Q&A, commits, events, across stores | none | `backlog search` | `bd search` | yes | **ahead** on scope |

## 3. The dependency graph (the person's question)

**What chorus has.** `after: [ids]` on an item (FORMAT 2.3), checked to resolve (`[lint: ref]`) and
not to name itself (`chorus set`); `blocks`, its inverse, derived (`chorus list --json`, the item
page's Blocked by / Blocks); `**Blocked by:**` must agree with `after` (`[lint: blocked]`).
**"Ready" is not computed**: `state: ready` is written intent ("specified, may start"), and nothing
reads `after` to say whether the item can start. `chorus next` was planned (records/mwuwe6que9-chorus.md plan
07) and not built.

**What that costs today, measured on this store** (625 items, 77 with `after:`):

- 123 items are `ready`; **18 of them wait on an item that is not done** (anfs-0pj3 on anfs-dnae,
  anfs-ak26 on anfs-xd44 and anfs-vkl9, anfs-f03d on anfs-6gjf, ...). An agent picking "ready" work
  from `chorus list --state ready` picks one of those one time in seven.
- 3 items are `done` while an item in their `after` is not (anfs-3n6zd, anfs-n5llj, anfs-r353):
  nothing flags it.
- The longest open chain is 9 deep (ending at anfs-1wpy); nothing shows it.
- No cycles today, but nothing would refuse one.
- `after` cannot name an item of another store (`chorus set` takes the source's items only), though
  the store tree (anfs-hw0r8) and refs (anfs-ivt4w) make "tech's item waits for marketing's" the
  first cross-store dependency an organisation will want. beads has this (`external:<project>:<capability>`).

**What the others compute.** beads: `bd ready` (open, every blocking edge closed), `bd blocked`,
`bd dep tree --direction up|down|both --format mermaid`, `bd graph` in layers (layer 0 can start;
a layer's issues can run in parallel), cycles refused at write, typed edges (blocking:
`blocks`, `parent-child`, `conditional-blocks`, `waits-for`; annotations: `related`,
`discovered-from`, `supersedes`, ...), gates (a PR merged, CI passed, a timer, a human).
Backlog.md 2.0: `--ready`, `task flow` (each task's *step*, the longest remaining path to it;
`downstreamCount`, how much finishing it unblocks; a recommended next task), the graph in every
task view with `(cycle)` and `(shown above)` marks, unknown and ambiguous ids never counted as
done. Kiro: waves. Linear and GitHub: a blocked flag, no queue.

**Worth having, and what not:**

1. **A derived ready queue: yes, first.** An item is *startable* when its state is `ready` and every
   item in its `after` is `done` or `dropped` (a missing or ambiguous id is never satisfied:
   Backlog.md's rule). Derived, never written, like progress; the word must not be `ready` again
   (it is a state already): `blocked` as a derived key beside `progress` (`blocked_by`: the open
   ones), `chorus list --unblocked` (or `--blocked`), and `chorus next` as the ordered queue
   (unblocked, by priority, then what it unblocks). The index makes it one SQL query; the ui's
   List and Board mark blocked rows and the Board's Ready column leaves them out. Small: the
   blocks map exists (`_fmt_blocks`), it is a join and a flag.
2. **Lint for the graph: yes.** `[lint: cycle]` an error; `[lint: after]` a warning on a `done` item
   whose `after` holds an open item (the 3 above). Small.
3. **A graph view: yes, as text and Mermaid, not a canvas.** `chorus show <id>` gains the tree both
   ways (Backlog.md's layout: direct and transitive, `N direct, M total`); `chorus graph [<id>|--unit
   u] [--mermaid]` prints layers (beads' layers, Kiro's waves: what can run in parallel). The ui's
   item page renders the Mermaid (the person prefers open formats), and a unit page its layers.
   Small to medium.
4. **Critical path: only the cheap one.** Chorus has no estimates, so a duration-weighted critical
   path would be invented numbers. What is honest and useful is Backlog.md's: each open item's
   *depth* (the longest chain of open items before it) and *unblocks N* (how many open items wait
   on it, transitively). "Unblocks N" is the better priority signal for `chorus next`. Not a Gantt.
5. **Cross-store `after`: yes, after 1.** Let `after` take a reference (`<store id>:<id>` or an id
   whose prefix is another store's, 2.11's resolution); startable reads that store's index
   (already ATTACHed for backlinks); an unreachable store is "not satisfied", as in beads. Medium.
6. **Typed edges: no.** `related` is a prose id or `refs:`; `supersedes` exists for documents;
   `parent-child` is a unit, or a plan's `## Tasks`. One edge type (`after`) plus refs is enough;
   beads' nine types serve its swarm molecules, which we do not have.
7. **Gates: mostly no, we have the better answer.** beads needs `gh:pr` gates because closing a bead
   does not mean the code merged; chorus derives merged from trailers and refuses `done` while
   unmerged (`[lint: unmerged]`). What is left (CI passed, a time, another store's item) is
   anfs-s148 T007's typed waits; cross-store `after` (5) covers the commonest.
8. **Task-level dependencies inside a plan** (`T014 ... depends on T012`, Spec Kit): no; `[P]` is
   enough, as now.

## 4. Compatibility as it stands (FORMAT 6)

Nothing is built, so today nothing maps to or from chorus by a command; the question is whether a
mapping would still be one to one.

- **beads: still close, with drift.** The id shape matches. FORMAT 6's state row is short:
  beads also has `in_progress`, `blocked`, `pinned`, `hooked` (read as progress, or ignored), and
  new types (`spike`, `story`, `milestone`, `decision`, `gate`): an import maps `spike` to idea,
  `story` to plan, `decision` to a document, skips `gate`, `message`, `molecule`. Our `after` is its
  `blocks`; its other edge types are lost one way. Its JSON changes shape at 2.0 (the envelope).
  New since: beads syncs Linear, GitHub, Jira, Notion and Azure DevOps both ways, so **a beads
  export is a gateway to all of them**.
- **Backlog.md: drifted most, today.** The task file still maps (front matter and sections), but
  2.0 renamed and added: `completed/` (done) and `archive/` (dropped), workspaces (a project per
  folder: a store, not a label), `references` (our `refs`), `modified_files` and
  `workflow_history` (ours from git: dropped on import), `field_updated_at`, `type`, the SECTION
  markers, and `## Questions & answers` (text Q&A in the body: maps to our sidecar as `text`
  questions; ours of `bool`/`select` go back as text). Its ids are counters, so our id cannot be
  its id (FORMAT 6 already says "kept in `aka`"). Milestones are files now (`milestones/m-6 - ....md`).
  FORMAT 6's row still says `project`-less `backlog/tasks/`; it needs the 2.0 layout.
- **Spec Kit: unchanged, and lossy as before.** A plan item to `specs/NNN-feature/` and back
  works for spec, plan and tasks; Spec Kit has no state but a prose `Status`, no ids beyond the
  folder number, and spreads a plan over research.md, data-model.md and contracts/ (our
  attachments). The way it now reaches trackers is an extension (Linear, Jira mirrors), not a file.
- **Linear: unchanged in shape**, larger in scope: Documents now take our notes and guides; agent
  sessions and Linear Code compete with anfs's own dispatch rather than feed it. A direct adapter
  means OAuth, GraphQL, rate limits (429s since 2026-11-05) and two-way conflict handling; through
  beads, none of that is ours.
- **GitHub (6.1):** the forms do not carry dependencies; `blockedBy` from `gh issue view --json`
  maps to `after` on `chorus import gh` (when built).
- **OKF:** holds; one nit (`x-<name>` vs OKF's SHOULD `x-<producer>-<name>`).

**Is the goal still worth it?** As a *format* constraint, yes, and it costs nothing: every time a
tool added something (Backlog.md's Q&A, its references, beads' claims), format 2.3 already had a
place for it or a better derived equivalent; FORMAT 6 needs a refresh, not a redesign. As
*adapters*, no, not now: no project here uses any of them (decision 17 stands), and the two that
store files changed their shapes inside four days (Backlog.md 2.0 is a breaking release; beads'
JSON changes at 2.0), so an adapter written today is maintenance with no user. The goal to keep is
"chorus can hold their data, and FORMAT 6 says how", checked when a project brings one.

## 5. Per tool: what to do, and what an adapter would cost

| Tool | Verdict | Why | Adapter cost (when wanted) |
|---|---|---|---|
| beads | **lift** now (ready, blocked, graph layers, cycle refusal, claim leases); **integrate later** by export only | the closest model, and the one with the dependency features we lack; its sync makes it the one adapter that reaches Linear, GitHub and Jira | export: `chorus list --json` + `show --json` sections to beads JSONL, `bd import` updates by id: ~1-2 days with tests. Import: ~2-3 days (types and statuses above, comments to `## Log`). Needs `bd` installed for the gateway |
| Backlog.md | **lift** now (Flow's depth and unblocks, `--ready`'s rule for unknown ids, promote-answer to a decision); **watch** its 2.x | convergent (Q&A inbox, workspaces, CLI over MCP); its files are the easiest to read | import/export of task files: ~2-3 days (SECTION markers, completed/archive, milestones files, Q&A as text); breaks with its format churn |
| Spec Kit | **lift** little (`converge`'s idea: what of a plan's Tasks is still unbuilt, against the code; already near `tasks_done`); **ignore** as a tracker | not a tracker; its format is stable but holds no state | export a plan item to `specs/NNN-feature/`: ~1 day; import: ~1-2 days, lossy |
| Linear | **watch**; **integrate only through beads** if a client needs it | proprietary, hosted, now an agent platform of its own; derived session state confirms our rule | direct two-way: ~1-2 weeks (OAuth, GraphQL, conflicts, a secret through fnox); through beads: the beads export plus `bd linear sync` |
| GitHub Issues | **integrate** when `chorus import gh` is built: add `blockedBy` → `after` | dependencies are GA; the forms exist | small, inside the planned import |
| Kiro | **lift** the word: waves = layers | the same graph idea, a third time | none |
| OKF | keep borrowing; fix the `x-` nit | stable | none |

## 6. On the search question

`chorus search "spec kit backlog.md beads" --here` printing nothing is **correct, not a bug**: the
quoted string is one argument, and one argument is one FTS5 phrase ("Each word is looked for as
written ... all of them", `chorus help search`; README, "The stores above"), so it asked for the
four words in that order, which no record has. Unquoted (`chorus search spec kit backlog.md beads
--here`) it is AND of four phrases and finds anfs-941c, the review, the unit and commit 2b90154.
The ui splits the box's words itself (`ChorusUi.search_words`), so it is not affected. What is
weak is the silence: an empty result for a multi-word phrase could say on stderr "searched as one
phrase: unquote for every word" (proposed as a follow-up, not filed: not a bug).

## Sources (read 2026-12-19)

- Backlog.md: https://github.com/MrLesk/Backlog.md (README.md, MIGRATING-TO-2.0.md,
  CLI-INSTRUCTIONS.md, src/core/task-flow.ts, src/markdown/structured-sections.ts and
  task-questions.ts, backlog/tasks/); releases via api.github.com (v2.0.0 2026-12-19T06:17Z).
- beads: https://github.com/gastownhall/beads (README.md, CHANGELOG.md, docs/core-concepts/
  dependencies.md and issues.md, docs/reference/json-schema.md, internal/types/types.go,
  cmd/bd/{ready,linear,github,jira,notion}.go); releases (v1.4.0 2026-12-10, v1.4.1-rc.2 2026-12-19).
- Spec Kit: https://github.com/github/spec-kit (CHANGELOG.md, templates/, templates/commands/
  converge.md, docs/overview/{artifacts,mcp}.md, extensions/catalog*.json); v1.5.1 2026-12-15.
- Linear: https://linear.app/changelog, https://linear.app/developers/agent-interaction; relation
  types from search results (the docs page https://linear.app/docs/issue-relations returned 404).
- GitHub: https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/creating-issue-dependencies
- Kiro: https://kiro.dev/docs/specs/ (page updated 2026-12-15).
- OKF: https://github.com/open-knowledge-format/open-knowledge-format (SPEC.md v0.3).
- Stars and licences from api.github.com/repos/<repo> (MIT for the three, Apache-2.0 for OKF).
