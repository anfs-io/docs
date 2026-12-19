---
type: item
id: anfs-ici0c
title: "Organisations in anfs: spaces as the tree, docs stores, directives, coordinators and policy"
kind: idea
state: draft
unit: agents
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T15:21:23+08:00"}
---

# Organisations in anfs: spaces as the tree, docs stores, directives, coordinators and policy

Design notes from a discussion with the person (2026-12-19), not yet a plan: what a growing
organisation looks like in anfs, with LGAT as the example. When it settles, the consumer-facing
part becomes a concepts page in core/docs (what is true then); this item holds the reasoning.

## The tree

Spaces are core, nestable and flexible: an organisation, its departments, their teams.

```
lgat/          the business (vision, founding documents)
├── technical/ the application: rails, solana (and frontend/, backend/, blockchain/ if wanted)
├── marketing/ go-to-market: the website
└── product/ …
```

- **A docs store is a repository with an id.** A file at its root carries a stable id, generated
  once (as space.yml's `id`), so stores survive moves and renames and never clash by name. The
  SQLite index (anfs-adru2) is named by that id. Repository identity is core's (wsm), not
  chorus's; chorus and every other tool read it.
- **A space has zero, one or several stores.** A store governs code repos of its space; each code
  repo has exactly one governing store. Start simple: one store at the root that every
  department reads.
- **No chorus "project".** It was a second name for (space, docs store); chorus reads spaces and
  stores through wsm.

## Information flows vertically

- **Down by inheritance.** A space's parent is the directory above. Agents read their own store,
  then their parent's, up to the root (orientation, anfs-yntw1).
- **Up by promotion.** Peers never link sideways: product promotes what marketing needs one level
  up, where every peer sees it.
- **Splitting.** When a department wants its own store, its items move to a new store in its
  space; ids stay (they are not tied to a store), the old place keeps a pointer. A reorg is a
  space move plus splits; references to the old parent are listed for review.
- Stores split along **ownership** (who keeps it current) and **access** (who may read it), never
  for retrieval: search federates across the tree as far as access allows.

## Authority flows down, work stays local

- A parent **directs**, it does not govern its children's repos: the CEO's coordinator writes a
  directive addressed to technical; it arrives in technical's inbox; technical's coordinator turns
  it into its own items linked back; progress rolls up the links.
- Directives go down, promotions go up.

## A coordinator per space

Each space has an agent responsible for it (anfs-604g: `wsm lease`, `wsm listen`): it triages
directives, promotions and questions, keeps its store current, writes digests, answers for the
space. The ui's Start button (anfs-sezza) and Q&A (anfs-nvjor) are the person's edge of the same
machinery.

## Years of documents

Storage is not the problem; attention is.

- **Living docs and records apart.** Docs say what is true now; items and decisions are the
  history. Closing an item updates the docs it changed.
- **Curation as a duty.** Superseded items marked (anfs-wfuad); digests roll up (anfs-dmmqr); done
  work out of default views; a periodic gardening pass by each coordinator (stale items, broken
  links, docs contradicting decisions, unanswered questions).
- **Nothing deleted.** History stays in git, indexed and searchable.

## Policy: the tree is the structure, policy is configuration

Corporate culture differs; anfs ships the mechanism and sensible defaults.

- **Visibility** follows the tree by default (your store, your ancestors', your descendants'); a
  space tightens it (HR) or loosens it (a flat startup).
- **Directives** are a setting: `order` (accepted), `request` (may be declined with a reason),
  `negotiate` (a Q&A round).
- **Accountability** is declared: `reports_to:` (default: the space's owner and the parent's
  coordinator): who answers its questions, sees its digests, can stop it.
- **In space.yml, inherited down.** `approvals:` grows into a `policy:` block; a parent may lock a
  setting or let children override it.
- **Presets shipped by anfs**, covering what most organisations do (e.g. `startup`, `company`,
  `regulated`); an organisation picks one and adjusts; consultancies (Roteoh) may ship their own.
- **Retroactivity is a setting too.** A policy change applies forward only, or retroactively (the
  redaction case: older documents are brought under the new rule). Caveat: git keeps history, so a
  retroactive restriction on what was already readable needs the content moved to a store with
  narrower access, encrypted, or history rewritten; anfs must say which, not pretend.
- **Enforcement is honest.** Agent behaviour is enforced by the toolkit API's levels; reading is
  enforced by repository access. Confidential means a separate store with its own access; a check
  warns when policy and repo access disagree.
- **Every decision recorded:** who directed what, who declined and why.

## Open

- Can a space that has children also have code repos of its own (a brand kit, a shared library at LGAT's level), governed by its own store? Or does code always live in a department, the top holding documents only?
- Promotion (pushing something up one level so peers see it): a move (it lives at the top now; the department keeps a pointer) or a copy (the department keeps its working version, the two may drift)?
- Answered (2026-12-19): not every space needs a store; start with one at the root that every department uses, and split when a department needs its own ("The tree").
- The repository-id unification (source aliases like `core` vs wsm ids like `anfs-dev/runtime`).
