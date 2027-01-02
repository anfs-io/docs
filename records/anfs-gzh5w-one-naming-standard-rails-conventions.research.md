---
type: document
kind: research
created_at: "2026-12-29T10:36:26+08:00"
description: "A FORMAT 3 store stays a conformant OKF v0.3 bundle under every change acorn proposes, but it keeps OKF's meaning only if type, generated and verified as OKF's maps, the x- prefix and superseded_by stay OKF's; OKF's index.md is a directory listing and its log.md a newest-first history, neither an append-only log."
generated: {by: claude-code/2.1.358, at: "2026-12-29T10:35:00+08:00"}
---

# Research: OKF v0.3 against FORMAT 3 (acorn's naming standard)

For [anfs-gzh5w](anfs-gzh5w-one-naming-standard-rails-conventions.md) (acorn). The person, 2026-12-29:
"in as much as possible, I want to follow the OKF standard, even though it's at a 0.3 version or
something. And if I recall correctly, OKF does specify the word keyword front matter type. Can you
check that and confirm" and "the use of the keyword file index.md, which is a append-only file for
logging ... Is all of our proposed changes compliant with OKF, and are there any OKF features or
functionality that we should be aware of before we implement?" Focus: compliance, gaps, lift.

Baseline: [records/2wtwf4lucb-doc-structure-review.md](2wtwf4lucb-doc-structure-review.md) 4.1 (2026-12-15: borrow
`type`, `generated`/`verified`, `status`; logs without front matter; no committed `index.md`), and
[anfs-ha6fp's research](anfs-ha6fp-evaluate-chorus-vs-spec-kit-backlog-md.research.md) (2026-12-19:
"still v0.3; fix the `x-` nit"). Ours: kernel `packages/dsm/FORMAT.md` 2.6 (2.1, 2.5, 2.9.2, 6, 8)
and acorn's mapping, Decided line and Q1-Q16, at docs 739d5c2.

## Verdict

OKF is still v0.3 (no release or tag; SPEC.md's last change 2026-12-09), and its bar for a
*conformant* bundle is low: every front-matter block parses as a YAML mapping, and `index.md` and
`log.md`, where present, have their shapes (SPEC 11.1). Consumers must accept unknown keys, unknown
types, broken links and missing indexes. So **a FORMAT 3 store stays a conformant OKF bundle under
every change acorn proposes**. What a change can lose is OKF's *meaning*: four of acorn's choices
would make an OKF consumer see less than it does today. Dropping or renaming `type` (8a) would make
every file a non-concept (the bundle conformant but empty); flattening `generated`/`verified` (Q6)
hides provenance and makes every record unverified to OKF; `x_` (Q10) leaves OKF's reserved
extension prefix; dropping `superseded_by` (Q9) drops an OKF field. Keeping those four as OKF's,
a named exception beside CloudEvents' (Q8b), costs little: no store uses `verified`, `x-` or
`superseded_by` today. Everything else in the mapping (`unit_id`, `after_ids`, `name`,
`created_at`, `{store_id, record_id}`, the index) is an extension key or lies outside the bundle,
and OKF has nothing to say about it.

On `index.md` the person's recollection is not what OKF says: **`index.md` is a directory listing
(and, at the root, the bundle's own fields); `log.md` is the history, and its newest date comes first,
so entries go in at the top, not appended.** OKF never says "append-only". Those two are its only
reserved file names.

## 1. OKF's conventions beyond front matter (SPEC.md v0.3)

- **The bundle** (3): a directory tree of Markdown files; git recommended; a subdirectory of a
  larger repo allowed, marked by a root `index.md` with front matter. A concept is a `.md` file that
  is not reserved and has a non-empty `type` (3.2); a `.md` without front matter or `type`
  (`README.md`, `AGENTS.md`) is skipped and does not affect conformance (validators SHOULD warn);
  a non-`.md` file is an asset; dot-paths are outside the bundle; symlinks out of the root are not
  followed. A concept's id is its path without `.md`.
- **Reserved names** (3.1): `index.md` and `log.md` only, at every level; MUST NOT be concepts.
  `references/` is a naming convention for copies of outside material and code (6.3), not
  reserved. A `tasks.md` was proposed (issue #15) and declined by a maintainer on 2026-12-08: "a
  task list describes an edit in progress", a workflow, not knowledge; put it on a branch or in a
  PR checklist and log the result in `log.md` on merge.
- **`index.md`** (8): progressive disclosure. Sections under headings, entries
  a bulleted link to the concept, a dash, then its description, copied from its front matter. MAY be
  generated; consumers MAY build one where none exists, and MUST NOT reject a bundle without one.
  Only the root's has front matter (8.1): `okf_version` (quoted), `title`, `description` (one
  sentence: scope and when to use the bundle; agents choose bundles by it), `license` (SPDX or a
  path), extension keys. A regenerator MUST keep the root's front matter. Producers SHOULD put
  one with `okf_version` in each bundle. A non-root `index.md` with front matter is
  non-conformant (discussion #46: no stated reason, no maintainer answer).
- **`log.md`** (9): "the history of changes in that scope", at any level; a flat list of entries
  grouped under `## YYYY-MM-DD` headings (MUST be that form), **newest date first**; entries are
  prose, a leading bold word (`**Update**`, `**Creation**`, `**Deprecation**`) by convention; no
  front matter. The example bundle's `log.md` (acme_retail) records migrations, deprecations and
  verifications. Not append-only: an edit adds at the top. Open edge cases: non-date `##`
  headings, an unterminated block (issue #55).
- **Links** (6): standard inline and reference-style Markdown links only (no wikilinks); a URI scheme is external, a leading
  `/` resolves from the bundle root, anything else from the file's directory; both in-bundle forms
  MUST be resolved; percent-encoded, case-sensitive; broken links MUST be accepted. A link is an
  untyped, directed edge; path fields (`resource`, `sources[].resource`, `superseded_by`, the
  computation's) are edges too (6.4). Typed relations are deferred (12.2; issue #11, PR #51 draft).
- **Sources** (5.1): `sources: [{id, resource, title, author, usage_count, last_modified}]`,
  `resource` required (a URL, an in-bundle path, or a scope descriptor); `usage_window: {from, to}`
  beside it. Per-claim attribution is a Markdown footnote whose label is a source's `id`
  (`[^ga4-schema]`), never a position; no `# Citations` list. Credibility is signals, never a score.
- **Actors** (7): `<producer>/<version>` for agents and tools (`reference_agent/gemini-2.5-pro`;
  OKF's skill: `<tool>/<model>`, `claude-code/...`), or `<scheme>:<id>`: `human:`, `team:`,
  `process:`, others allowed and read as non-human. Only `human:` gives human-reviewed; a `team:`
  verification is machine-confirmed. Used by `generated.by`, `verified[].by`, `sources[].author`.
- **Trust** (5.2, 5.3): `generated: {by, at}` (`by` required in it; `at` is "the last meaningful
  change to the content": a format, whitespace or link fix does not move it). `verified`: a list of
  `{by, at}` events, both required, a bare mapping read as a list of one; earlier events stay as
  history. An event is *current* when its `at` >= `generated.at` (or `generated` is absent); the
  tier comes only from current events: none, unverified; non-human only, machine-confirmed; a
  `human:`, human-reviewed. Advisory, never access control.
- **Lifecycle** (5.4, 5.5): `status: draft | stable | deprecated`, absent is stable, **any other
  value is not current** (filters to current knowledge exclude it; the raw value is shown).
  `superseded_by`: one path, meaningful only with `deprecated`. Retire in place; a move leaves a
  deprecated stub at the old path. `stale_after`: an absolute instant, stale when now >= it, never
  invented, unparseable means stale; stale means "check again", not false.
- **Timestamps** (5): only OKF's own keys are constrained: RFC 3339 date-time with an offset, or a
  date (00:00 UTC that day); a date-time without an offset is invalid.
- **Attested Computation** (10): a concept `type: Attested Computation` holding a sanctioned
  computation (`runtime` required; `parameters`, `computation`, `executor: {resource, receipt}`,
  `attester: {resource}`); the agent supplies parameter values only; a deterministic attester
  (no LLM) checks the receipt at run time; the bundle records the contract, never the run. Its
  receipt and verdict wire formats are deferred (12.2; issue #58).
- **`usage_window`**: the `{from, to}` range a `usage_count` counts over, once beside `sources` or
  per entry.
- **Conformance** (11.1): front matter parses; reserved files keep their shapes. A file without
  `type` does not make a bundle non-conformant (the reference validator reports a bundle of zero
  concepts conformant: issue #42).
- **Consumer rules** (11.2): MUST accept unknown keys at any level and unknown `type` values
  (read as a generic concept), MUST keep unknown keys when modifying a file (4.1); null, `""` and
  `[]` are absent; a single item is a list of one; a scalar `tags` is one tag; an entry without its
  required key is ignored; a value outside a vocabulary is kept. **Extensions** (4.1): any key at
  any level; OKF will never define a key starting `x-`; producers SHOULD name theirs
  `x-<producer>-<name>`.
- **Syntax** (4): YAML 1.2 core schema; no duplicate keys; quote values that look like numbers or
  booleans; no custom tags; don't re-serialize values you did not change.
- **Versioning** (12): before 1.0 a minor MAY break (listed in 13 with fallbacks); from 1.0, minors
  only add. v0.3 broke two things from v0.2 (relative path fields; only current verifications
  count).

## 2. Compliance: acorn's changes against OKF

"Valid" is SPEC 11.1's conformance; "meaning" is whether an OKF consumer still reads what it
reads today.

| acorn | Valid bundle | OKF's meaning | Note |
|---|---|---|---|
| Q1 FORMAT 3 | yes | n/a | the store's `format:` lives in `.anfs/` (a dot-path, outside the bundle) |
| Q2 `created_at`, `closed_at`, documents' `date` to `created_at` | yes | none lost | OKF has no created or closed key; extension keys. Write them with an offset and quoted, OKF's form for its own timestamps |
| Q5 `alias` to `name`, old names dropped | yes | none lost | OKF has no `name`; its `title` stays ours |
| Q6 `generated: {by, at}` to `generated_by`, `generated_at` | yes | **lost** | OKF sees no `generated`: no provenance, and `verified` (if any) always current |
| Q6 `verified` to `verified_by`, `verified_at` (latest only) | yes | **lost** | OKF sees no verification: every record unverified; OKF keeps every event as history, and PR #51 / issue #45 propose `verified[].digest` inside the event |
| Q6 qa's `asked_by`, notices' `raci`, `withdrawn` flattened | yes | n/a | `.qa.yml` and `notices/*.yml` are assets (not `.md`) |
| Q7 refs' `{store_id, record_id}` | yes | n/a | extension keys |
| Q8a `type` | yes either way | **all lost if renamed** | the only required key; a file without it is not a concept (3.2): the store would be a conformant bundle of zero concepts |
| Q8b events' CloudEvents names | yes | n/a | the SQLite index, outside the bundle |
| Q8c `_by` actors, Q8g `assignee` | yes | partly | OKF's actor strings fit them; values like the store's bare `claude-code` (852 files) are neither OKF form |
| Q8d `repos`, Q8f `issue`, Q8h `audience` | yes | n/a | extension keys. `issue` is not OKF's `resource` (a URI of the thing a concept *describes*) |
| Q8e `tags` | yes | kept | OKF's own field: keep |
| Q9 drop `report`, `v1_status`, `milestones` | yes | n/a | ours |
| Q9 drop `superseded_by` | yes | **lost** | OKF's optional field (5.4); 0 files use it; derived in the index is ours, an OKF consumer reads only the file |
| Q10 `decisions`, `supersedes`, `decision-makers` renamed | yes | n/a | not OKF's. `decision-makers` is MADR 4's key, an outside standard as CloudEvents is (the same exception may apply) |
| Q10 `x-<name>` to `x_<name>` | yes | **departs** | OKF reserves only `x-` against future keys; `x_` keys are as exposed as any bare key |
| Q11-Q13 the index, schema 18, `--json` | yes | n/a | outside the bundle (`~/.cache`) |
| `unit_id`, `after_ids`, `kind`, `state`, `needs` | yes | n/a | extension keys without OKF's SHOULD prefix (already so in FORMAT 2) |

**Departures already in FORMAT 2, unchanged by acorn** (worth one line each in FORMAT 3's
section 6): no root `index.md` and no `okf_version` (SHOULD); our own keys are bare, not
`x-anfs-<name>` (SHOULD); an ADR's MADR `status: accepted` (or `proposed`, `superseded`) is
outside OKF's vocabulary, so an OKF consumer treats an accepted ADR as **not current**; an item's
`state` is not `status`, so a done or dropped item reads as current knowledge; agents' actors are
written `claude-code` without a version, though FORMAT 2.1 asks `<harness>/<version>`; our
`generated.at` is written once at creation (wim leaves the map untouched on update), where OKF's
is the last meaningful change. Fine as they are: `<id>-<slug>.log.md` sidecars (no front matter,
not named `log.md`, so skipped as non-concepts, OKF's shape anyway); format 1 logs with front
matter and no `type` (28 files, skipped); `README.md`, `BACKLOG.md` without `type` (skipped);
`.qa.yml`, notices' `.yml` (assets); `.anfs/` (outside). No file is named `index.md` or `log.md`.

### The coordinator's readings, checked

| Reading | Check |
|---|---|
| OKF REQUIRES `type` | **Confirmed**: "`type` is the only key that is always required" (4.1); a file without it is not a concept (3.2). Its values are free strings, usually Title Case with spaces (`BigQuery Table`, `Attested Computation`); our `item`, `unit`, `research` are fine. Not STI: "for routing, filtering, and presentation" |
| `generated: {by, at}`, `verified: [{by, at}]` are OKF maps | **Confirmed**, with two details: `generated.by` is required in it and `at` is optional; `verified` may be one bare mapping, and keeps every event as history (acorn's "the latest review" departs) |
| `superseded_by` is OKF's optional field | **Confirmed** (5.4, added in v0.3): one path, meaningful only with `status: deprecated`; the move-and-stub practice uses it |
| OKF's keys are snake_case | **Confirmed** for its keys (`okf_version`, `stale_after`, `superseded_by`, `usage_window`, `usage_count`, `last_modified`); but its extension prefix is hyphenated (`x-acme-owner`), and `type` values are free text |
| OKF has no created/updated fields | **Half right**: no created field; but `generated.at` *is* OKF's updated in meaning ("the last meaningful change to the content"), and `sources[].last_modified` is a source's. Ours writes `generated.at` once, at creation: with `created_at` added it would say the same thing twice unless it takes OKF's meaning |

## 3. Before implementing, and what we could use

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Required `type` | the one required key | 2.1, every record | none | keep | acorn 8a: keep it, for OKF |
| Provenance maps | `generated`, `verified` events, trust tiers | 2.1; `wim verify`; 0 verified in the store | small | keep, lift the tiers' names | Q6 would hide them |
| `generated.at` meaning | last meaningful change | creation, written once | small | lift | `created_at` now carries creation |
| Actors | `<producer>/<version>`, `human:`, `team:`, `process:` | 2.1 says so; the writer writes bare `claude-code` | small | lift | feeds 8c, 8g |
| Extension keys | `x-<producer>-<name>` | 2.9.2 `x-<name>`; acorn `x_` | small | keep `x-` | the reserved namespace |
| Lifecycle | `status`, `superseded_by` | 2.9.2: both; acorn drops `superseded_by` | small | keep | 0 in use, OKF's |
| Freshness | `stale_after` | none (standards, guides drift silently) | medium | lift | context rot is OKF's issue #63 too |
| Per-claim sources | `sources[]` + `[^id]` footnotes | research's prose "Sources" lists | medium | lift | machine-checkable provenance for research |
| The bundle's fields | root `index.md`: `okf_version`, `title`, `description` | README.md; `.anfs/store.yml` | small | lift | OKF tools find and pick the store |
| Directory indexes | `index.md` per directory, MAY be generated | `dsm doc list`, `wim list`, the ui | none | ignore | 2026-12-15: a committed generated index is a collision hot spot; consumers may build their own |
| `log.md` | newest-first dated history, no front matter | 2.5, the same shape, as `<id>-<slug>.log.md` | none | keep | ours already OKF's shape |
| Reserved names | `index.md`, `log.md` | no rule | small | lift | a document named so would be skipped |
| Attested Computation | sanctioned query + deterministic attester | none (rsm's counts are commands) | not a goal | watch | data-catalog shaped; maybe rsm's facts later |
| Validator | `skills/okf-generate/scripts/validate.py` (Apache-2.0) | `dsm validate` | none | integrate once | an outside check of the migrated store |
| v0.4 drafts | JSON Schemas, conformance suite, `verified[].digest`, typed `relations` (PR #51) | | | watch | may land before 1.0 and break |

**Ideas to lift**, each where it lands:

1. Keep OKF's maps and prefix as the standard's named exception (acorn Q6, Q8a, Q9, Q10;
   `records/zrh8r64lhz-naming.md`).
2. `generated.at` as the last meaningful change (wim and dsm write it when an agent rewrites a
   record's body; a state or field change does not), `created_at` the creation (FORMAT 3 2.1).
3. OKF's actor form everywhere an actor is written (the record writer's `generated.by`, `assignee`,
   `_by` values; acorn 8c, 8g).
4. A root `index.md` per store (front matter `okf_version: "0.3"`, `title`, `description`; a short
   hand-written body naming the top directories), and `index.md`, `log.md` reserved by dsm
   (FORMAT 3 section 1, a lint).
5. `stale_after` on living norms (standards, guides, the glossary), `dsm validate` warning past it
   (dsm, after FORMAT 3).
6. `sources` with `id`s and `[^id]` footnotes on research attachments, `dsm validate` checking the
   labels resolve (dsm, after FORMAT 3; OKF has no "read on" key: issue #30, so the date read goes
   in `x-anfs-read_on` or the title).
7. The trust tiers' names (unverified, machine-confirmed, human-reviewed) in `wim show` and the
   ui's document page (wim, dsm ui).

**Our distinct ground**: work and its state, progress from git, `after` and the ready queue,
questions, notices, ids and names, the cross-store references: OKF has none of it and, by its
maintainer's answer on `tasks.md`, does not want it. **Where we are behind**: freshness
(`stale_after`), per-claim provenance (`sources`), a store that says it is an OKF bundle.

**Risks**: maturity (v0.3, no releases, 2 contributors by the API, 25 commits since 2026-09-30,
48 open issues and PRs; before 1.0 a minor may break: two breaks in v0.3), governance in flux (a
Google CLA; PR #50 proposes MVG governance; the skills' front matter says `publisher: google`),
licence Apache-2.0 (ideas and code both free to take, with the notice). Lock-in: none, it is
Markdown and YAML. Unsure: whether v0.4 adopts `verified[].digest` or `relations` and in what
shape; how many consumers apply the "unknown `status` is not current" rule to MADR statuses.

## Recommendations

**Needs the person:** one answer each; "yes to all" is valid. These reopen parts of decided
questions, said where they do.

1. **Keep `type`** (closes acorn 8a): OKF's only required key, the one that makes a file a
   concept; it keeps its meaning (routing and presentation, not STI). Rec: yes.
2. **Keep `generated: {by, at}` and `verified: [{by, at}]` as OKF's maps**, a named exception
   like Q8b's CloudEvents names; the other pairs (`asked_by`, `raci`, `withdrawn`) still flatten.
   Reverses Q6 (decided yes) for these two only. Rec: yes.
3. **`generated.at` takes OKF's meaning**, the last meaningful change, bumped when an agent
   rewrites a record's body; `created_at` is the creation. Rec: yes.
4. **Keep the `x-` prefix** (OKF's reserved one), `x-anfs-<name>` for a key another tool shares.
   Reverses Q10's last part (`x_<name>`). Rec: yes.
5. **Keep `superseded_by`** as OKF's optional field (MAY, kept when written, on a deprecated
   document); the index still derives the successor when it is absent. Takes it out of Q9's
   drops; `report`, `v1_status`, `milestones` still go. Rec: yes.
6. **Actors in OKF's form**: `<harness>/<version>` (the record writer gets the version), `human:`,
   `team:`, `process:`, for `generated.by`, `assignee` and every `_by` value (feeds 8c, 8g); the
   852 bare `claude-code` stay as history. Rec: yes.
7. **A root `index.md` per store** with `okf_version: "0.3"`, `title`, `description` and a short
   hand-written body; no per-directory indexes; dsm reserves `index.md` and `log.md`. Rec: yes.
8. **FORMAT 3's section 6 names the remaining departures**: an ADR's MADR status reads as not
   current, an item's `state` is not OKF's `status`, our own keys are bare, `decision-makers`
   (MADR's) kept or not per Q10. Record, change nothing. Rec: yes.
9. **Follow-ups after FORMAT 3**, as ideas: `stale_after` on standards and guides (5), research
   `sources` with footnotes (6), the trust tiers' names in wim and the ui (7). Rec: yes, filed as
   ideas.
10. **Run OKF's validator once** on a scratch clone of the migrated store, in padlock's smoke
    (outside code: Python and PyYAML, in the job's scratch). Rec: yes.

**Follow-ups proposed** (not filed): idea, dsm: `stale_after` on living norms; idea, dsm:
research `sources` and footnotes; idea, wim: trust tiers shown; task, dsm: the record writer's
actor with its version; task, dsm: root `index.md` and reserved names (in Merge A if 7 is yes).

**Follow** (for almond, anfs-pu32, proposed, not written): "follow OKF to 1.0: v0.4's drafts (PR
#51: JSON Schemas, `verified[].digest`, typed `relations`) and issue #45; a pre-1.0 minor may
break FORMAT's borrowed fields."

## Sources

Read 2026-12-29, from a shallow clone of main at dfef2d1 (2026-12-09) and the GitHub API:

- [SPEC.md v0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md),
  [README.md](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/README.md),
  CONTRIBUTING.md, LICENSE.md (Apache-2.0).
- The skills: `skills/okf-generate/SKILL.md`, its `references/frontmatter.md`, `migration.md`;
  `skills/okf-consume/references/trust.md`.
- The example bundles: `bundles/acme_retail/index.md`, `bundles/acme_retail/log.md`.
- Issues and PRs (api.github.com, `issues?state=all`): #11 typed relations, #15 `tasks.md` (and
  its maintainer reply, 2026-12-08), #34, #42, #45 digests, #50 governance, #51 JSON Schemas and
  v0.4 drafts, #55, #58, #63 repo freshness, #64 late corrections.
- [Discussion #46](https://github.com/open-knowledge-format/open-knowledge-format/discussions/46)
  (front matter in non-root `index.md` and `log.md`).
- Numbers: api.github.com/repos/open-knowledge-format/open-knowledge-format (created 2026-10-07,
  pushed 2026-12-15, 933 stars, 55 forks, 48 open issues and PRs), `/contributors?anon=1` (2),
  `/commits?since=2026-09-30` (25), `/releases` and `/tags` (none). Its predecessor,
  GoogleCloudPlatform/open-knowledge-format, 1727 stars, last pushed 2026-11-18.
- Ours: the store scanned 2026-12-29 (1360 `.md` files; 145 without front matter or `type`, 110 of
  them logs; 852 `generated.by: claude-code`; 0 `verified`, `superseded_by`, `stale_after`, `x-`).
