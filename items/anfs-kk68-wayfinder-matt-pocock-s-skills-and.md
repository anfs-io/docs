---
type: item
id: anfs-kk68
title: "Wayfinder (Matt Pocock's skills) and chorus: integrate, take inspiration, import"
kind: idea
state: draft
unit: chorus
needs: person
tags: [ref/mattpocock-skills, lgat]
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T06:04:51+08:00"}
---

# Wayfinder (Matt Pocock's skills) and chorus: integrate, take inspiration, import

## Spec

**The person's question, 2026-12-16:** some time ago Matt Pocock's `wayfinder` skill wrote "a load
of documents" about LGAT, probably in an Obsidian vault on some host; those and others like them
would be a large source of material for chorus. How does wayfinder work, how does it hand off to
his other skills, and should chorus integrate with it, take inspiration from it, or both (the
framing used for Linear in [anfs-skck](anfs-skck-a-linear-style-ui-over-chorus-items-for.md))?
Researched the same day, read-only; nothing installed, no code changed.

### 1. The skills

Source: [mattpocock/skills](https://github.com/mattpocock/skills), MIT (© 2026 Matt Pocock), read
at `4cf254e` (2026-12-15). Installed through `npx skills add mattpocock/skills` (skills.sh, with many
mirrors and forks there). `wayfinder` is in `skills/engineering/`, user-invoked only
(`disable-model-invocation: true`; Codex `allow_implicit_invocation: false`). The copy lgat/spikes
installed on 2026-12-14 (`skills-lock.json`, commit `dc4eb4d`) is byte-identical to upstream HEAD.

**What it is:** planning for an effort larger than one agent session whose route is unclear
("plan, don't do"). It produces *decisions, not deliverables*: the map is done when nothing is left
to decide before someone builds the thing; then it hands off. Its router (`ask-matt`) puts it at
the front of the main flow: `/wayfinder` → `/to-spec` → `/to-tickets` → `/implement` (or
`/implement-spec`); `/grill-with-docs` is the one-session equivalent.

**The artifacts (current form, since 2026-07-02):**
- **The map**: one issue labelled `wayfinder:map`, an *index, not a store*. Body sections, in
  order: `## Destination` (one or two lines: the spec, decision or change being found), `## Notes`
  (domain, skills every session consults, standing preferences), `## Decisions so far` (one line
  per closed ticket: its title linked, then a one-line gist), `## Not yet specified` (the *fog*: in-scope
  questions not yet sharp enough to ticket), `## Out of scope` (ruled beyond the destination;
  never graduates). Open tickets are not listed; they are found by query.
- **Tickets**: child issues of the map, each sized to one ~100K-token session, body
  `## Question` only. One label `wayfinder:<type>`: `grilling` (HITL, the default: `/grilling` +
  `/domain-modeling`), `prototype` (HITL: `/prototype`, a throwaway artifact on a branch, linked),
  `research` (AFK: a subagent running `/research`, findings on a pushed, never-merged
  `research/<name>` branch), `task` (HITL or AFK: manual work that unblocks a decision; the only
  type that *does*). Blocking is the tracker's native relation; the **frontier** is open,
  unblocked, unassigned children; a session **claims** by assigning itself first; it resolves by
  a resolution comment, closing the issue and adding a pointer under Decisions so far, then
  graduates fog into new tickets, rules mis-scoped ones out (closed + one Out-of-scope line).
  One ticket per session, except research. Refer to tickets by name, never a bare `#42`.
- **Two modes**: *chart* (grill the destination, grill breadth-first for the frontier, create the
  map, create tickets then wire blocking in a second pass, fire research subagents, stop) and
  *work through* (load the map at low resolution, take the first frontier ticket, resolve it as
  its label says, record, re-map).
- **Where it writes** is the tracker's, described in prose by `/setup-matt-pocock-skills` in
  `docs/agents/issue-tracker.md` ("Wayfinding operations"), pointed at from an `## Agent skills`
  block in `CLAUDE.md`/`AGENTS.md`. GitHub (`gh`, sub-issues, native blocked-by), GitLab (`glab`),
  **local markdown** (the fallback when no tracker is configured): `.scratch/<effort>/map.md` plus
  `.scratch/<effort>/issues/NN-<slug>.md` with plain lines `Type:`, `Status: claimed|resolved`,
  `Blocked by: NN, NN`, the answer under `## Answer`. No YAML front matter anywhere. Or **Other**:
  any tracker the person describes in one paragraph of prose.
- **Earlier forms** (relevant to docs written "some time ago"): `decision-mapping` (2026-06-15)
  and `wayfinding`/`wayfinder` (to 2026-07-01) kept the whole map in **one compact markdown file**
  git-tracked beside the project, no fixed name: tickets as `## <slug>: <title>` sections with
  `Blocked by:`, `Status: open|in-progress|resolved`, `Type: Research|Prototype|Grilling|Task`,
  `### Question`, `### Answer` (the first version: `## 1. <question>`, `blocked_by: []`,
  `**Question.**`, `**Answer.**`, `**Reasoning.**`, types discuss/spike/defer). 63 commits on
  the skill in six months, renamed three times.

**The siblings it calls or hands to** (none declared beside it in lgat/spikes; see 2):
- `/grilling`: rounds of numbered questions over the *frontier* of a design tree, each with a
  recommended answer; facts are the agent's job (subagents), decisions the person's.
- `/domain-modeling`: writes `GLOSSARY.md` (terms, `_Avoid_` synonyms; single- or multi-context via
  `GLOSSARY-MAP.md`) and ADRs in `docs/adr/NNNN-slug.md` (one to three sentences; only when hard
  to reverse, surprising and a real trade-off), lazily. `/grill-with-docs` = grilling +
  domain-modeling.
- `/research`: a background agent, primary sources, one cited markdown file "where the repo keeps
  such notes". `/prototype`: throwaway logic (one HTML file) or UI variants, kept on a branch.
- `/to-spec`: a spec issue (Problem Statement, Solution, User Stories, Implementation Decisions,
  Testing Decisions, Out of Scope, Further Notes), label `ready-for-agent`. `/to-tickets`:
  tracer-bullet vertical slices with blocking edges (local: `.scratch/<feature>/issues/NN-slug.md`,
  What to build, Blocked by, Status, acceptance checkboxes). `/implement`, `/implement-spec`
  (a task graph worked by subagents on one integration branch), `/tdd`, `/code-review`.
- `/setup-matt-pocock-skills` (tracker, triage labels, domain-doc layout; run once per repo),
  `/handoff`, `/teach` (MISSION.md, RESOURCES.md, learning-records, HTML lessons).

**What it assumes:** a git repo with an issue tracker it can write (GitHub by default) or a
writable `.scratch/`; the setup skill run once; the sibling skills installed (it calls them by
name through the Skill tool); subagents; pushing branches.

### 2. The LGAT documents: not on this Mac

Searched read-only on this MacBook Pro (every `.obsidian` vault to depth 6, the iCloud Obsidian
vaults `apex`, `Documentation`, `personal`, `~/apex`, `~/spaces/**`, `~/spikes/**`, `~/Documents`,
`~/Desktop`, `~/.claude`, `~/.agents`, `~/.codex`, Claude Code transcripts) for every form above
(`.scratch/`, `wayfinder:` labels, `## Destination`, `## Decisions so far`, `## Not yet
specified`, `Type:`/`Status:`/`Blocked by:` lines, `blocked_by: [`, `### Question`, "decision map",
`GLOSSARY.md`, `docs/adr/`). **No wayfinder output is here**, and no transcript on this Mac ran it.
What is here:
- The person's own note (iCloud vault `apex`, `spaces/lgat/spikes/Workflow.md`): "Finish the
  `wayfinder` for the existing docs **on MBA** and pull to SMBP", then "take in the apex/lgat
  documents", then "a Rails app ... business logic as derived from the wayfinder docs". So the
  docs were written on the MacBook Air, over "the existing docs" (most likely the `lgat-io/docs`
  vault below), and not yet pulled here.
- The install: lgat's `spaces/spikes/space.yml` declares `mattpocock/skills`: wayfinder,
  grill-with-docs, teach (lgat source `2d13820`, 2026-11-02), installed at
  `~/spaces/lgat/spikes/.agents/skills/`. Not its siblings: wayfinder and grill-with-docs call
  grilling, domain-modeling, research and prototype, which are not installed, so the agent
  improvises them (an earlier session already said "add grilling, domain-modeling, research and
  prototype to space.yml"; not done). The map-form `skills:` is the old form (anfs-g85i, anfs-iu9f).
- The nearest LGAT corpus: `~/spaces/lgat/next/docs` (`lgat-io/docs`, an Obsidian vault, 29 md,
  last commit 2026-10-16). Its own conventions, not wayfinder's: `_meta/conventions.md` (a truth
  hierarchy `canon/ > reference/ > decisions/ > spec/ > origin/`, `_gtd/` not truth), front matter
  `status: ground-truth | decided | draft | proposed | superseded`, `date`, `supersedes`,
  `superseded_by`, `questions: [Q-007]`; `_meta/open_questions.md`, a register of `## Q-NNN —
  statement` with `Blocks:`, `Status: open | answered → [[decisions/NNNN_...]] | dropped`;
  `canon/glossary.md` (binding terms, each citing its source); ADRs as `NNNN_short_title.md`;
  inbox PRD/ADR/CONSTITUTION drafts; `walk/` declarations. Excerpt (open questions):

  ```
  ## Q-001 — Define the psychological screening standard
  - **Blocks**: [[enrollment_workflow]] (§1, waiver & screening); future intake spec
  - **Status**: open
  ```

  Also the iCloud vault `apex/spaces/lgat/` (34 md: inbox, product, references, spikes) and
  `~/apex/spaces/lgat/` (28, an older copy); `inbox/technical/wallet stuff.md` holds a wallet
  seed phrase in plain text (flagged by `apex/_analysis/vault-inventory.md`): never import it.

**Searches for the MacBook Air (Sapphire, if that is the one):**

```sh
find ~ -maxdepth 7 -type d -name .obsidian -not -path '*/Library/Containers/*' 2>/dev/null
find ~ -maxdepth 8 \( -name node_modules -o -name .git -o -path ~/Library \) -prune -o \
  -type d \( -name .scratch -o -name wayfinder -o -name wayfinding -o -name decision-mapping \) -print 2>/dev/null
find ~ -maxdepth 7 -name skills-lock.json -not -path '*/node_modules/*' 2>/dev/null
grep -rlE --include='*.md' -e '^## (Destination|Decisions so far|Not yet specified|Out of scope)$' \
  -e 'wayfinder:(map|research|prototype|grilling|task)' -e '^(Type|Status|Blocked by): ' \
  -e '^blocked_by: \[' -e '^#{2,3} (Question|Answer)$' -e '[Dd]ecision map' \
  ~/spaces ~/spikes ~/apex ~/Documents ~/Desktop 2>/dev/null | grep -v -e /.agents/ -e /.claude/skills/
git -C ~/spaces/lgat/next/docs status --short; git -C ~/spaces/lgat/next/docs log --oneline -10   # unpushed work over the vault?
git -C ~/spaces/lgat/next/docs log --oneline origin/main..HEAD
grep -l -i wayfinder ~/.claude/projects/*/*.jsonl                                               # the sessions that ran it, and their cwd
gh search issues --label 'wayfinder:map' --owner <the lgat org>                                  # if it charted on GitHub
```

### 3. Mapping to format 2

| Wayfinder / siblings | Format 2 |
|---|---|
| the map (`wayfinder:map` issue, `.scratch/<effort>/map.md`, the old single file) | a **unit** for a large effort (or an idea item promoted to a plan for a small one) |
| `## Destination` | the unit's `objective` and `## Completion criteria` |
| `## Notes` | the unit's body (the case) |
| `## Decisions so far` (gist + link) | the unit's `## Decisions`, `### D<n>.` each linking its item (or the item's `**Decided:**` line, the unit's list generated) |
| `## Not yet specified` (fog) | the unit's `## Open questions` |
| `## Out of scope` | items `state: dropped` plus a unit decision; nothing new |
| ticket (`## Question`) | an item, `kind: task` (or `idea`), the question as `## Spec` |
| `wayfinder:<type>` | OKF `tags: [wayfinder/grilling]` (the `area/`, `ref/` namespace convention of anfs-krnm) |
| HITL | `needs: person` with `**Needs the person:**` while it waits |
| native blocked-by, `Blocked by:` | `after:` and `**Blocked by:**` |
| claim (assignee) | `assignee` (`chorus set <id> assignee`); progress stays derived |
| resolution comment + close | a `## Log` entry with `**Decided:**`, `chorus state <id> done` |
| research findings, `research/<name>` branch | an attachment `<id>-<slug>.research.md` (no branch left unmerged forever) |
| prototype branch | a link in the item's Log (the branch named with the id shows as active) |
| `/to-spec` spec | a plan item: Problem, Solution, User Stories → `## Spec`; Implementation and Testing Decisions → `## Plan`; Out of Scope → `## Spec` |
| `/to-tickets` slices | items with `after:`, or `## Tasks` (`T001 [P]`) in the plan; acceptance checkboxes → `## Spec`'s checkable lines |
| ADR `docs/adr/NNNN-slug.md` | a unit's `D<n>`, or `adr/<prefix>-NNN-slug.md` (MADR 4) when it crosses units |
| `GLOSSARY.md` | **no home yet**: a gap (a `notes/` note per unit, or OKF concept files); the LGAT vault's `canon/glossary.md` has the same need |
| the LGAT vault: `status:` ground-truth/decided/draft/proposed/superseded | OKF `status` (settledness) or ADR `status`; never `state` |
| its `Q-NNN` register (`Blocks:`) | idea items (`after:` is the inverse of `Blocks:`) or the unit's Open questions; answered → done with `**Decided:**` |
| its `_gtd/inbox` drafts | idea items `state: draft` |

What has no counterpart in chorus today, worth taking: the **fog** as a written section; the
**destination** fixing scope; the **frontier** as a query (draft, every `after` done, no assignee,
in rank order: anfs-krnm's open "rank" question); **decision tickets** apart from build work (an
item that resolves a question, not a slice); HITL/AFK as a property of the work; one ticket per
session; research fired in parallel at charting; refer by name, not id.

### 4. Options and recommendation

- **(a) Install as is**, declared through the space's `skills:` with its siblings. It works
  today, but its output (GitHub issues or `.scratch/`) is invisible to chorus, and `.scratch/`
  writes on a governed repo's default branch are blocked by chorus's check.
- **(b) A chorus-native `chorus wayfind`** (a skill and flow over items). Full control, but a fork
  of a skill that changes weekly; MIT allows it with attribution.
- **(c) Both**: install it unchanged and **give it chorus as its tracker**. The setup skill
  takes an "Other" tracker as prose, and wayfinder reads only that doc's "Wayfinding operations":
  map = a unit, ticket = `chorus new item --kind task --unit <u>` tagged `wayfinder/<type>`,
  blocking = `chorus set <id> after`, frontier = a chorus query, claim = `chorus set <id>
  assignee`, resolve = Log + `**Decided:**` + `chorus state done` + a unit decision. Its output
  lands in the source as items, with ids, progress from git and the ui; upstream changes keep
  flowing in. Take the ideas above into FORMAT.md and `references/method.md`.
- **(d) An importer** from wayfinder-style docs (`.scratch/`, the single-file map, GitHub maps)
  into items and units, under the anfs-941c family (`chorus import wayfinder <path|issue>`).

**Recommendation: (c), with (d) as a one-off first.**
1. Fix the lgat/spikes declaration (lgat's source): the address form, and wayfinder's siblings
   (grilling, domain-modeling, research, prototype, setup-matt-pocock-skills, to-spec,
   to-tickets), so it stops improvising them.
2. Write the chorus tracker doc once (a reference shipped with the chorus skill, written into a
   project's `docs/agents/issue-tracker.md` by the setup skill's "Other" path), and the two
   commands it needs: `chorus list --frontier` (draft, `after` all done, unassigned, ordered) and,
   if wanted, `tags` filtering on `list`.
3. Format and method from the inspiration: a unit's `## Open questions` named as the fog,
   decision items (`tags: [wayfinder/...]`, or `kind: question` if the person prefers a kind),
   HITL as `needs: person`, research as an item attachment, a glossary home (the gap above).
4. Once the MacBook Air's docs are found: import them by an agent session following the mapping
   above (they are one corpus, in whichever of wayfinder's forms it used then), together with the
   `lgat-io/docs` vault, into an lgat source with a `chorus.yml` (anfs-daqw). Build `chorus import
   wayfinder` only if a second corpus turns up (anfs-941c's rule: an adapter when a tool is
   adopted).

Not (b) alone: wayfinder's value is the method, which (c) gets without owning the skill.

**Needs the person:** run the searches in 2 on the MacBook Air (or say which host has the docs),
and choose: (c) with the one-off import, or another option.

**Decided:** (the person, 2026-12-16) option (c): install wayfinder unchanged (with its siblings in
lgat's spikes `space.yml`) and give it **chorus as its tracker** through its setup skill's "Other"
option (a tracker doc shipped with the chorus skill; `chorus list --frontier`), taking the ideas
listed above into FORMAT.md; the one-off import of the MacBook Air's docs when that Mac is on.
The vault note holding a seed phrase stays (unused wallet, the person's call), now with a warning
callout; no import ever reads it.

**Log:** 2026-12-16, the person: the LGAT Wayfinder run is on the MacBook Air, most likely the
current form (`.scratch/<effort>/map.md` plus `.scratch/<effort>/issues/NN-<slug>.md`). Plan:
when the person is at the Air (a Remote Control session there), a read-only search, then commit
and push it with the LGAT docs and pull into the LGAT VM (anfs-j9p7) to continue there. Before
continuing: install wayfinder's siblings (grilling, domain-modeling, research, prototype) in
lgat/spikes; check `.scratch/` is not gitignored; never commit the iCloud vault note holding a
seed phrase. The person reviews the LGAT docs manually first.
