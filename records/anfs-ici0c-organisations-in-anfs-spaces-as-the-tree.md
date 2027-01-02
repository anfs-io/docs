---
type: item
id: anfs-ici0c
title: "Organisations in anfs: spaces as the tree, docs stores, directives, coordinators and policy"
kind: idea
state: draft
unit_id: 4oxn1ouk65
name: snake
created_at: "2026-12-19T15:21:24+08:00"
generated: {by: claude-code, at: "2026-12-19T15:21:23+08:00"}
---

# Organisations in anfs: spaces as the tree, document stores, directives, coordinators and policy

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

- **A document store is a repository with an id.** A file at its root carries a stable id, generated
  once (as space.yml's `id`), so stores survive moves and renames and never clash by name. The
  SQLite index (anfs-adru2) is named by that id. Repository identity is core's (wsm), not
  dsm's; dsm and every other tool read it.
- **A space has zero, one or several stores.** A store governs code repos of its space; each code
  repo has exactly one governing store. Start simple: one store at the root that every
  department reads.
- **No `chorus` "project".** It was a second name for (space, document store); dsm reads spaces and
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

## Spaces are flexible (a principle)

The person (2026-12-19): a space is a collection of repositories, skills and whatever its work
needs; any space, the top included, has any number of repos and they hold anything. anfs enforces
little and makes the rest policy: that is why visibility, directives and accountability are
configurable. This belongs in core/docs' concepts and the skills that create spaces, as a
principle.

## Discovery: how does a peer learn something was promoted?

The example: marketing makes the brand kit and promotes it to LGAT; how does technical (the Rails
app) know it exists, or know to ask?

- **Announced.** A promotion is an event on the bus; the parent's coordinator tells its children
  (their inboxes), and every child's digest has a "new above you" section.
- **Found.** Orientation and search read the parent's store (inheritance), so an agent looking
  for "brand" or "logo" finds it.
- **Asked.** An agent can put a question to the parent's coordinator (Q&A, anfs-nvjor).
- **Used.** A repo the brand kit lives in can be declared in technical's space too: any space can
  list any repo.

## References across stores

Today dsm resolves a bare id (`anfs-7k3q`) within its own store only; the prefix keeps stores
apart by convention, and cross-store links are plain Markdown paths. With several stores in an
organisation, a reference needs both parts, as a foreign key across databases:

- **Canonical form:** `{store: <store id>, id: <item id or doc path>}` in front matter (stable:
  the store id is the one that names its index).
- **In prose:** the item id alone (`lgat-x1y2`) when its prefix is unique in the installation,
  resolved through wsm (prefix to store); qualified when not. No wiki-style `[[...]]` links or
  embeds (the person, 2026-12-19: keep it simple): front matter and plain Markdown links.
- **Backlinks computed, not written:** the index records who links to what, across stores (SQLite
  can ATTACH several databases and join them), so a promoted document shows "used by technical's
  x, marketing's y".
- **Promotion is a cut and a link:** the promoted section becomes its own document in the parent's
  store (`promoted_from:` recording where it came from); the original keeps a link, or an embed
  that shows the promoted text in place, so there is one copy and no drift.

## Announcements instead of promotion (the person, 2026-12-19)

How an organisation actually works: marketing finishes the brand guideline and tells everyone; it
does not file it in the CEO's drawer for visibility. So visibility comes from **announcing**, and
documents stay where their owners keep them. Promotion (a cut and a link to the parent) remains
for the rarer case where ownership itself moves up.

The catch the person raised: a department created a year later missed every announcement. Agents
do not remember across sessions anyway, so "everyone is supposed to remember" must be a record:

- **An announcement is a record, then an event.** `announce` writes it in the announcer's store
  (what, a link to the canonical document, the audience: the whole organisation or some spaces,
  `supersedes:` an earlier one, optionally an expiry), then the event goes on the bus for whoever
  is listening now.
- **The noticeboard** is every announcement still in force that a space may see, built by the
  index across stores. It is the organisation's "what everyone is expected to know", the formal
  version of tribal knowledge.
- **A newcomer reads the noticeboard**, not a year of history: orientation (anfs-yntw1) starts
  with it. Superseded announcements drop off (brand guideline v2 replaces v1).
- **Uptake is visible:** a space that acts on one links its own item to it ("technical applied the
  brand guideline"). Those links are the dotted lines of the org chart, made explicit: who
  consumes what, and who has not yet.

## The register (the person, 2026-12-19)

The person's analogy, adopted: the US Federal Register. Rules are published there, proposed ones
with a period to comment, then final; what is in force is compiled separately (the Code of Federal
Regulations). So "noticeboard" becomes two views of one record:

- **The register:** every notice as published, in order: proposals with a comment period, final
  notices, withdrawals, supersessions. The history.
- **In force:** the notices currently in effect that a space may see; what a newcomer reads first.

**RACI on a notice.** The issuer says who must do what (the CMO: "product must tell me they saw
the brand guideline and what they think"):

- **Responsible:** must act (their own item, linked to the notice).
- **Accountable:** the issuer (owns the notice, answers for it).
- **Consulted:** must respond (acknowledge with a comment), within the comment period when there
  is one.
- **Informed:** told; nothing owed.

Each addressed space has a status per notice (pending, acknowledged, commented, acting, done), shown
to the issuer: the governor on the process. A proposal can be held from final until the consulted
have answered or the period ends (policy). Responses reuse Q&A (anfs-nvjor).

**Who may publish (policy, with a default):** informing is cheap, demanding is governed. Default:
any space may publish to the whole organisation's register as Informed; naming spaces Responsible
or Consulted needs authority over them (an ancestor) or a policy grant.

## Where the register lives (the person, 2026-12-19)

Not a view assembled from every store: one canonical register, as the Federal Register is
published in one place. space.yml declares repositories by role:

- `docs`: the space's document store.
- `register`: where the space publishes notices and reads them from.

Resolution walks up the tree: a space without a `register` asks its parent, up to the top; the
top's register, when not declared, is its own docs repo. A child space never needs to know where it
is, only to ask. The same lookup (a role, up the tree, a default at the top) serves any other
role later.

Why one place: the register must be readable by everyone it addresses, even when departments'
stores are not (HR); a newcomer reads one repo; the order of publication is one history. So a
notice is self-contained enough to read without access to the store it points at (what, who
owes what, by when, a summary), plus the pointer to the canonical document for those who can
read it. Publishing is a write to the register repo (by the publishing space's coordinator, or
through the top's coordinator when policy says so); RACI responses are recorded there too.

## Open

- Answered (2026-12-19): any space may have any number of repos holding anything, the top included ("Spaces are flexible").
- Promotion: deferred (the person, 2026-12-19): the register covers visibility; moving ownership is a move of items between stores. Not now.
- Answered (2026-12-19): not every space needs a store; start with one at the root that every department uses, and split when a department needs its own ("The tree").
- The repository-id unification (source aliases like `core` vs wsm ids like `anfs-dev/runtime`).
