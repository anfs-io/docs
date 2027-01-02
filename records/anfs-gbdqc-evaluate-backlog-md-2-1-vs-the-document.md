---
type: item
id: anfs-gbdqc
title: "Pluggable task backends: wim's contract; Quire (native) first, then Backlog.md, then Linear"
kind: plan
state: dropped
unit_id: 1y234rcrkc
name: lamb
created_at: "2026-12-28T08:01:59+08:00"
closed_at: "2026-12-28T16:37:57+08:00"
generated: {by: claude-code, at: "2026-12-28T07:58:12+08:00"}
---

# Pluggable task backends: wim's contract; Quire (native) first, then Backlog.md, then Linear

Re-scoped by the person (2026-12-28) from the Backlog.md evaluation: its Q1-Q11 are withdrawn,
unanswered, and replaced by the questions below. The evaluation stays as the research (parts 1-8);
the survey under this plan is its part 9: [the research](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.research.md).

## Spec

The person, 2026-12-28, first: "what would it take from our current store and way we write our
items/units/etc to be compatible with backlog.md so that if we started their app and pointed it at
our docs repo that it would 'just work'?" (no: its counter ids and fixed folders, research part 4).
Then the frame: "If we have a robust adapter type pattern or approach, that would allow a somewhat
pluggable experience from Markdown or Linear, etc. ... Our way of doing things could be the first
plugin. Their way of doing things could be the second plugin. If a new great tool comes on the
market, we could also adapt that. Through marketing we could team up with those projects and say,
'Hey, ANFS is a place where you can run markdown.md projects, no problem.' ... It just makes our
implementation more robust when we support an extendable platform." Then: "yes, re-scope lamb as
pluggable task backends", a placeholder brand for our own format ("yes, Quire for now"), and a
trial: RWS's small document store, converted, run in Backlog.md's app by the person, then through
anfs. The person liked Backlog.md's terminal ui.

## Where it sits (the coordinator's sketch, 2026-12-28, for the person before the questions)

Quire (placeholder) is our native task backend, the equivalent of Backlog.md, Linear and Jira: not
the document store, which keeps its own name (the person, 2026-12-28, correcting the coordinator). dsm keeps its wide remit and asks wim for
items; wim alone knows which task backend a store uses.

```mermaid
flowchart TB
  subgraph users["Consumers: only commands, never files"]
    ui["anfs ui<br/>dsm and wim plugins (RPC)"]
    agm["agm, anfsd"]
    agents["agents, the person (CLI)"]
  end
  subgraph store["The document store"]
    dsm["dsm, the document store manager<br/>layout, document types, index and search,<br/>refs, Q&A, glossaries, validate"]
    docs[("documents: glossaries, ADRs, guides,<br/>marketing, reports, research")]
    wim["wim, the work items manager<br/>the task contract: list, show, create, update;<br/>units, epics, the board"]
    dsm --- docs
  end
  subgraph backends["Task backends: one package each, meta.wim.backend"]
    native["Quire (placeholder), native<br/>items/ in the document store"]
    blmd["Backlog.md<br/>a project's backlog/, its CLI pinned"]
    linear["Linear (later)<br/>its API, the token in vsm"]
  end
  ui --> dsm
  ui --> wim
  agm --> wim
  agents --> dsm
  agents --> wim
  dsm -- "items: asks wim" --> wim
  wim --> native
  wim --> blmd
  wim --> linear
  wim -. "what a backend lacks (Q3):<br/>typed Q&A, aliases, attachments" .-> dsm
```

- **dsm** stays the document store's manager: every document type, the index across them (items
  included, read through wim), search, refs, Q&A and validation. It does not pick task backends.
- **wim** owns items and their contract; the store's `store.yml` names the task backend for its
  items (Q7), and wim dispatches to it.
- **Quire against Backlog.md**: one for one. Quire is wim's native task backend, as Backlog.md,
  Linear and Jira are others; the document store around it (documents, glossaries, Q&A, a tree of
  stores) is dsm's and is not Quire.

## Plan

**Headline.** anfs runs any task store through a **backend**: our own format is the first,
Backlog.md's `backlog/` the second, Linear a sketch. The seam is wim's command contract as it is
(cowbell's grammar, the SDK's typed results); nothing outside dsm and wim reads the files today, so
the work is inside them: move today's code behind the contract unchanged as backend 1, make dsm's
file readers consumers of the contract, then build Backlog.md as a package wrapping its pinned
CLI, as vsm's bitwarden wraps `bw`. This restores chorus's decision 2 ("nothing ... reads a
source's files directly: they ask the source"), which decision 17 deferred. We adopt none of
Backlog.md's ways: each backend keeps its format; anfs's tools see only the contract.

**The seam** (research 9.1). The contract: `wim [item] list|show|create|update|remove`, `wim log
create`, `wim graph show`, `wim next`, `wim count`, the unit, feature and decision nouns, `--json`;
RPC `wim.item.*`; events `item.*`. Already on it alone: the ui's wim and dsm plugins (RPC), agm,
cxm, rsm, vrm. Reading the native files instead, all inside dsm and wim: wim's own library (which
becomes backend 1); dsm's index (items, attachments and `.qa.yml` by path glob) with search and
counts over it; the Q&A sidecars (`dsm ask|answer|wait`, `dsm question`); references and
backlinks; `dsm show|list` of records; attachments (`dsm doc create --attach`); migrate; both
validates; and `path` in `--json` (concert Q10 keeps it for editors). Progress from trailers reads
git and needs only a resolvable id: already backend-independent.

**The common model**: id, title, kind, state with its Q29 category (open, active, done, dropped),
after, tags, priority, assignee, unit, epic, body, questions, log, refs, version (`wim update --if`'s
today), path (optional). Derived by wim for every backend: blocked, depth, unblocks, progress.
**Capabilities**, declared per backend: files (a path, prose edited by hand), typed questions,
units, epics, aliases, attachments, a commit per write, offline. The contract is the **union**, not
the intersection: a command says the capability it needs, the ui shows a facet only where it is
held, and what a backend lacks is kept by wim in the space's native store keyed `{store, id}`
(the overlay: typed questions, aliases, attachments), so no backend lowers the others.

**Backend 1, Quire (placeholder), native.** Today's format and code, in the wim package, moved
behind the contract with no change to any file. The name is unsettled (domain-modeling) and
crowded: Quire (quire.io) is a project-management SaaS (research 9.4).

**Backend 2, Backlog.md, a project's own `backlog/`, unchanged.** A package in extensions with
Backlog.md's CLI pinned to 2.1.x as a declared dependency and the backend in `lib/wim.d/backlog-md/`,
calling `backlog ... --json` (schema 3); its churn stays in this package. Its counter ids are the
items' ids; `Dsm-Item: TASK-12` on commits, qualified `<store>:TASK-12` when two stores share a
prefix (its default is `task`). Status by position maps to categories, `drafts/` to draft,
`archive/` to dropped, `dependencies` to after, `milestone` to epic (research 9.3). Its file moves,
`workflow_history` and prose Q&A stay its own. Tested with fixtures recorded from the pinned
version and a fake `backlog` on PATH, and the conformance suite every backend passes.

**Backend 3, Linear (sketch, to prove no file is in the contract).** Remote GraphQL; its token in
vsm, never a file; `TEAM-123` ids; its state types map onto Q29's categories one to one; projects
to epics, teams to units, comments to the log; no path, no commits, not offline: the capabilities
say so; webhooks to anfsd for its changes, the index as a cache.

**Where a backend lives.** A package, one per backend, declaring `meta.wim.backend` with its
capabilities and the version range it wraps (vsm's `meta.vsm.backend`, agm's harness adapters:
core discovers, never names). A store names its backend in its `store.yml` (true of the documents:
venture Q32's test); a project kept unchanged has no store.yml of ours, so the space's block names
it (and the backend may recognise its format). Concert Q9 holds: the package declares the type and
its place, the store only picks. References across backends stay `{store, id}` (FORMAT 2.11);
a store with no `.anfs/id` gets its store id from the space's block.

**The conversion's tool**: `wim export` and `wim import` (core's standard actions; anfs-941c's
`dsm export|import <tool>`, absorbed): `wim export --backend backlog-md <dir>` writes the store's
items into a new store of that backend, `wim import <dir>` the reverse, both through the contract
(list on one backend, create on the other), each id kept in the other's `aka`.

**The order.** (1) The contract and its conformance suite, Quire behind it: before venture's items
round. (2) dsm's readers made consumers. (3) Venture's items round, on the contract. (4) The
Backlog.md backend and `wim export|import`. (5) The trial (below). (6) The ui lifts, rehomed on the
contract: L1 peek, L3 flow, L4 board, L5-L7 search, keys and waiting in wim's and the ui's
plugins over RPC; L2 `wim stats` from the contract and git; L8 file overlap in agm (git only); L9 is
built (`wim update --if`, the contract's version); L10 into venture's guards. (7) Linear when a
project or a partnership asks.

**The trial**, after (4): RWS's document store (small) cloned into a job's scratch, never pushed
(rws-io is the person's beyond `.anfs`), converted with `wim export --backend backlog-md`;
Backlog.md installed as a declared package, never by hand; the person runs its browser and
terminal ui, clicks through and adds tickets; then an anfs run-through on the same copy through the
backend: sample items created, worked in a job, asked, answered and closed through wim, agm and the
ui, checking that both sides see the same items.

**What it reverses and absorbs.** Chorus's decision 17 and FORMAT 6's rule (farmer: no adapter until
a project adopts a tool): reversed, the platform is the reason; chorus's decision 2 restored.
anfs-941c (gulf): absorbed (Backlog.md and Linear become backends, its conversions `wim
export|import`; Spec Kit dropped: not a tracker; beads a later candidate backend). anfs-9lut
(sprout): absorbed by backend 3; the beads export dropped (farmer Q5's gateway, superseded).

**The cost, honestly.** Thin today: one implementation over dsm's format library and no backend
interface; dsm's index, Q&A, refs, attachments and validates assume files; prose is edited by hand
(concert Q3), which a remote backend cannot offer; aliases are native only; trailers resolve by our
prefix; every write is a commit. Sizes (*unsure*): the contract with Quire behind it, large (1-2
weeks); dsm's readers, medium; Backlog.md with its fixtures, about a week; Linear, 1-2 weeks, later.
Risks: a lowest common denominator (the union, capabilities and the overlay answer it); Backlog.md's
churn (nine releases in nine days: pinned, fixtures, one package); a CLI call per read (the index
caches); two writers on one Backlog.md project (its `--revision` and our `--if`).

Asked (answered below):

**Decided** (the person, 2026-12-28): y all, Q12 c. With it: Jira, Asana and the other ticket systems with a
large installed base join the task backends after Linear (the log); the words of Q4 and Q13 are settled
with silver's (anfs-t11yo's questions); the diagram is replaced by the document families eval's; the
adapter's path is silver's amended Q8 (`~/.local/lib/anfs/tools/wim/<contract>/<package>`).

1. Task backends behind wim's command contract (cowbell's grammar, the SDK's types), every
   consumer (the ui over RPC, agm, dsm's questions, anfsd) using only that. Rec: yes.
2. The common model above, with Q29's categories in it; capabilities declared per backend; the
   contract the union, not the intersection. Rec: yes.
3. What a backend lacks (typed questions, aliases, attachments) kept by wim in the space's native
   store keyed `{store, id}`, rather than turned off. Rec: yes.
4. Backend 1 is today's format and code moved behind the contract with no file changed, called
   Quire (placeholder) until domain-modeling settles it (Quire is taken: quire.io). Rec: yes.
5. Backend 2 Backlog.md: a package in extensions wrapping its CLI pinned to 2.1.x, the project's
   `backlog/` unchanged, its ids the items' ids, `Dsm-Item:` with its id (qualified when prefixes
   clash), its moves, history and prose Q&A its own; tested with recorded fixtures. Rec: yes.
6. Backend 3 Linear sketched only, built when a project or a partnership asks; its token in vsm.
   Rec: yes.
7. A backend is a package declaring `meta.wim.backend` and its capabilities (vsm's pattern); a
   store names its backend in its `store.yml`, or the space's block for a project kept unchanged.
   Rec: yes.
8. The order: the contract and Quire first, then dsm's readers, then venture's items round on the
   contract, then Backlog.md and `wim export|import`, the trial, the ui lifts; Linear last. Rec: yes.
9. The trial on a scratch clone of RWS's document store, converted, Backlog.md installed as a
   package, your click-through, then the anfs run-through. Rec: yes.
10. Chorus's decision 17 and FORMAT 6's no-adapter rule reversed; decision 2 the rule again; anfs-941c
    and anfs-9lut closed as absorbed, pointing here. Rec: yes.
11. The ui lifts L1-L8 and L10 rehomed onto the contract as in step (6); L9 recorded as built.
    Rec: yes.
12. A terminal ui: a) wim's own over the contract (a board and an item view), for every backend;
    b) the backend's own (Backlog.md's for its projects; none for Quire); c) b for the trial, then
    a only if the trial shows you work in the terminal, never one per backend. Rec: c.
13. "Backend" (task backend) as the word, settled with the brand name through domain-modeling.
    Rec: yes, with Q4.

**Follow-ups proposed** (not filed until the answers):

- plan, wim: the contract, its capabilities and conformance suite, Quire behind it (Q1-Q4, Q7).
- plan, dsm: the index, Q&A, refs and attachments as the contract's consumers (Q8).
- plan, wim (extensions package): the Backlog.md backend and `wim export|import` (Q5, Q8).
- task, rws trial: the scratch clone, the conversion, the run-through (Q9).
- plan, ui: the lifts on the contract (Q11); idea, wim: Linear (Q6); idea, wim: a terminal ui (Q12).
- the domain-modeling session for Quire and backend (Q4, Q13).

Filed (2026-12-28), each `after:` in Q8's order: [river (anfs-wlhl8)](anfs-wlhl8-wim-s-task-contract-capabilities.md)
the contract and Quire's native items; [optic (anfs-akuyt)](anfs-akuyt-dsm-s-readers-as-consumers-of-wim-s.md) dsm's
readers; venture's (anfs-pfjaa) items round after both (a `**Blocked by:**` line there);
[spectrum (anfs-tm7x2)](anfs-tm7x2-backlog-md-task-backend-its-cli-pinned.md) Backlog.md and `wim export|import`
(after optic and weasel, anfs-3bcqh); [kelp (anfs-2nzpk)](anfs-2nzpk-trial-rws-s-document-store-converted-in.md) the
RWS trial; [elk (anfs-m8uj0)](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.md) the ui lifts;
[jasmine (anfs-z5jx6)](anfs-z5jx6-linear-task-backend-remote-its-token-in.md) Linear; [moon (anfs-1edxb)](anfs-1edxb-jira-asana-and-other-large-installed.md)
Jira, Asana and the others, after Linear; [emblem (anfs-hobec)](anfs-hobec-wim-s-own-terminal-ui-over-the-contract.md)
the terminal ui (Q12 c), after the trial. The naming session is silver's (anfs-t11yo). Gulf
(anfs-941c) and sprout (anfs-9lut) dropped as absorbed (Q10); Backlog.md added to almond's
(anfs-pu32) follow list.

**Follow** (for anfs-pu32, proposed): follow Backlog.md as backend 2's upstream: its CLI's JSON
schema and data version on each release, its terminal ui.

**Sources**: the research, parts 1-9 (read 2026-12-28).

## Log

### 2026-12-28

- state: draft → dropped (claude-code): dropped (the person, 2026-12-28): task backends for Backlog.md and Jira closed after trowel's (anfs-l6q2n) critical eval; the Quire idea goes on in an item of its own
- Decided in conversation (the person, 2026-12-28), as a spike, under 50% confidence it works well: (3, 5 revised) a format keeps its records in the repo (Quire, Backlog.md) or reaches a remote system live (Jira, Linear); no git cache of a remote, a short read cache outside git only if rate limits bite; the two kinds' words to the word session (local, remote the candidates). (Quire extension) Quire is the full definition of an item, the contract every task backend is measured against, abstracted from the store (dsm) and from the command (wim); a backend conforms as far as it can, translates names (its id, our alias beside it) and keeps a Quire extension for the rest in its own home (Backlog.md in or beside the task file; Jira an issue property); nothing of a remote ticket is local; searchable flags map to native fields (a Jira label). Reverses Q3 (the local side store). Next: river's (anfs-wlhl8) full plan, then a critical eval of Quire against Backlog.md by a separate agent; at its gate, Jira on from there, or Quire to Jira with its own eval.
- The shape of the document store and its formats (the person, 2026-12-28, in conversation): yes to (1) the git repo holds every document of every family it keeps (store, parent and child store as planet's glossary has them; a tool's settings in its package.yml), (2) a format is how a family's records are written in the repo, (4) a write to an outside system goes there first and only its answer is kept, never ahead. Open: (3) the words for the two kinds (not native and mirrored; cached or proxied, against authoritative); (5) the person doubts a git cache of Jira: reach it live, slow because it is the network.
- Follow-ups filed (y all, Q12 c), after: in Q8's order: river (anfs-wlhl8, the contract and Quire's native items), optic (anfs-akuyt, dsm's readers), spectrum (anfs-tm7x2, Backlog.md and wim export|import, after optic and weasel), kelp (anfs-2nzpk, the RWS trial), elk (anfs-m8uj0, the ui lifts), jasmine (anfs-z5jx6, Linear), moon (anfs-1edxb, Jira, Asana and others, after Linear), emblem (anfs-hobec, the terminal ui per Q12 c, after the trial); venture's (anfs-pfjaa) items round waits for river and optic (a Blocked by line there); gulf (anfs-941c) and sprout (anfs-9lut) dropped as absorbed (Q10); Backlog.md added to almond's (anfs-pu32) follow list. The naming session stays silver's (anfs-t11yo).
- The person (2026-12-28): Jira joins the task backends, with Asana and the other ticket systems with a large installed base, for adoption into existing installations (later, after Linear). And the diagram's dsm, drawn as talking to every document type and to wim, is in question: dsm fronts the store for agents and the ui, but items have their own tool (wim), and other document families may too (rsm for reports; ADRs, guides, glossaries, research?). That question is its own item.
- Re-scoped by the person to pluggable task backends: rewritten as a plan (wim's contract, Quire (placeholder) native, Backlog.md, a Linear sketch, wim export|import, the RWS trial, a terminal-ui question); the eval's Q1-Q11 withdrawn unanswered, replaced by Q1-Q13; research part 9 added (the seam's survey, the mappings), its revision row corrected (wim update --if exists); unit ui to dsm
- Evaluated Backlog.md 2.1.1 (clone 4c98c50, GitHub API, the live board's HTML; nothing installed or run): none of the four ideas works with the store as it is; UX lifts L1-L10 proposed; Q1-11 for the person
