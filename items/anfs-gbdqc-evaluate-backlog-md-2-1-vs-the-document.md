---
type: item
id: anfs-gbdqc
title: "Evaluate: Backlog.md 2.1 vs the document store and the ui (incorporate, lift)"
kind: plan
state: draft
unit: ui
needs: person
alias: [lamb]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T07:58:12+08:00"}
---

# Evaluate: Backlog.md 2.1 vs the document store and the ui (incorporate, lift)

## Spec

The person, 2026-12-28: "have an agent eval on if we can use backlog.md with our doc store in its
present form", from https://github.com/MrLesk/Backlog.md and its own board
https://mrlesk.github.io/Backlog.md/backlog/#/tasks, with four ideas: (1) the person runs
Backlog.md pointing it at their space's docs repo; (2) embed Backlog.md in the anfs ui for one
space's tickets; (3) lift its ui wholesale into ours; (4) rewrite our ui in TypeScript, with
Backlog as an extension of a core also rewritten in TS. "The UI in the second link is really very
polished. they have stats. the tickets popover, etc. there is much we can lift from backlog.md even
if only just the UX." Focus: incorporate (ideas 1-4) and lift. The research, with the numbers and
sources: [anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.research.md](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.research.md).

## Plan

**Verdict.** None of the four ideas works with the document store as it is. Backlog.md 2.1 reads
only its own layout: counter ids (`TASK-<digits>`; 5 of our 965 ids would parse), fixed folders
(`tasks/`, `drafts/`, `completed/`, `archive/`), `<id> - <Title>.md` names, and its first command on
a repository without its data version rewrites the files and moves done tasks. An adapter can only
be a one-way copy, which also breaks with its format (JSON schema 2 to 3 in the nine days since
farmer). Embedding adds an unauthenticated write API behind our tailnet ui. Lifting the React ui
into Phlex is a rewrite, and a TypeScript rewrite of anfs is months against the person's defaults.
**Lift the UX instead**, into wim's ui plugin, CLI first: the side peek, a Stats page derived from
git, a Flow page, a Board with drag, lanes and question marks, a quick search.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Idea 1: run it on the store | its folders, counter ids, written history | items/, base36 ids, progress from git (dsm, FORMAT 7) | large | ignore (adapter: no) | cannot read our items; its upgrade rewrites them |
| Idea 2: embed it | Bun server, no auth, absolute paths | anfs/ui over the tailnet (ui) | large | ignore | needs idea 1's copy; an open write API |
| Idea 3: lift the ui whole | React 19 SPA, ~30k lines .tsx, MIT | Roda, Phlex, Turbo, Stimulus (ui) | large | lift designs; port charts (MIT) | a rewrite, and a second ui stack |
| Idea 4: TypeScript rewrite | TS on Bun, an app with no plugin API | ~94k lines bash, ~14k Ruby ui | not a goal | ignore | months; a fork that stops taking upstream |
| Side panel | task panel, shareable `?task=` | item page only (wim ui; xhlj option B unbuilt) | medium | lift | the person's "tickets popover" |
| Statistics | 5 tabs, heatmap, pace, lead time, unblockers | none | large | lift | ours from git: more honest |
| Flow | dependency order, ready now | `wim graph show` (CLI only) | small | lift | the CLI is built |
| Board | drag, lanes, `?` counts, live moves | columns, no drag (wim ui) | medium | lift | lanes by unit, then by epic (crag) |
| Search, keys | global dialog; `?`, copy menu | Search page; J/K, S, P, ⌘K, ⌘. | small | lift | |
| Milestones | cross-project, derived progress, lanes | crag's epic (drafted) | none | lift (lanes, pace) | same idea; our word is epic |
| Statuses | per project, done = the last | venture Q28; Q29 categories | none | keep | ours by category, theirs by position |
| `--revision` | edit refused if changed since read | none (wim) | small | lift | parallel agents |
| Format compatibility | 2.0 -> 2.1, JSON 3 | FORMAT 6, no adapter (farmer Q4) | by design | watch | keep FORMAT 6 current only |

**Ideas to lift** (L1-L10, where each lands; details in the research's part 8):

- L1. A side peek of an item on Items and Board, `?item=<id>` in the URL (wim's plugin).
- L2. `wim stats --json` (counts, blocked, waiting, unblockers, pace and lead time from trailers,
  activity from commits, old drafts), then a Stats page (wim's plugin; charts as Phlex SVG).
- L3. A store-wide Flow page over `wim graph show` (wim's plugin).
- L4. Board: drag to change state (`wim update` over RPC), lanes by unit (by epic after crag), the
  open-questions count on cards, a live update when the index changes.
- L5. A `/` quick search over `dsm search --json` in the ui's layout (ui core).
- L6. A `?` key overlay and a copy menu (id, branch, path, link) (ui core's keys, wim's plugin).
- L7. Waiting on you adds proposed ADRs and old drafts (wim and dsm plugins).
- L8. File overlap: items whose commits touch the same files, on Stats and as an agm warning.
- L9. `--revision` on `wim update` (wim).
- L10. Definition of Done as a transition guard: venture's items round (Q29), not its own item.

**Our distinct ground**: random ids that never collide across branches; progress, closed and
history derived from git, never written; states by category (Q29) rather than column position;
units and epics as two axes; the store tree with read-up and the register; typed Q&A; the guard
on default branches; the CLI-first rule with RPC under every page. **Behind**: statistics, the
side panel, the Board's interactions, a store-wide flow, ui polish in general.

**Risks.** Any adapter: their files and JSON changed twice in nine days; one maintainer (1,811 of
the commits; the next human 5). Embedding: its server's write API has no authentication, and its
Groma button installs software globally from the web page. Running it on the real repository: the
startup upgrade rewrites files and moves them. Unsure: whether a draft keeps its number when
promoted; how the SPA handles a non-numeric id in a snapshot (not run).

**Needs the person:**

1. Idea 1, run Backlog.md on a space's document store. Options: a) no, and no adapter (farmer
   Q4's rule stands); b) a one-way read-only copy, `wim export backlog <dir>`, to browse our items
  in its ui, ~2-3 days, breaking with each of its format changes; c) a two-way sync, ~1-2 weeks,
  fragile. Rec: a.
2. Idea 2, Backlog.md embedded in the anfs ui (iframe or proxy). Rec: no: it needs 1b or 1c, its
  write API is unauthenticated, and its paths cannot sit under ours.
3. Idea 3, its ui lifted wholesale. Options: a) no; take the designs, and port its small SVG chart
  components to Phlex with the MIT notice; b) mount its React ui as an island in anfs/ui. Rec: a.
4. Idea 4, the ui and the core rewritten in TypeScript with Backlog.md as an extension. Rec: no:
  it has no extension API (a fork), and the rewrite is months against Ruby, Roda, Phlex and bash.
5. File one plan in ui for wim's plugin, L1 and L4 (the side peek; Board drag, lanes by unit,
  open-questions counts, live updates), each write through `wim update` over RPC. Rec: yes.
6. File one plan in wim for L2 and L3: `wim stats --json` derived from git and the index,
  tested, then the Stats and Flow pages in wim's plugin. Rec: yes, after 5.
7. Fold epic lanes and epic progress (theirs: milestone lanes, pace) into crag and shale
  (anfs-n1et1), nothing new in the format. Rec: yes.
8. L5-L7 (quick search, the `?` overlay and copy menu, Waiting on you's additions) as one ui
  task. Rec: yes.
9. `wim update --revision` (L9) as a wim task. Rec: yes.
10. L8 (file overlap between items, an agm warning) as an idea in agm, not built yet. Rec: yes.
11. L10 (Definition of Done as a guard) carried into venture's items round with Q29. Rec: yes.

**Follow-ups proposed** (not filed):

- plan, ui: Items and Board, Backlog.md's interactions: the side peek, drag, lanes, `?` counts, live (Q5).
- plan, wim: `wim stats --json`, then the Stats and Flow pages (Q6).
- task, ui: `/` quick search, the keys overlay, the copy menu, Waiting on you's additions (Q8).
- task, wim: `--revision` on `wim update` (Q9).
- idea, agm: items whose commits touch the same files; warn when two jobs overlap (Q10).
- task, dsm: FORMAT 6's Backlog.md row for 2.1 (milestones files and links, JSON 3, `--revision`).

**Follow** (for anfs-pu32, proposed): follow Backlog.md: the closest peer in UX and in model
(Waiting for you, blocked and ready derived, cross-repo outcomes); watch its stats, board and format churn; one maintainer.

**Sources** (read 2026-12-28): the Backlog.md repository at 4c98c50 and its releases through
the GitHub API, the live board's HTML; listed in the research attachment.

## Log

### 2026-12-28

- Evaluated Backlog.md 2.1.1 (clone 4c98c50, GitHub API, the live board's HTML; nothing installed or run): none of the four ideas works with the store as it is; UX lifts L1-L10 proposed; Q1-11 for the person
