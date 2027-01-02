---
type: item
id: anfs-860hm
title: "dsm owns the docs store: other tools use its commands, never its files; anfs tool validate holds it"
kind: plan
state: draft
unit_id: 1y234rcrkc
name: concert
created_at: "2026-12-24T04:36:20+08:00"
generated: {by: claude-code, at: "2026-12-24T04:31:09+08:00"}
needs: person
---

# dsm owns the document store: other tools use its commands, never its files; anfs tool validate holds it

The person's principle (2026-12-24): one tool keeps each kind of thing, and every other tool goes
through its commands, its library's public functions or the toolkit API, never its files. For
dsm: when it needs a space's facts it filters `wsm ... --json` with jq, never parses space.yml.
The evaluation, every place, the prototype check's counts:
[the research](anfs-860hm-dsm-owns-the-docs-store-other-tools-use.research.md).

## Spec

Today 6 tools and 3 skills touch the document store's files directly, 24 places: anfs bug 8 (core's
report.sh writes and edits items with its own copy of dsm's id, slug, prefix and front matter
rules), rsm 5 (dsm's private functions, the store as of a past commit, trailers from git log, its
report written by hand), wsm 3 (role list, migrate and validate of `stores:`), vrm 2 and cxm 2
(their release and context documents written by hand), agm 1 (the guard reads `stores:` from
space.yml); the skills tell agents to set `state:` and write `## Log` lines by hand. dsm, the other
way, reads space.yml itself in 4 places (stores:, stores.also, notices.demand, the space id),
works out a space's parent from its id, and reads the event log's files. dsm's ui plugin, cxm
(apart from its document), the ui, anfsd's sink, the sdk and events are clean.

The worst is anfs bug: two writers of a dsm kind in core (`new`, anfs-6o1zb, and `__sink`,
anfs-zf3vi), past dsm's own write path, from a layer that may not depend on dsm. Making `anfs bug
new` write the item itself was the wrong direction: the item is dsm's to make.

When this is done:

- When a tool's code reads or writes another tool's declared files, state or formats, `anfs tool
  check` and `tests/ownership.sh` shall fail unless `.ownership-allow` lists it with an item.
- When a report is filed into a document store, its item shall be made, noted and closed by dsm's
  commands only; report.sh shall hold no knowledge of `items/`, `.anfs/store.yml` or front matter.
- When rsm, vrm or cxm write a document, they shall write it with `dsm new doc --from -`.
- When dsm needs a space's stores, parent or tree, it shall filter `wsm ls --json` or `wsm repo
  list --json`; no dsm code shall read a space.yml.

## The rule, drafted

For kernel AGENTS.md, a section after Layering:

> ## One tool keeps each kind
>
> Every kind of thing has one tool, the kinds register's (`anfs catalog kinds`), which alone reads
> and writes its files, its state and its formats. Every other tool goes through that tool's
> commands (`--json`), its library's public functions, or the toolkit API, never the files, even
> to read them; a tool that needs something the commands do not give asks for the command. People
> and agents edit a record's prose by hand; its fields change through its tool. Checked by `anfs
> tool check` and `tests/ownership.sh`; a known debt is a line of `.ownership-allow` with its item.

For the anfs-tool skill (writing a tool), under what needs judgement: "Your tool keeps what its
package declares (`meta.kinds`, `meta.keeps`, its XDG directories). Another tool's records or
state are read through that tool's `--json` commands, never its files; if the command you need is
missing, file it on that tool rather than reading around it. Never hand out a path to your own
files in `--json` when the caller wants what is in them."

For the developers' glossary, no new word is needed: the kinds register's phrase, "a kind's tool",
says it, and `owner` is avoided (the consumers' glossary keeps it off organisations, and rsm's
audience `owner` is a seat). A new term only if the person wants one: "keeper" (Q2).

## Plan

Each step its own job; the check lands first with every hit a listed debt, then the violations go
one by one, each deleting its `.ownership-allow` lines.

1. The check: `meta.kinds[].files` and `fields`, `meta.keeps` (files, trailers, library's public
   prefix) declared in dsm's, wsm's, ppm's, pcm's, psm's, agm's and anfsd's package.yml; the XDG
   directories and private `_functions` derived; `tests/ownership.sh` with `.ownership-allow`
   seeded by `--print` in kernel and extensions; the `keeps` row in `anfs tool validate`; the
   pre-commit piece. ~400 lines.
2. The audit's deletions first (anfs-2qwi5: the old shapes, format 1), then dsm's additions:
   `dsm new item --body - --aka --field --commit`, `dsm log`, lookup by alias, `dsm store show
   --path`, `dsm new doc --from -`, `dsm list --at <rev>`, `dsm commits`; reads under `--grant
   read`. ~650 lines. Ranked with the speed work (anfs-2nyqr, anfs-eoeiy): the history reads go
   through the index.
3. anfs bug: the item made by dsm, from `report.created` (anfs-9h15d's handlers), or until then one
   `dsm new item --body - --aka <rid> --commit` call; close and note through `dsm state` and `dsm
   log`; report.sh's store section (~400 lines) deleted, its tests moved to dsm's.
4. rsm: commands for R1 to R5; measure the fork cost against the in-process reads.
5. vrm and cxm: `dsm new doc --from -` for the writes; `dsm show --json` and `dsm doc --json` for
   the reads (they exist: do these two now).
6. wsm: `wsm ls --json` gains `parent`, each declared section's value and a change stamp; dsm's
   stores.sh, notice.sh and index.sh filter it; `wsm role list|show` and the `stores:` migration
   deleted; agm's guard takes `stores:` from `dsm store spaces --json` (or the same field).
7. `anfs event ls --after <cursor> --json` for dsm's index; the skills (method.md, bug-fix,
   project-eval) call `dsm state`, `dsm log`, `dsm search`.

Asked (answered below):

1. Q1: Adopt the rule as drafted above, in kernel AGENTS.md and the anfs-tool skill? Recommended:
   yes, with the check (step 1) in the same release.
2. Q2: A word for it? Recommended: none new; say "a kind's tool" as the kinds register does, and
   never "owner". If you want one, "keeper" (`meta.keeps`), settled through domain-modeling.
3. Q3: Prose by hand, fields through the tool: people and agents keep editing an item's Spec and
   body as Markdown, while state, needs, aka and the Log go through dsm's commands? Recommended:
   yes; tools never write either.
4. Q4: anfs bug's item: dsm makes it as a handler of `report.created` (anfs-9h15d), anfs bug only
   records and logs; or anfs bug calls `dsm new item --body - --aka --commit` once? Recommended:
   the handler as the end state, the one call as the stopgap now; and reverse the item-writing
   half of anfs-6o1zb and the store half of anfs-zf3vi's sink.
5. Q5: rsm reads dsm in process for speed: give dsm a small public library (`dsm_*` functions,
   documented, the underscore ones never called from outside) or commands only? Recommended:
   commands, and a public library only where a measured read is too slow.
6. Q6: wsm: `wsm ls --json` gains `parent`, the declared sections' values (stores, notices,
   agents, ...) and a change stamp, so dsm and agm stop reading space.yml; and `notices:` becomes
   dsm's declared section? Recommended: yes to all; and delete `wsm role list|show` and the
   `stores:` migration (nothing in production).
7. Q7: The documents rsm, vrm and cxm write (report, release, context): through `dsm new doc
   --type <t> --from -`, though FORMAT.md 2.5 recorded them as those tools' writes? Recommended:
   yes; FORMAT.md then says each is written through dsm.
8. Q8: The check: `meta.kinds[].files` plus `meta.keeps` in package.yml as the declaration, and
   `.ownership-allow` as a ratchet beside `.layering-allow`, failing from day one on new hits only?
   Recommended: yes; also warn when a tool's `--json` hands out a path to its own manifest
   (`wsm ls --json`'s `file`), since a path in a variable is what grep cannot see.

## Q10's last part: wsm ls --json's file (2026-12-28)

Built of Q10: the ratchet's hand-out rule, rsm's bodies through dsm, hrm's block from wsm's
sections, dvm without the file (kernel 5f02bda4; the log). Not built: wsm ls --json's `file` going.
Its callers, found first as Q10 asked, use it three ways, and only the first has a replacement:

- read a block by its path: hrm's seats (moved to `sections.hrm`); rsm's entries read `rsm.reports`
  from the space.yml that `dsm store show --json`'s `file` names (dsm passes wsm's on);
- write a block: `hrm seat create|remove` write `hrm.people` into the file (wsm has no command that
  writes a package's block);
- watch it, to know when a cache is stale without running wsm: agm's guard cache
  (guard.sh), agm's hooks (hooks.sh), dsm's stores (stores.sh, PJ_WATCH); `stamp` says the same,
  but only by running `wsm ls` (0.7 s), which is what the caches are there to skip (the guard runs
  on every edit).

Also: agm's `_agm_space` keeps it as AGM_SFILE (coordinator.sh's _CO_SFILE), wsm's projection on
the bus carries it (`space.<host>.<id>`, runtime's projection.go lists it), and the SDK's generated
wsm model has the attribute (it follows the schema). No cnfs caller reads it.

**Needs the person:** how `file` goes. a) Keep it as the space.yml's path for writing a package's
own block and for watching, never parsed by another tool for another's block (the allow lines stay
until wsm has the commands); b) wsm gains `wsm space block update <space> <package> <path>=<value>`
(a package writes its own block through wsm) and the caches key on a stamp wsm keeps cheaply (one
file per host it rewrites on any space.yml change, which they watch), then `file` goes with its
allow lines. Rec: b, as its own item after this one closes; a until then.

## Log

### 2026-12-28

- Q10 landed but wsm's file: the hand-out rule is the ownership ratchet's ([handout]: a file, manifest or <x>_file key in a kind-keeper's --json; a record's path, a record kind's commands and validate rows exempt), anfs tool validate's keeps row the same rule (fail, not warn), seeded with wsm, hrm, dsm, rsm, cxm, wim; rsm reads a report's body through dsm show --json; hrm reads its block from wsm ls --json's sections; dvm takes no file. AGENTS.md and the anfs-tool skill say it. kernel 5f02bda4. Tests: ownership.bats 13 (one new), rsm 31, hrm 28, dvm 17 (15, anfs device, fails on main too), anfs tool validate hrm dvm rsm as on main. Left: wsm's file itself (Needs the person, above); no cnfs caller reads it.
- Step 7 landed: dsm's index reads the event log through core's cursor (anfs_event_from from meta's event_cursor; freshness by the new anfs_event_cursor_current, one stat), one row per event id (schema 17, event_files gone), its .ownership-allow line gone; core's cursor reader skips a large offset with dd (dsm show on this store 1.05 s before and after, 20663 events either way). The skills' half was done before (extensions cd04a1e, 2d818ac; kernel 67e87f70): method.md, bug-fix and project-eval use wim and dsm, no file edits. kernel d593cd3a. Tests: dsm index 7, search 7, qa, commands, wim index ok; core events.bats 40 ok (one new); ownership, layering, calls ok.
- Decided (the person, 2026-12-28): Q9 and Q10 (the review's) y all. Q9: package.yml the one declaration of a document type's tool and place; a child store's store.yml only its values; dsm validate refuses an undeclared type (built in venture's items round). Q10: a record's path stays; bodies through --json; wsm ls --json's file goes after its callers; a ratchet in tests/ownership.sh.

### 2026-12-24

- Q5: dsm's keeps.library gone (anfs/kernel f5259545); the calls ratchet (tests/calls.sh, anfs-vkbjd) flags a tool loading another package's library; anfsd's waits on anfs-1e99h
- Q4 built (claude-code, 2026-12-24), merged to main, not pushed: anfs bug writes no item and calls no dsm command
  kernel 398dd63b: report.sh's docs-store half deleted (the store finder, the item render, new's item and report.created's item=, list's store entries, check's store row, the bus role; -316 lines), report.bats's store tests replaced by one (a file in a store is a plain file: no dsm call, no item=, another host's event nothing; 48/48 after the rebase); AGENTS.md, core README, .ownership-allow's why. runtime d52c5b7: the sink takes this host's events only (Sink.Role, the hub's forwarding and its test gone; the sink stays: it renders and commits the report file); go test ./internal/sink ./cmd/anfsd ok. extensions e99fb4b: bug-fix, a report has no item. ownership.sh, layering.sh 0; anfs tool check core exit 0. Live through the source links; anfsd not rebuilt (its v0.51.0 still hands a hub other hosts' report.*, which __sink now ignores).
- Commit trailers: dsm reads the split form, the commit-msg piece refuses it, the index keeps every trailer (kernel d4ae622f)
  One reader, kernel `packages/dsm/home/.local/lib/dsm/trailers.awk`, for the index, `dsm commits`,
  progress without the index and the commit-msg piece: a trailer is a `Key: value` line (folded
  lines continue) in a paragraph after the subject whose every line is one; prose never counts.
  Counts on this store's repos (the 2026-12-23 window, +0800, `dsm commits --since @1797955200
  --until @1798041600`): 286 of 458 commits named an item before, 447 after (the 161); all time
  1632 of 4027 before, 2020 after; progress (code repos only) 252 items with progress before, 256
  after, their merged commits 802 → 859, unmerged 19 → 20; index and files agree.
  The commit-msg piece, in a repo a store counts: a `Dsm-Item:` in a paragraph above the last is
  refused, naming the fix (one block at the end, `git commit --trailer`, the message kept); none at
  all stays a warning. The index (schema 11) keeps every trailer (`commit_trailers`: key, value,
  final); `dsm commits --trailer KEY[=VALUE]` (key in any case, `--json`) filters through it, the
  messages read when there is no index (2474 commits with this session's `Claude-Session`).
  Tests: commands, index, hooks, search pass (32); the whole dsm suite 132 (search.bats's schema 10 → 11); ownership.sh 0; tool
  check unchanged. bench 1k median of 9, show/show.json/list (s): before 0.487/0.549/0.458 and
  0.513/0.582/0.436, after 0.476/0.576/0.456 and 0.483/0.555/0.475 (noise). Layering: the
  pre-commit now runs; dsm.sh's two `claude-code` examples dropped, the tests use `Agent-Session`.
- rsm onto dsm's commands, its 8 allow lines removed
  rsm's 8 `.ownership-allow` lines removed (kernel `f1a3adac`, `e5e2676a`): rsm sources no dsm
  library and reads none of the store's files. dsm gained `new doc -n` (where it would write: path,
  type, exists, url), `needs_at` (the marker's line, list and show; index schema 10), `doc
  --front-matter`, `store show` with no store (the current directory's), `commits --item a,b`; each
  with a grant test in `commands.bats`; `new item -h` at 25 lines. rsm asks `store show/list`,
  `list --at`, `unit list --at`, `doc --front-matter`, `question`, `commits`, `new doc -n/--from`,
  the reads at once. Left: facts.sh's `git log -p` (anfs-y7xwg, anfs-3l4nz); rsm still reads a
  report's body by the path dsm hands out, and the git diff of the store's Markdown (decisions).
  Changed: trailers are now read as dsm reads them (git's trailer block), so a `Dsm-Item:` line
  above a blank line and `Co-Authored-By:` is none: in the 2026-12-23 window 161 of 447 trailered
  commits (most docs commits) name no item for rsm now, as for dsm's progress; for the person:
  make dsm (and its commit-msg piece) read such a line, or keep the trailer block strict.
  Tests: dsm commands/index/search, rsm's 4 files (26), ownership.bats pass; ownership.sh 0;
  tool check no new fail. bench 1k (median of 3) show/list/lint 0.423/0.422/1.590 s before,
  0.415/0.423/1.588 after.
- dsm's side landed (kernel ea72b7e7, c8ae675b, bf8c9b02, 39025233, 24f4be53, 3adec5ec; extensions cd04a1e), on the recommendations (Q3, Q4, Q5, Q7).
    - The commands, each `--grant`ed, tested (commands.bats): `dsm new item --body - --aka --field
      --commit -m --trailer` (73 on an alias taken), `dsm log <id> <text> [--more]`, an item found by
      its alias (aka, report: folded in; index schema 9), `dsm store show --path`, `dsm new doc --from
      - --name --replace --commit` (types report, release, context), `dsm list --at <rev>` and `dsm
      unit list --at`, `dsm commits [--since --until --item]`, `dsm show --front-matter`.
    - anfs bug: a document store's report is dsm's item through those commands; report.sh's copy of dsm's
      format (about 235 lines) gone, the sink's store half commits nothing (dsm does); the runtime's
      sink is unchanged. dsm is optional (`command -v dsm`; none: the plain file or GitHub, as
      before). Layering: dsm is not a term of tests/layering.sh (kernel, layer agents), so
      `.layering-allow` cannot carry the line; the optional call with core's tests stubbing dsm
      (report.bats) is the shape.
    - vrm's release record and cxm's context record are written with `dsm new doc --type <t> --from
      -` and read with `dsm doc` and `dsm show --front-matter`; skills method.md, bug-fix and
      project-eval use dsm log, dsm state, dsm unit list and dsm search, not the files.
    - D1 to D5: dsm reads no space.yml; stores:, parent, notices.demand and the space id come from one
      `wsm ls --json` a process (its `sections`, `parent`, `id`).
    - `.ownership-allow` lines removed: report.sh's two (one left, a false positive: anfs bug's own
      "closed: <reason>" Status), vrm's two, cxm's two, notice.sh's and index.sh's wsm:spaces.
    - Left: rsm (R1 to R5: its report's path is needed before it is written, `dsm new doc -n` or
      similar; `_rs_units` needs the waits' line numbers), its eight lines; upgrade.sh's (not a
      store's), index.sh's anfs:events (step 7), wsm's dsm:section (own-wsm's).
    - bench/scale 1k, median of 5 (s), before (2829767b) and after (3adec5ec): show 0.489 / 0.416,
      show.json 0.566 / 0.471, list 0.444 / 0.422, list.json 0.216 / 0.207, search 0.160 / 0.152,
      lint 1.802 / 1.606, lint.again 1.780 / 1.599.
- Step 6, wsm's side, and agm's reads landed, on Q6's recommendation (kernel `f5661a59`,
  extensions `7a563f5`, sdk `3f071b9`). `wsm ls --json` and `wsm show --json` gain `parent` (the
  nearest space above, null at a root), `sections` (`stores`, `notices`, `agents`, `approvals`,
  `access`, `dispatcher`, `rules`, `post_merge`, `reports`, `context`, `people` as written, the
  documents merged, a key absent when the file has none) and `stamp` (the space.yml's git blob
  hash); every old key stays. One yq and one `git hash-object --stdin-paths` for all the spaces,
  started before ls reads the rest and read after it, `--json` only: `wsm ls --all --json` 0.68 to
  0.72 s before, 0.69 to 0.74 s after (13 spaces, `--time`, interleaved; plain `wsm ls` unchanged).
  agm reads no space.yml now: the guard's discovery (A1: `agents.hooks` and `stores:`), the hooks'
  cascade, `agm guard show`'s layers, the declared agents and an agent's entry all filter `wsm ls
  --json`'s `sections`; its `.ownership-allow` line (guard.sh's `dsm:section`) removed. The SDK's
  schema and stubs regenerated (`bundle exec rake`: 81 runs, RuboCop clean). Tests: list.bats 21
  (4 new: parent at a root and a child space, sections with stores and two documents, the stamp
  changing with the file, show's three), manage.bats 39, agm's suites 120 (one new: the guard from
  `sections`, the file empty), claude's guard.bats 5; the whole wsm suite 283 of 286 before the
  key lists were updated, its one other failure (coordinator.bats 1, `WSM_SPACES_HOME` from wsm.sh)
  failing on main too; `tests/ownership.sh` clean; `anfs tool check` wsm and agm no new fail.
  Not done: dsm's reads (D1 to D5: its stores.sh, notice.sh and index.sh filter `sections`, after
  the dsm-speed work), `notices:` as dsm's declared section, and deleting `wsm role list|show` and
  the `stores:` migration (the person's to confirm, Q6); runtime's `space` package and the ui's
  space page still parse a space.yml themselves (they could take `sections` the same way).

- Step 1 landed (kernel `0e5c9235`, extensions `56bf855`), on Q1, Q2 and Q8's recommendations: the
  rule in core AGENTS.md ("One tool keeps each kind", after Layering) and the anfs-tool skill ("What
  it keeps"), no new word. The declarations in package.yml: `meta.kinds[].files` and `fields`
  (dsm's items, units, docs, register), a resource kind's manifest, `meta.keeps` (state, files,
  trailers, library, tool) for dsm, wsm, ppm, pcm, agm, anfsd, nats, cxm, psm, pmm, rsm, vrm, hrm,
  fleet, dvm, iso, pim and core's event log. `lib/anfs/ownership.sh` (the rules and the scan: git
  grep -F on each rule's needle, then awk; comments, messages, help with `<placeholders>`, a
  package's own manifest, docs and tests left out), `tests/ownership.sh` (the ratchet, the shape of
  layering.sh: `--cached`, `--print`, paths; a stale line said, a line with no item fails) and
  `anfs tool check`'s `keeps` row (the same scan on one package; a warn when a kind's tool hands
  out `file` in a list's or detail's --json: dsm, wsm, rsm, hrm, dvm today). `.ownership-allow`
  seeded with every hit: kernel 65, extensions 5; by tool ppm 23, dsm 17, psm 8, anfsd 6, pmm 3,
  nats 3, anfs (the event log) 3, wsm 2, vrm 2, agm 2, stm 1. The document store's are this item's
  (20, each naming its step); the rest are anfs-y7xwg (ppm, 20), anfs-72pd1 (anfsd, nats and the
  event log, 11) and anfs-3l4nz (psm, pmm, vrm, stm, agm, 19). One is not a store's:
  `upgrade.sh`'s read of the kernel's `docs/releases/*.md`, which the docs glob cannot tell apart.
  Not seen, as the research said: paths in variables (dsm's and agm's space.yml reads, vrm's and
  rsm's writes by a path from JSON). Tests: `bats tests/ownership.bats` 10 of 10 (a planted hit
  of each rule fails, an allowed one passes, a fixed hit's removed line passes, the keeps row, both
  checkouts clean); `source.bats -f 'catalog kinds'`, `fleet.bats -f 'nodes is a kind'`,
  `list.bats -f 'list --meta'` pass. `layering.bats`'s real-checkout test fails on main as before
  (292 hits either way, none in these files). Not done: the pre-commit piece (core's hook running
  `tests/ownership.sh --cached`, as for layering), left for its own job while others work in
  kernel tonight.

- The person (2026-12-24): the check lands with today's violations, then agents fix them without
  waiting ("You don't have to wait for me on that"). The agents proceed on the recommendations
  above; the questions stay open for the person to confirm or revise. No new glossary word.

- The evaluation and the prototype check (kernel `3f98a7ae`, runtime `f504cda`, extensions
  `4107bfe`): the research. No code changed.

**Decided:** (the person, 2026-12-25) Q1 confirmed: the rule as drafted, in kernel AGENTS.md and the anfs-tool skill, with the check in the same release (done). Q2: no new word; "a kind's tool", as the kinds register says.

**Decided:** (the person, 2026-12-25) Q3 confirmed as a principle: prose (an item's description, Spec, body) is edited by hand; fields (state, needs, aka, the Log) only through dsm's commands; other tools write neither. The command names follow the REST grammar (anfs-gptfs), e.g. `dsm state` and `dsm log` become the item's update and its log's create: the rule stands, the names move. Q4: no stopgap: `anfs bug` writes no item and calls no dsm command now; its item-writing half (anfs-6o1zb) and the store half of anfs-zf3vi's sink go; the item is made by the end state only, `agm message`'s callback (anfs-l0jgc, anfs-iwpr3), and until it lands a report makes no item.

**Decided:** (the person, 2026-12-25) Q5: commands only: no tool loads another tool's library (core's is the only shared one); dsm's `keeps.library` goes now (nothing outside dsm loads it); anfsd's goes with anfs-1e99h (agm and anfsd over the bus); the ownership check flags a tool loading another package's library.

**Decided:** (the person, 2026-12-25) Q6: the open parts: `notices:` becomes dsm's declared section (the sections contract), and `wsm role list|show` is deleted (agents' roles are agm's). Done before: `wsm ls --json` gives parent, the sections and a change stamp. Waits on the space.yml format review (filed today), so the section lands under its new key once.

**Decided:** (the person, 2026-12-25) Q7 and Q8 confirmed, both already built (rsm and cxm write through `dsm new doc --from -`; the check with `.ownership-allow` as a ratchet). The extra rule (warn when a `--json` hands out a path to a tool's own files) is the check's next rule.
