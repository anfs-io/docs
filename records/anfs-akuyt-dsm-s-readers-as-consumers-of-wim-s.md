---
type: item
id: anfs-akuyt
title: "dsm's readers as consumers of wim's contract: index, Q&A, refs, attachments, validate"
kind: plan
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-o3ny7]
name: optic
created_at: "2026-12-28T11:25:27+08:00"
closed_at: "2026-12-30T13:14:49+08:00"
generated: {by: claude-code, at: "2026-12-28T11:25:20+08:00"}
---

# dsm's readers as consumers of wim's contract: index, Q&A, refs, attachments, validate

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): step (2) of Q8's order. Retargeted 2026-12-28 to
[pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md) once river
(anfs-wlhl8) and the task backends were dropped: no other backend, no overlay, no contract. Its
reason now is pasture's layers: dsm's commands are a client of the family tools, and the store
engine keeps the bytes, never the meaning.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `blocked_by_ids`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

Every dsm command that answers about items (show, list, search, ask, validate, the index's counts)
gets them from wim's commands, never from its own parse of the item files; the store engine under
Quire stops interpreting items' fields. This closes the "readers going to files" and "store engine
holding the model" rows of pasture's section 3.

- **The route** (padlock Q1 b, the person, 2026-12-28): dsm calling wim directly would be a
  dependency cycle (wim depends on dsm; `tests/calls.sh` refuses a call to an undeclared tool, and
  declaring wim in dsm's `depends:` is the loop `dsm -> wim -> dsm` that `ppm validate` fails). So
  dsm reaches a kind's tool by its declaration, as core's git hook runner reaches a package's checks
  (`distro/lib/anfs/git.sh:681-708`, from `ppm list --meta`, cached and refreshed as the kinds
  register is; the kinds register already holds each kind's tool, `ANFS_KIND_TOOL`,
  `distro/lib/anfs/kinds.sh:65`), declared in wim's `meta:` so the package graph still says the
  truth; never a bare `"$tool"` call that `tests/calls.sh` cannot see (calls.sh:33). island
  (anfs-l2a6f), sagebrush's second, uses the same route.
- **The id grammar** (padlock Q3, from pendant, anfs-9dfza, dropped): ids stay as they are, not
  configurable (pasture Q13's configurable scheme reversed). The grammar's two definitions
  (pasture section 3) become one, the store engine's, given out by `dsm store show --json`, and
  dsm's own copies read it: `dsm/bin/dsm:612`, `dsm/stores.sh:393`, `format/refs.sh:28`, `:61`,
  `format/migrate.sh:160`. The other tools' copies (wim's, rsm's, the ui's) are sagebrush's third
  (anfs-89xei); every copy is on resin's allow-list until then.
- **The index's links are the schema's references** (seaside, anfs-2ie2u, section 7 and Q1 of
  2026-12-29): wim's `links:` names every non-external reference field Quire's schema declares
  with `x-quire-association` (`unit_id`, `blocked_by_ids`; `epic_id` with crag), held equal to
  the schema by hearth's test (made exact here); `record_links(path, field, position, target_id)`
  gains `store_id` for an external entry (`external_blocked_by`), and `dsm show`'s refs and
  backlinks read them. The store engine still reads no Quire: it indexes the fields it is told
  hold ids, never their kind. `links:` then leaves `package.yml` in seaside's Step A, after this,
  the index learning the fields from wim by the route above (hearth Q3 b, open).

**Plan, undo and timings** (padlock, anfs-60e8g, Q12, Q16, Q17). Before any code, its agent
writes this item's Plan (the steps, the bats files by name, done-when) and logs it. Its undo: a
`git revert` of its merge on kernel main, and a revert of any document-store commit it made; after
its merge, before the next job starts, a smoke on a scratch clone of the document store (`wim
create`, `wim update`, `wim log create`, `wim validate`, `dsm validate`, the front matter of twenty
items diffed before and after). Its timings: the bench sets (`packages/wim/bench/run`,
`packages/dsm/bench/run`, best of 3) and the live set on a pinned docs commit (`wim validate`, `dsm
validate`, `wim graph show --json`, `wim show`, `dsm show`, `wim list`, `dsm search`, `dsm store
show --json`, agm's prompt hook; the writes `wim create`, `wim update`, `wim log create`; the
pre-commit `wim item validate --staged`), on main first and then the branch's under `ANFS_JOB`,
and the ui's item pages cold and warm; the before and after in its log and its merge. A regression
over 25% on a live read stops that merge for the person.

## Plan

The readers, from pasture's section 3 (kernel f5fbac00): the loader's second parse of every item's
fields with the alias rule and "active" (`format/format.sh:74-174`), and what runs on it (validate's
lint, git history, the documents' commands, migrate, the alias lookup `_fmt_find`); the index
telling an item, its attachments and its Q&A sidecar apart by a hard-coded `items/` path
(`index/index.sh:491-505`, `:726-771`) rather than the kind's declared place; references and
backlinks (`format/refs.sh:146-167`, `:284-292`); the Q&A sidecars (`format/qa.sh:478-490`, `dsm
ask|answer|wait`, `dsm question`); attachments (`dsm doc create --attach`); a notice's state from
its items (`format/notice.sh:91`); `path` in `--json` (concert Q10 keeps it). Each asks wim for an
item's meaning (its state, whether it is active, its aliases), by the route above, and the store
engine only for bytes. Progress from trailers needs only a resolvable id and stays as it is. What
optic leaves of these is sagebrush's third: its log says which.

Its place: after zinc (anfs-o3ny7), the store engine's write boundary, in the Quire chain; hearth
(anfs-vpwr0) before both, since the meaning wim gives (a state's category, what is active, an
item's aliases) is quire's data, the rules computed in wim (pasture Q4 a). optic stops the engine
reading items' meaning, zinc stops wim writing their bytes. Then seaside's Step A (wim's
references: `[lint: ref]` over every declared field, the external field split out, the list
filters for each reference and inverse) and sagebrush's three, and pasture's
items round (its section 7, venture's moved there). The agent writes the steps, bats files and
done-when here before code (the paragraph above).

Size (*unsure*, lamb): medium.

**The steps** (written 2026-12-30, job optic-build, on kernel main 1ea845ad: zinc merged), before
any code (padlock Q12):

1. **The route** (Q1 b): wim's `package.yml` declares the command that answers a store's item
   type, `meta: {dsm: {type: "item-type show --json"}}`; dsm finds the kind's tool in the kinds
   register (`ANFS_KIND_TOOL`) and that command by `ppm list --meta dsm.type`, cached as core's git
   hook runner caches its checkers (`#watch` lines, `_anfs_kinds_fresh`), and runs it once per store
   version (cached in the store's index directory, keyed by the store's version). `_DSM_ITEM_TYPE`
   (tests) names a JSON file in its place. No tool answering: dsm knows no meaning, and the rules
   that need it are not run.
2. **The meaning, from it**: a state's category (open, active, done, dropped) replaces dsm's own
   `done|dropped` and `draft|ready` reads: validate's "no name: an active item" (`_fmt_active`,
   `format.sh:194`, `:1086`), the glossary's open items (`glossary.sh:208`), a notice's status from
   its items (`notice.sh:90`: done, acting), migrate's closed_at from history (`migrate.sh:286`).
3. **The declared place**: the index, refs and Q&A tell an item's own file, its attachments and its
   sidecar apart by the type's declared directory (the kinds register's `place:`, dsm's
   `REC_DIR`), not a hard-coded `items/` (`index.sh:509-523`, `:744-771`, `refs.sh:146-167`,
   `:284-292`, `qa.sh:478-490`).
4. **The id grammar, one definition**: the store engine's, given out by `dsm store show --json`
   (`id_pattern`), and dsm's copies read it (`bin/dsm:652`, `dsm.sh:364`, `refs.sh:28`, `:61`,
   `migrate.sh:34`, `:160`).
5. **The index's links are the schema's references** (seaside Q1): wim's `links:` names every
   non-external association (`unit_id`, `blocked_by_ids`), quire's `data.bats` holding it exactly
   equal; `record_links` gains `store_id`, filled for an entry naming another store (`<store
   id>:<id>`, `{store_id, record_id}`); `dsm show`'s refs and backlinks read `record_links` too.

What it leaves (format.sh's v1 loader, `docs.sh`'s item attachments, rsm's and the ui's copies):
sagebrush's third (anfs-89xei), named in the log at the merge.

Tests: `packages/dsm/tests/meaning.bats` (new: the route, the cache, no tool, the stub), `index.bats`,
`refs.bats`, `qa.bats`, `notices.bats`, `glossary.bats`, `store-records.bats`, `migrate31.bats`,
`stores.bats`; wim's `quire.bats`; quire's `data.bats`; then wim's, dsm's and quire's suites;
`tests/ownership.sh`, `store-side.sh` (its debts of optic's taken off), `layering.sh`, `calls.sh`;
`anfs tool validate` wim, dsm, quire. Undo: `git revert` of its commit; an index rebuild (`dsm
index --rebuild`) after. Done when: merged ff-only, the tests pass but main's own fails, the smoke
and timings logged (a live read over 25% slower stops it for the person), this item done.

## Log

### 2026-12-30

- state: ready → done (claude): merged in kernel e1a10aaa, 59f7354f
- Merged ff-only to kernel main e1a10aaa, then 59f7354f. The first merge broke the live dsm validate (222 xref fails): with rsm installed, reports (id: prefix too) come first in the kinds register and became the items' directory; 59f7354f takes the id: prefix kind that declares type: (meaning.bats seeds the register reports first, failing without it); live dsm validate 0 fails since. Built: steps 1-4 (the route: the kinds register's type:, wim's items declare item-type show --json, cached beside the index per store version; categories for validate's name rule, the glossary, notices, migrate; the declared directory for the index, refs, Q&A; the id grammar once, dsm store show --json's id_pattern) and step 5's links (unit_id and blocked_by_ids, quire's data.bats exact). Left to sagebrush's third (anfs-89xei, on .store-side-allow): record_links.store_id and dsm show's refs and backlinks reading record_links (dsmd's view reads record_links too, runtime reads.go:161; the external field's split is seaside's Step A), the loader's second parse of items' fields, units/ in the index and refs, docs.sh's walk, search's and the Q&A list's item fields, completion's open items, refs' token check, rsm's create and update by text. Tests: dsm suites 151 ok (meaning.bats new, 4), wim, rsm, quire suites ok; core kinds-cache.bats 9-11 fail on main too; ownership, store-side (optic's debts paid or moved), layering, calls ok; tool validate wim, dsm, quire main's own fails only. Timings (load average 7-10, other agents running): main/after the merge (docs 2d6c8bb1/2ce270cb) wim validate 1730/1781 ms, dsm validate 5788/7002 (+21%: the type's call and its index check), graph 494/560, wim show 1660/1763, dsm show 1192/1249, wim list 467/540, dsm search 374/434, store show 121/133, agm hook 8028/8703, ui /items warm 54/55, item page warm 55/46; writes create 2434, update 5124, log 3044, validate --staged 316; smoke ok. bangle's 'before dill's phase 2 starts' cannot hold: phase 2a is running (another agent, its own files). No restart (no service's code changed).
- Steps written (job optic-build, kernel 1ea845ad): the route (wim's meta dsm.type, cached), categories for dsm's state reads, the declared place for the index, refs and Q&A, the id grammar's one definition, links the schema's references with record_links.store_id; what it leaves goes to sagebrush's third

### 2026-12-29

- Amended to seaside (anfs-2ie2u, section 7 and Q1 decided 2026-12-29): wim's links: names every non-external reference field the schema declares (unit_id, blocked_by_ids; epic_id with crag), made equal to hearth's test; record_links gains store_id for external entries, read by dsm show's refs and backlinks; links: leaves package.yml in seaside's Step A after optic (hearth Q3 b, open); Step A named in its place; the chain line on blocked_by_ids.

### 2026-12-28

- state: draft → ready (claude-code): padlock (anfs-60e8g) Q1 b decided and written in; after zinc in the Quire chain
- padlock (anfs-60e8g) applied: Q1 b, dsm reaches a kind's tool by its declaration, as core's git hook runner does, written into the spec; the id grammar's one definition and dsm's copies of it (Q3, pendant dropped); after zinc, the concrete item, not pasture (Q18); the standard paragraph (Q12, Q16, Q17).
- Pointed at pasture's follow-ups (2026-12-28): after hearth (anfs-vpwr0), the quire package, whose data gives the meaning wim answers with; zinc (anfs-o3ny7), the store engine's write boundary, named as its write-side counterpart, not a blocker.
- Retargeted (2026-12-28) to pasture (anfs-s38n0): after: anfs-wlhl8 (dropped) to anfs-s38n0; the spec and plan rewritten to the layers (dsm's commands a client of wim; the store engine keeps bytes, not meaning), the overlay and other backends gone, the readers cited from pasture's section 3. Title kept (wim update sets no title): its word contract is river's.
