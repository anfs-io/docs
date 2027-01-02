---
type: document
kind: research
created_at: "2026-12-24T04:36:20+08:00"
description: "The principle holds: 6 tools and 3 skills touch the docs store's files directly (24 places), the worst anfs bug's second copy of dsm's format; dsm reads space.yml itself in 4; a grep check can hold the paths, not the variables"
generated: {by: claude-code, at: "2026-12-24T04:31:17+08:00"}
---

# Research: dsm owns the docs store: other tools use its commands, never its files; anfs tool check holds it

For [anfs-860hm](anfs-860hm-dsm-owns-the-docs-store-other-tools-use.md).

Read against kernel `3f98a7ae`, runtime `f504cda`, extensions `4107bfe` (dsm 0.51.0), 2026-12-24.
Nothing changed but this item. The prototype check is a throwaway under the session's scratchpad
(`ownership/scan.py`, `ownership/private.py`), not committed.

## 1. The principle, as the person put it (2026-12-24)

One tool keeps each kind of thing; every other tool goes through its commands (or its library's
public functions, or the toolkit API), never reading or writing that thing's files. Added the same
day: when dsm needs something from a space.yml it calls `wsm ls --json`, `wsm show --json` or
`wsm repo list --json` and filters the JSON with jq; it never parses space.yml. wsm gains a filter
only where its JSON lacks something or is too slow (a per-space call in a loop).

The kinds register already says which tool keeps which kind (`anfs catalog kinds`: items, units,
docs and register are dsm's, class record; spaces wsm's; packages ppm's; containers pcm's; agents
agm's). What it does not say is which files and formats a kind is, so nothing can check it.

## 2. What dsm keeps

- The records: `items/<id>-<slug>.md` (front matter fields, `## Log`, `.log.md`, attachments
  `items/<id>-<slug>.<type>.md`), `items/<id>.qa.yml` (questions), `units/<unit>.md` (its
  generated `## Items`), documents at their type's home (`adr/`, `standards/`, `guides/`,
  `notes/`, `reports/`, `releases/`, `context/`, `GLOSSARY.md`), `notices/`.
- The store's settings, `.anfs/store.yml` (prefix, planned, priorities, docs), and the id
  allocation rule (prefix, 4 to 6 characters, slug of at most 40).
- The meaning of the `Dsm-Item:` trailer: writing it on a commit is everyone's (it is the
  contract: the hook warns, the skill says so); parsing it into progress is dsm's.
- Its state: the index and the store finder's cache (`$DSM_CACHE_HOME`: `<id>.sqlite3`,
  `stores.tsv`). Nothing outside dsm reads them (grep: no hit).
- Its section of space.yml, `stores:` (package.yml `meta.sections: {stores: dsm}`): dsm answers
  for it (`dsm section stores`), wsm writes it at `wsm new`.
- Not dsm's: the store's id is the repository's, `.anfs/id`, core's `lib/anfs/repo.sh`
  (`anfs_repo_id`, `wsm repo id`); dsm calls it. Prose in an item's body is its author's.

## 3. Outside dsm: who touches the docs store directly

Searched with the brief's `rg -L` over kernel, extensions, runtime, sdk and events, again with
`--hidden` (the first search missed every `home/.local/` file: rg skips dot directories, which is
where every tool's code is), then read each hit. 24 places in 6 tools and 3 skills.

### anfs bug (core, `distro/lib/anfs/report.sh`): 8, reads and writes

A second implementation of dsm's format for one kind of item, 2,062 lines in all, about 400 of
them the store's ("a docs store as the target", lines 764 to 1000, the list at 1505 to 1560).

| # | What | R/W | dsm command today |
| --- | --- | --- | --- |
| B1 | Finds a store around a file by its files: `.anfs/store.yml`, or `items/` and `units/` (`_anfs_report_store_at`); `check` tests `items/` is writable | R | `dsm show <path> --json` (its store); no `dsm store show --path` |
| B2 | Reads the id prefix from `.anfs/store.yml` with grep, else from the items' names, else the directory (`_anfs_report_prefix`) | R | `dsm store show --json` (`prefix`) |
| B3 | Allocates an id and makes a slug itself when dsm is absent (`_anfs_report_item_new`'s fallback, `_anfs_report_slug`: "as dsm makes a slug") | W | `dsm new item` (the fallback should not exist) |
| B4 | Overwrites the item `dsm new item` just made with its own whole text: `type, id, title, kind, state, report, aka, created, generated`, `## Spec`, `## Log` (`_anfs_report_item_create`) | W | none: `dsm new item` takes no body or extra fields |
| B5 | Rewrites `state:`, `closed:` and `## Log` lines with awk on close, reopen and note (`_anfs_report_item_update`) | W | `dsm state <id> done --note` (state and log); no log-only write |
| B6 | Finds a report's item by awk over `items/*.md` for `report:`/`aka:`, its Spec's mark line, else MIGRATION.md's rows (`_anfs_report_item_find`) | R | `dsm list --json` has `aka`; no lookup by alias, no `report` field |
| B7 | Lists reports: awk over the files `dsm list` returned for `report:`, `state:`, `title:`, the Spec's host line, the `Package:` line (`_anfs_report_store_entries`) | R | `dsm list --json` (state, title, aka); body lines: `dsm show --json` (`body`) |
| B8 | Commits the item through core's commit.sh with `Dsm-Item:` and `Generated-By:` (the sink, anfs-zf3vi; `new`, anfs-6o1zb) | W | dsm's writes commit themselves (`dsm state`); `dsm new item` does not |

It also reads nats's `link.env` for the bus role (another tool's file, in passing).

### rsm: 5, reads and writes

| # | What | R/W | dsm command today |
| --- | --- | --- | --- |
| R1 | Sources `~/.local/lib/dsm` and calls its private functions: `_stores_load`, `_project_here`, `_project_of_dir`, `_project_index`, `_locate`, `_canon`, `_frontmatter`, `_common_of`, and its arrays (`P_RCANON`, ...) | R | `dsm store show --json` (repos with their dirs), `dsm show <path> --json` |
| R2 | Reads `items/` and `units/` as of a past commit (`git archive` into a temp dir), parses their front matter and the `Needs the person:` line (facts.sh, claims) | R | none: no `dsm list --at <rev>` |
| R3 | Parses `Dsm-Item:` trailers from each repo's git log for its evidence, and an old store's `*-Item:` | R | `dsm list --json`'s `commits` (per item, not per window); no commits-in-a-window read |
| R4 | Classifies a store's paths by name (item, log, attachment, unit, adr, doc) | R | `dsm show <path> --json` (`type`) |
| R5 | Writes its report into the store (`reports/`, type report): front matter and body by hand (bin/rsm 480 to 493) | W | `dsm new doc --type report` makes the file, takes no body or fields |

The audit (anfs-2qwi5) renames and deletes inside exactly those private functions; R1 breaks
with it.

### vrm: 2, reads and writes

- V1 (W): writes the release's record, `releases/<name>-<version>.md` (type release), front
  matter by jq and yq and the body by printf (bin/vrm 628 onward); globs `releases/` itself.
  Today: `dsm new doc --type release` makes the file only.
- V2 (R): reads the gate's notes (rsm's report document) front matter `items:` with yq. Today:
  `dsm show <path> --json` gives `fields` and `items`: a switch, no new command.

### cxm: 2, reads and writes

- X1 (W): writes `context/<date>T<time>-<space>.md` (type context) by hand. Today: `dsm new doc
  --type context` without a body.
- X2 (R): globs `context/*.md` for the latest and reads its front matter (`_cx_fm`). Today:
  `dsm doc --json` (type, date, path) and `dsm show <path> --json` (fields).
- The rest of cxm is the model: `dsm store spaces`, `dsm store list`, `dsm list --json --repo`,
  `rsm activity --json`, and its header says "cxm calls dsm's and rsm's commands, never their
  internals".

### agm: 1, reads

- A1 (R): the guard's discovery reads each space.yml with yq for `stores:` (dsm's section) to
  leave the stores out of the guard (guard.sh 179, 218). Today: `dsm store spaces --json` gives
  each space's docs and register. (It reads `agents.hooks` the same way: its own section, but
  wsm's file; see 6.) agm's start hook runs `dsm list --state ready` (a command: fine); `agm
  work` touches no store.

### wsm: 3, reads and writes dsm's section

- W1 (W): `wsm migrate` rewrites `stores:` (old `role: docs|register` into `stores.docs`, deletes
  `stores.also`) (wsm 3875 to 4006).
- W2 (R): `wsm validate` warns of `stores.also` and `role:` (wsm 4309 to 4313), which `dsm lint`
  says too.
- W3 (R): `wsm role list|show` resolve each space's docs and register up the tree for the old
  shape: a second store resolution beside dsm's. Nothing in production: all three can go.

### Skills: 3, tell agents to write dsm's fields by hand

- `kernel/skills/dsm/references/method.md`: "set `state: done`", "write the log" by hand (should
  be `dsm state <id> done --note`).
- `extensions/skills/bug-fix/SKILL.md` step 6: a line in the item's `## Log`, committed by hand
  (no `dsm log` to call), and the close through `anfs bug close` (B5).
- `extensions/skills/project-eval/SKILL.md`: "the same file by hand" for a store not in format 2,
  and `grep -ril ... items/ notes/` (should be `dsm search`).
- The dsm skill itself says "read FORMAT.md before writing an item, a unit, a decision or a
  document by hand": right for prose, wrong for fields (see Q3).

### Clean

- dsm's ui plugin (`packages/dsm/ui`): typed toolkit-API calls only (`anfs.dsm.list`, `show`,
  `graph`, `store`, `state`, `set`, `answer`, `notice`, ...; `anfs.wsm.repo` once); no file read.
- The ui (`containers/ui`, ui-kit): `/items/...` are route words (the kinds register), no read.
- anfsd (runtime): the report sink only delivers to `anfs bug __sink --commit` since anfs-zf3vi;
  the harness's grants name dsm commands (`Bash(dsm new:*)`), which is a command list.
- The sdk: `generated/tools/dsm.rb` is generated from dsm's toolkit-API schema.
- events: `report.created` carries `item` (an id): a reference, fine.
- git hooks: the commit-msg warning is dsm's own piece (`anfs.d/dsm`); core's commit.sh only adds
  the trailers it is given.
- The website, infra, extensions' packages: doc references only (a unit named in a comment).

## 4. The other direction: what dsm reaches into

| # | What | Whose | Verdict |
| --- | --- | --- | --- |
| D1 | `stores:` (docs, register) read with `yq ea` over every space.yml whose path `wsm ls --json` gave (`stores.sh` `_pj_roles`) | wsm's file, dsm's section | parsing: the person's rule says no |
| D2 | `stores.also` read with yq (`_pj_spacefile`), for lint | same | old shape: delete |
| D3 | `notices.demand` (and `policy.notices.demand`) read with yq (`format/notice.sh` 195) | wsm's file; not a declared section of anyone's | parsing; and `notices:` should be dsm's declared section |
| D4 | the space's 10-character id read with awk from space.yml (`index/index.sh` 301) | wsm's | `wsm ls --json` has `id`: a switch |
| D5 | a space's parent worked out from its path id's prefix (`_pj_parent_of`) | wsm's tree | wsm knows it (`wsm role list --json`'s `parent`), `wsm ls --json` does not say it |
| D6 | the cache's freshness: mtimes of machine.yml, the organisations directory, the sources' home, each space's directory and space.yml | wsm's and core's layout | not parsing, but couples to their layout |
| D7 | the event log's files read by byte offset (`$ANFS_STATE_HOME/events/<space id>/*.jsonl`, index.sh) | core's (anfs event) | a file read; `anfs event ls` has no cursor |
| -- | `anfs source ls --json`, `wsm repo list --json`, `wsm ls --json` | | commands: fine |
| -- | git history (`git log` for trailers and progress) | no tool's | fine: git is the store's medium, and dsm keeps the trailer |
| -- | `anfs_repo_id`, core's libraries | core | public library: fine |
| -- | ppm's package metadata | | dsm reads none |

### Every piece of space information dsm needs, and where wsm gives it

| Need | Used for | wsm today | Gap |
| --- | --- | --- | --- |
| The installed spaces: path id, directory, 10-character id | each store's space, events' scope | `wsm ls --json` (`space`, `dir`, `id`) | none (D4 switches to it) |
| Each space's parent | the cascade up the tree (`dsm list --up`, register) | `wsm role list --json` (`parent`), an old-shape command | `parent` in `wsm ls --json` |
| Each space's `stores:` (docs, register names) | which repository is a space's store | none: `wsm show --json` has the raw text (`space_yml`) and `merged.values` (the policies only) | the declared sections' values in `wsm ls --json`, all spaces in one call |
| `notices.demand` | who may name a space Responsible | none | the same, once `notices:` is a declared section |
| Each space's repositories: id, dir, name, path, source | a store's tree: whose commits count | `wsm repo list --json` (0.6 s; dsm caches it) | none |
| The sources and their clones | `source:` entries, ids | `anfs source ls --json` | none (core's) |
| The spaces' home | where to look | `wsm home path`, `anfs_spaces_home` | none |
| Whether anything changed | the stores cache's freshness | none | a change stamp in `wsm ls --json` (or a `space.changed` event) |

Speed: `wsm ls --json` 0.55 s, `wsm repo list --json` 0.64 s, `wsm show <space> --json` 2.6 s
(here, warm). A per-space `wsm show` in a loop is out; the sections belong in `wsm ls --json`.
agm has the same need for `agents:` (its hooks) and would take the same field.

## 5. The other owners

- ppm: `anfs` itself reads ppm's tracker, `$PPM_STATE_HOME/installed`, in three places (the rpc
  declarations, distro/bin/anfs 1266, 1283, 1757) instead of `ppm list --json`; core's cli.sh,
  onboard.sh and skill.sh parse `package.yml` with yq or a read loop (`ppm list --meta` exists).
  Packages reading their own package.yml (txtx, firstmate) are self-reads.
- pcm: clean. Containers' hooks read `$PCM_STATE_HOME` but are pcm's resources, run by pcm.
- wsm: the most read around: dsm (D1 to D4), agm (agents.hooks, stores:), runtime's `space`
  package (parses space.yml itself for `agents:`, `approvals:`, `access:`), the ui's space page
  (parses the `space_yml` text wsm show returns).
- agm: its harness adapters (`agm.d/claude` and the rest) read `$AGM_STATE_HOME`: adapters of
  agm's contract, fine.
- anfsd: agm reads anfsd's run directories and pid file directly (`$ANFSD_STATE_HOME/agents/...`,
  `anfsd.pid`: 14 lines in bin/agm).

In passing, one line each:

- wsm implode deletes agm's and anfsd's state directories (wsm 712).
- core's stacks.sh and rename.sh read psm's state (`$PSM_STATE_HOME/skills.yml`).
- anfsd's `anfs-bus` reads nats's `server.conf` and `link.seen.*`.
- wsm show prints a skill's SKILL.md (psm's); the ui's skills view parses SKILL.md front matter.
- core (report.sh) reads nats's `link.env`.
- core calls dsm, an agents-layer tool, from report.sh: core may depend on core only (the layer
  marks); the check does not see it because layering.sh looks for stack names only.

## 6. The check: declare, detect, ratchet

### What is there

`tests/layering.sh` (git grep of tracked non-doc files for stack names, whole words) with
`.layering-allow` (`<path>:<term> <item-id> # why`, an entry that no longer matches is reported,
only an unlisted hit fails), run by `bats tests/layering.bats` and the pre-commit hook. `anfs
tool check <package>` (lib/anfs/tool.sh) runs one package's tools in a temp HOME and checks the
mechanical MUSTs, one row per check. Neither knows who keeps what.

### The declaration

On the kinds register, which already names each kind's tool:

```yaml
meta:
  kinds:
    - {name: items, class: record, noun: item, tool: dsm,
       files: ["items/*.md", "items/*.qa.yml"], fields: [state, kind, aka, needs, closed]}
    - {name: docs, class: record, noun: document,
       files: ["adr/", "notes/", "standards/", "guides/", "reports/", "releases/", "context/", GLOSSARY.md]}
  sections: {stores: dsm, notices: dsm}       # there already; notices: new
  keeps:                                      # what is not a kind
    files: [".anfs/store.yml"]
    trailers: [Dsm-Item]                      # writing one is everyone's; parsing it is not
    library: {dir: .local/lib/dsm, public: "dsm_*"}
```

Derived, nothing to write: each tool keeps `$XDG_{STATE,CONFIG,DATA,CACHE}_HOME/<tool>` and
`<TOOL>_{STATE,CONFIG,DATA,CACHE}_HOME`; each package keeps the functions its own
`home/.local/lib/<tool>/` defines with a leading `_` (private by name); wsm keeps `space.yml`, ppm
`package.yml`, psm `SKILL.md`, pcm `compose.yml` (the kinds register's manifest column).
Contracts are not violations: a drop-in directory (`imports.d/`, `anfs.d/`, `agm.d/`) and an
adapter its owner runs.

### What grep finds reliably

- Another tool's XDG directory written out (`XDG_STATE_HOME/pcm`, `.config/pcm/containers`) or
  its prefixed variable (`PPM_STATE_HOME`).
- A declared file name on the same line as a parser (yq, jq, awk, grep, sed, `File.read`,
  `YAML`, `os.ReadFile`): `space.yml`, `package.yml`, `.anfs/store.yml`.
- A declared path segment of a record kind (`items/`, `units/`, `context/*.md`).
- Front matter fields written or matched as text (`^state:`, `"closed: "`, `"type: item"`).
- A private function of a library the file sources (`_project_here` in a file that sources
  `lib/dsm`): the most reliable of all, since the names come from the owner's own definitions.

### What it cannot find

- A path held in a variable: agm's `yq ... "${file[$s]}"` and dsm's `yq ea ... "${files[@]}"`
  (both space.yml, from `wsm ls --json`'s `file`), vrm's `"$VS_DIR/$rel"` with `rel=releases/...`.
  Two of the three worst space.yml reads are invisible. The cure is the owner's: stop handing out
  the path (`wsm ls --json`'s `file`) and hand out the data instead (the sections).
- A path from another tool's JSON, then globbed (`jq -r .source` then `/releases/*.md`).
- A write by `git commit` of another store's file; a sourced library's globals by name (`P_STATUS`
  is dsm's and hrm's both: name collisions).

### False positives seen

- Doc references in comments and help, a unit's plan written as its path (the cli unit's 06) (59 lines, all in
  comments or help text: skip comment lines and a `units/<known unit>/` pattern).
- Messages and help text naming a path for the person (vsm's help naming `~/.config/fnox`,
  fleet-ui telling the person to edit pcm's `local.env`): skip `cli_cmd` help blocks and message
  strings, or allow-list them.
- Ordinary words: `releases/` in solana's and authentik's install scripts (not a store), `P_*`
  globals, a generic `_json` defined by one package and named by another.
- One line matching two rules is counted twice (an XDG directory and its variable).

### The prototype's counts (kernel and extensions, code lines, not comments)

`scan.py`: 198 lines in 42 pairs of (code's package, keeper), and 129 more in comments and doc
references that a check must skip. The pairs with more than one line:

| Code in | Keeper | Lines | What |
| --- | --- | --- | --- |
| core | ppm | 55 | the tracker (`PPM_STATE_HOME/installed`, 22 variable and 18 directory hits, mostly the same lines), `package.yml` parsed (15) |
| rsm | dsm | 26 | path classes (12), trailer parsing (7), private library (6), fields (1) |
| core | dsm | 17 | report.sh: front matter fields (11), store files (5), the trailer (1) |
| vsm | fnox | 17 | help text and the `imports.d/` drop-in: false positives |
| agm | anfsd | 15 | anfsd's run directories and pid |
| anfsd | nats | 9 | the bus's server.conf and link files |
| wsm | dsm | 5 | migrate's and validate's `stores:` |
| pcm | ppm | 4 | `pcm/legacy/` (old psm names) |
| c:postgres | pcm | 3 | a container's hook: pcm's own resource (mapping error) |
| core | psm | 3 | psm's skills.yml |
| nats | anfsd | 3 | anfsd's state |
| agm | dsm | 2 | the guard's `stores:` |
| cxm | dsm | 2 | the context glob (1), a message naming the trailer (1, false) |
| dsm | wsm | 2 | notices.demand and the space id from space.yml |
| pcm | psm | 2 | |
| ui | nats | 2 | |
| wsm | agm, anfsd | 2 each | implode's state directories |
| claude | anfsd | 2 | an adapter |

Plus 24 pairs with one line each (installers reading their own package.yml, adapters, messages).
`private.py` (private functions across a sourced library): rsm to dsm, 5 functions (`_canon
_locate _project_here _project_of_dir _stores_load`); one false pair (wsm to claude, `_json`).

Against the reading in 3 and 4: of the docs store's places the scan finds anfs bug, rsm, cxm's
glob, agm's guard, wsm's migrate and dsm's notices.demand and space id; it misses vrm (V1, V2), cxm's
write (X1), dsm's own stores read (D1) and agm's space.yml (variables, above), and rsm's write
(R5, a path from dsm's JSON). About two thirds by count, every write by a fixed path, none of the
writes by a variable.

### The check's shape

- A row of `anfs tool check <package>`, `keeps`: the package's code against every other installed
  package's declarations, comments and help skipped; fail on an unlisted hit.
- The same scan repo-wide as `tests/ownership.sh` beside `tests/layering.sh`, with
  `.ownership-allow` in each repo, `<path>:<keeper>:<what> <item-id> # why`, seeded once with
  `--print`, an entry that matches no more reported (delete it), a new one needing an item. The
  pre-commit hook runs it on the staged files, as it runs layering.sh.
- A warning for a keeper that hands out a path to its own file in its `--json` (`file`, `path` of
  a manifest), since that is where the undetectable reads start.

## 7. Fixes, ranked by the violation's risk

1. anfs bug's store target (B1 to B8): high. A second, partial copy of dsm's id, slug, prefix and
   front matter rules that dsm's changes do not reach (the audit's DSM_AGENT bug in front matter
   would not be fixed here), now on two paths (`new` and `__sink`), and core naming an
   agents-layer tool. Fix: `anfs bug` keeps its record and logs `report.created`; the item is
   dsm's, made by a dsm handler of `report.created` (anfs-9h15d's handlers) through `dsm new
   item`, closed by `dsm state`, noted by `dsm log`; until the handler contract lands, `anfs bug`
   calls `dsm new item --body - --aka <rid> --commit` once and nothing else, a debt listed.
   Delete about 400 lines of report.sh and most of report.bats's store tests (into dsm's).
2. rsm's use of dsm's private library (R1): high, because the audit (anfs-2qwi5) is about to
   change those very functions. Fix: `dsm store show --json` and `dsm show <path> --json`, or a
   small public `dsm_*` library (Q5). R2 and R3: medium, need `dsm list --at <rev>` and a commits
   read. R4: `dsm show --json`'s type. R5: `dsm new doc --from -`.
3. Documents written by hand (R5, V1, X1): medium; format drift that `dsm lint` catches late.
   Fix: `dsm new doc --type <t> --from -`. Reads (V2, X2): low, switch to `dsm show --json` and
   `dsm doc --json` now.
4. dsm parsing space.yml (D1 to D5): medium; a schema change in wsm breaks dsm's store finding
   silently. Fix: wsm's `wsm ls --json` gains `parent`, `sections` and a stamp; dsm filters it;
   D2 and the old shapes deleted (the audit's ~900 lines).
5. agm's guard reading `stores:` (A1): low to medium (a store guarded wrongly). Fix: `dsm store
   spaces --json`, or the same `sections` field from wsm; measure: the guard is a hot path.
6. dsm reading the event log's files (D7): low. Fix: `anfs event ls --after <cursor> --json`.
7. wsm's role list and migrate of `stores:` (W1 to W3): low, dead weight. Fix: delete.
8. The skills: low. Fix: method.md and bug-fix call `dsm state` and `dsm log`; project-eval calls
   `dsm search` and drops the by-hand fallback.

## 8. What dsm must add

| Command | For | Size |
| --- | --- | --- |
| `dsm new item ... --body -` (Markdown under the title, from stdin), `--aka <id>` (repeatable), `--field <k>=<v>` (a field FORMAT.md allows, such as `generated`), `--commit` (with `Dsm-Item:`, `--trailer`, `-m`, as `dsm state` takes) | B3, B4, B8 | ~120 lines and tests |
| `dsm log <id> <line> [--more -]`: a line under today's heading in `## Log`, committed | B5 (note), bug-fix step 6 | ~60 |
| `dsm show <aka>` and `dsm list --aka <id>` (an alias finds its item; `report:` folds into `aka:`) | B6, B7 | ~40 |
| `dsm store show --path <file>`: the store a path is in | B1 | ~20 |
| `dsm new doc --type <t> --from -` (front matter and body from stdin, checked against the type's fields, the path dsm's), `--commit` | R5, V1, X1 | ~150 |
| `dsm list --at <rev> --json` (the records as of a commit) | R2 | ~100; slow on the index unless it keeps snapshots |
| `dsm commits [--since --until] --json` (each repo's commits in a window, grouped by item, the untrailered ones) | R3, and vrm's gate through rsm | ~150; dsm already reads the trailers for progress |
| The toolkit API: `--grant read` on the new reads; the writes under the write grant, as `state`, `set` and `answer` are | the ui, a remote caller | per command |

`dsm show --json` (fields, body, type), `dsm store show --json` (prefix, repos with dirs, the
settings), `dsm store spaces --json`, `dsm doc --json` and `dsm state --note` exist and cover B2,
B7's body lines, R1's reads, R4, V2, X2 and A1 already.

## 9. anfs bug writing items itself: the verdict

The wrong direction. anfs-zf3vi was right that anfsd should only deliver, but it moved the
render into core's `anfs bug __sink`, so core kept writing dsm's records; anfs-6o1zb then made
`anfs bug new` write the item too, so there are now two writers of one dsm kind in core, both
past dsm's own write path (`dsm new item` makes the file, then report.sh overwrites it whole and
edits it with awk later). Keep from them: `report.created` carrying `item` (events REGISTRY), the
coordinator waking on it, commit.sh for a plain file. Undo: the item written by core. The item is
dsm's to make, from the event (a handler) or from one `dsm new item --body - --aka --commit`
call.

## 10. Cost and what it touches

- The check (declarations in about 15 package.yml files, `tests/ownership.sh` and its bats, the
  `anfs tool check` row, `.ownership-allow` seeded in kernel and extensions): ~400 lines, one job.
  Lands first, all hits listed as debts; the violations then go one by one, each deleting its
  lines.
- dsm's additions (8): ~650 lines with tests, two jobs. Do the audit's deletions (anfs-2qwi5)
  first so they are built on the smaller code; rank with the speed work (anfs-2nyqr: show,
  notice list and questions from the index; anfs-z0xaj merged; anfs-eoeiy): `dsm list --at` and
  `dsm commits` should read the index, not the files.
- anfs bug (1): -400 lines in report.sh, report.bats's store tests moved to dsm; reverses the
  item-writing half of anfs-6o1zb and the store half of anfs-zf3vi's sink; waits on anfs-9h15d
  for the handler, or takes the one-call stopgap now. anfs-6o1zb's open question (this Mac's
  `ANFS_REPORT_TO`) stands either way.
- rsm, vrm, cxm (2, 3): ~200 lines changed, mostly deletions; rsm's speed must be measured (a
  fork per read, where it read in process).
- wsm (4, 7): `wsm ls --json` sections, parent, stamp ~80 lines; deleting role list, role show and
  the `stores:` migration; dsm's stores.sh loses its yq (~-60).
- agm (5), the event cursor (6), the skills (8): small each.
