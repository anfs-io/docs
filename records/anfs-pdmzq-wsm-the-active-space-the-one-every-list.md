---
type: item
id: anfs-pdmzq
title: "wsm: the active space, the one every list and repo command follows from the directory"
kind: plan
state: ready
needs: person
tags: [christmas-2026]
name: nozzle
created_at: "2026-12-25T20:07:03+08:00"
generated: {by: claude-code, at: "2026-12-25T20:06:59+08:00"}
---

# wsm: the active space, the one every list and repo command follows from the directory

The person hit this in `~/.local/share/anfs/spaces/cnfs/technical/partitia` (the space
cnfs/technical, `ANFS_SCOPE=directory`):

```
$ wsm repo push -v
wsm: name the repositories to push, or --all for every one ahead of its upstream: cnfs/technical/docs, cnfs/technical/testbed, anfs/docs, anfs/runtime, anfs/events, anfs/sdk
$ wsm repo push -all
wsm: unknown option '-a'
```

**Decided:** (the person, 2026-12-25) when the current directory is inside a space, `wsm repo`
commands consider only that space's repositories (there: cnfs/technical's), not every space's.
Outside any space, all, as today.

**Decided:** (the person, 2026-12-25) a term, **active space**: the space whose context is active
(the one the current directory is in, or one named explicitly by a `--space` or space argument).
The consumers' glossary (kernel `docs/concepts/glossary.md`), the old words for it under Avoid and
carried through docs and help.

**Decided:** (the person, 2026-12-25) `wsm repo push --all` must work, and `-a` as its short form
(`-all` is not a form to support).

**Decided:** (the person, 2026-12-25) their question, to evaluate and build: should wsm have
library code so every subcommand is active-space aware? One shared function (the active space:
from an explicit argument, else the current directory, else none) used by every command that
lists or acts on several things; per command what the active space means; a way to widen the
scope from inside a space, by the REST grammar (anfs-gptfs).

**Decided:** (the person, via the coordinator, 2026-12-25) a bug in the same job: in cnfs, `wsm
repo ls` lists `cnfs/technical/anfs  dirty, unpushed` (the technical space's `{source: cnfs,
path: anfs}` entry, the cnfs source linked into the space), but `wsm repo push
cnfs/technical/anfs` says `no repository 'cnfs/technical/anfs' (wsm repo ls)`. Every id `repo
ls` prints resolves in every `repo` verb; for a source link, wsm pushes it itself or hands it to
`anfs source push`, and the message says what runs.

**Decided:** (the person, 2026-12-26) `--all-spaces` is replaced by `--space <space>,<space>,...`,
the keyword `all` meaning every space, for fine-grained selection of several spaces: each named as
wsm names a space anywhere, a name that matches no space exits 1 naming it; it replaces the active
space for that command. `--all-spaces` goes entirely (no alias). `all` becomes a reserved space
name.

**Decided:** (the person, 2026-12-26) wsm pushing sources should not be possible: `wsm repo push`
pushes a space's own repositories only; a source (a `source:` entry, linked into a space) is pushed
with `anfs source push`. This reverses the 2026-12-25 choice above ("for a source link, wsm pushes
it itself"): a spec, `--all` and `--space` pass a source link over, and naming one still resolves
(never "no repository") and exits 1 pointing to `anfs source push <source>`.

**Decided:** (the person, 2026-12-26) `wsm repo` skips source links entirely: every `repo` verb
(`ls`, `show`, `push`, `install`, `move`; lists, `--all`, `-a`, `--space`, a spec) leaves a
`source:` entry out, by the rule (a `source:` entry, never the name `anfs`); naming one by its id
exits 1 with `<id> is the source <source>, linked in: anfs source ls|push <source>` and its
`next:` line. Sources are `anfs source`'s (`ls`, `push`). This reverses the earlier choice that `ls`
and `show` keep showing source links; `repo install` keeps cloning a missing source (above).

## Plan

- [x] Reproduce `--all` and `-a` in a temp HOME with fakes.
- [x] One function, the active space, in wsm; every list and every action on several things uses it.
- [x] The widening flag.
- [x] A source link's id in push and show.
- [x] The glossary term and the rename through docs and help.
- [x] Tests (scope.bats, list.bats, sources.bats, agm's stubs), ownership, layering, calls, `anfs tool validate`.
- [x] The SDK regenerated and the ui's and fleet-ui's copies vendored again (the params changed).
- [x] `--space SPACES` in place of `--all-spaces`; `all` reserved (2026-12-26).
- [x] `repo push` never pushes a source; naming one points to `anfs source push` (2026-12-26).
- [x] Source links a space's repositories again in every `repo` verb; each clone pushed once (2026-12-27).

## Built (2026-12-25)

- **Reproduced** (temp HOME, local bare remotes): `--all` works, from a space's clone too (`-n
  --all` would push every space's ahead ones: the bug was point 1, not `--all`); `-a` was not
  declared (`-all` is `-a` then `l`: `unknown option '-a'`). `-a` is now `--all`'s short form.
- **The function**: wsm's `_active_space [SPEC] [list|action]`, which `_ls_scope` (wsm ls's, the
  space and below) became and `_spec_scope` (repo ls's and skill ls's, the organisation) is gone
  into: a SPEC named wins; none, with `ANFS_SCOPE=directory`, the command typed (scope.sh's
  `ANFS_SCOPE_RUN`) and no `--all-spaces`, the current directory's space and its child spaces (an
  organisation's root space or folder: the organisation; outside every organisation: every
  space). A list says it on stderr (`cnfs/technical and below (from the current directory);
  --all-spaces for every space`); an action with `-v` or `-n` (scope.sh's `anfs_scope_note`).
- **Per command**: `ls`, `repo ls`, `repo show`, `skill ls`, `policy ls` (lists) and `repo push`,
  `repo install`, `repo ssh`, `skill install`, `mcp apply` (actions on several spaces' things):
  the active space and below. `repo push --all` in cnfs/technical/partitia pushes cnfs/technical's.
  Unchanged, already the directory's: `event ls`, `exec`, `install`, `validate`, `migrate` (the
  space at `.`); `show`, `path`, `cd`, `remove`, `create`, `repo move` (a bare name from the
  directory, anfs-xt1ee). Unchanged by meaning: `implode` (the machine), `skill show`, `skill
  remove`, `id create`, `section list` (an argument required). A child space's folder now scopes
  to the child space, not its organisation (anfs-xt1ee's open question, settled by point 1).
- **The widening flag**: `--all-spaces` (no short form), on every command that follows the
  active space. By the REST grammar a list's narrowing is its arguments (`[pattern...]`: a SPEC
  names another space) and a flag means one thing in a tool: wsm's lists' `-a`/`--all` ("every
  organisation's") is renamed to it, since `repo push --all` means every one ahead; psm, pcm and
  ppm keep their organisation-level `--all` (other tools). agm, which calls `wsm ls|repo ls|skill
  ls --all --json` (the guard, its hooks, `validate installed`, `mcp list --all`), calls
  `--all-spaces` in the same commit.
- **A source link** (the person's bug): `repo push` takes a `source:` entry's id as `repo ls`
  prints it (`cnfs/technical/anfs`), in a spec and in `--all` too, and pushes the source's clone
  itself, by the same helper `anfs source push` is (lib/anfs/repo.sh's `anfs_repo_push_cli`: the
  same command, so no second tool is run), each clone once when none is named, and says so on
  stderr (`wsm: cnfs/technical/anfs is the source cnfs/anfs: its clone, ~/..., as anfs source push
  cnfs/anfs pushes it`; not with `--json`). This reverses "push passes a source over". `repo show`
  reads its id (the same clone in two spaces is no duplicate); `--new` never writes one into a
  source (`no id (a source's: not written)`). `repo install` took it already; `repo ssh` still
  passes it over (`anfs source ssh`'s).
- **The term**: `active space` in the consumers' glossary (kernel `docs/concepts/glossary.md`),
  Avoid: current space, the space you are in, the space around you; the uses renamed in the kernel's
  README, AGENTS.md, communication.md, events.md, the dsm guide, wsm's README and help, agm's
  comment. "scope" is not under Avoid: it is the developers' term for an event subject's token.
- **Tests**: scope.bats (three new: push in a space, `-a`/`--all`/`--all-spaces`, outside every
  organisation; repo ls|show, policy ls, repo install in a child space, another tool's run; a source
  link pushed and shown), list.bats and sources.bats (the new flag, the source link), agm's
  agm.bats, guard.bats, hooks.bats (their wsm stubs).

- **Commits**: kernel 2632302d (wsm, agm, docs, glossary), sdk bb65af0 (the schema and the Ruby
  stubs: wsm's `all_spaces`; the export from main also brought `anfs.source.path` and
  `dsm.store.path|cd`, there since kernel 2b942b53 and 11a0359c), kernel a0d4eb7c (ui and
  fleet-ui vendor sdk bb65af0). The live ui picks up the vendored SDK at its next restart.

## Built (2026-12-26): --space

`--all-spaces` (above) is gone, replaced as the person decided.

- **The form**: `--space SPACES`, a comma list, on every command that follows the active space
  (`ls`, `repo ls|show|install|ssh|push`, `skill ls|install`, `mcp apply`, `policy ls`). Each is
  a space as wsm names one anywhere (an id; a name from the active space, as `_spec_named` takes
  it; an organisation's name, its spaces; a glob, as a filter takes one), each with its
  child spaces; `all` (any case) every space. One that names no space exits 1 naming it (`wsm:
  --space: no space 'beta/nope'`, `next: wsm ls --space all`); with a SPEC (or names to `repo
  push`), given twice, or empty: 64. `repo push --space a,b` still needs `--all` (names or
  `--all`, as before). wsm's `_space_flag`, in `_active_space`; a spec may be a comma list inside
  wsm (`_spec_parse`, `_spec_match_path`).
- **The grammar's fit**: the lists (`ls`, `repo ls`, `skill ls`, `policy ls`) have a `space` key,
  so `--space VALUES` was already theirs, the filter flag (cli.sh's `--<key> VALUES`; a command may
  not declare an `--opt` of a key's name): wsm uses it, read from `CLI_FILTER[space]` as the active
  space and taken off, so the rows are chosen by space rather than filtered by the column
  (`--space acme` from inside `beta` lists acme's, which a filter of beta's rows could not). The
  actions have no `space` key and declare `--opt "--space SPACES"`. In the schema the lists keep
  their `space` filter param; the actions gain `space`; `all_spaces` goes. An RPC array for a
  list's `space` (the filter's repeated flags, AND) is refused (64): a list of spaces is one value,
  `"a,b"`.
- **Short form**: none. `-s` is `--source` on `wsm cd` and `wsm path`, and a filter flag has no
  short form.
- **all reserved**: a new kind of line in core's `distro/lib/anfs/reserved-names`, `<word> name
  <tool>` (a tool's keyword where a space is named), `all name wsm`. `_space_name_reserved` refuses
  it at every level, the organisation's segment too (`wsm create acme/all`, 64; `wsm validate`, an
  error on `id`); `anfs organization create all` refuses it (sources.sh's `gitsrc_reserved_name`,
  `_gitsrc_reserved`; its message now "a reserved word, the ui's or a tool's"). The ui reads only
  `top` and `resource` lines. No existing space or organisation is named `all` (`wsm ls --space
  all`, `anfs organization ls`).
- **agm**: the guard, its hooks, `validate installed` and `mcp list` call `--space all`; `mcp list
  SPEC --all` passes the SPEC alone (wsm refuses both).
- **Docs**: wsm's help and README ("The active space"), kernel AGENTS.md, the glossary's active
  space, sources-and-the-catalog.md (the reserved `all`).
- **Tests**: scope.bats (four new: `--space a,b` on the lists and actions, names, an organisation,
  a glob; `--space all` and the reserved name in create and validate; an unknown name, a SPEC with
  it, twice, empty, `--all-spaces` refused; `repo push --all --space a,b`) and list.bats, 38 ok;
  reserved.bats, organization.bats 24 ok; sources, repos, validate, mcp ok; agm's agm.bats,
  guard.bats, hooks.bats 51 ok; ownership, layering, calls ok; `anfs tool validate` wsm as on main
  (agm's grammar fail, `job add|new|list|remove`, is on main too); the SDK's 85 runs ok.
- **Commits**: kernel 65a1733f (wsm, agm, core's reserved-names and sources.sh, docs), sdk
  14d0554 (the schema and the stubs), kernel dbdf6c4d (ui and fleet-ui vendor sdk 14d0554). The
  live ui picks up the vendored SDK at its next restart. cnfs's partitia calls
  `wsm.space.list(**filters)`: a `space` filter there now selects spaces (an unknown name exits 1
  rather than listing none).

## Built (2026-12-26): no source pushed by wsm

- **repo push**: a `source:` entry is passed over again by a spec, `--all` (`-a`) and `--space`
  (and so is not in the usage error's list of ones ahead). Named by its id as `repo ls` prints it
  (`cnfs/technical/anfs`), it exits 1 before anything is pushed, `-n` too: `wsm:
  cnfs/technical/anfs is the source cnfs/anfs, linked in: push it with anfs source push cnfs/anfs`,
  `next: anfs source push cnfs/anfs` (the source's id as `anfs source ls` shows it). A space
  whose only entry is a source link: `no repositories in space '<id>'`, as before 2632302d.
- **Gone**: the push-a-source path (the source's clone through the link, each clone once,
  `_push_sources_say`); wsm calls no `anfs source push` internals beyond `anfs_repo_push_cli`,
  which its own push always used.
- **The other verbs**: `repo ls` and `repo show` read a source link (unchanged, marked by its
  `source` column); `repo ssh` passes it over (`anfs source ssh`'s, unchanged); `repo move` moves
  the link and the space.yml entry, never the clone (unchanged). There is no `repo pull` or `repo
  remove`; `wsm remove` takes the link only. `repo install` is the person's (below).
- **No RPC change**: no method or param changed; only `repo push`'s help text, which the SDK's
  generated comment for it repeats (it is regenerated with the next schema change).
- **Docs**: wsm's help (`repo push`, the repositories topic), README, kernel AGENTS.md.
- **Tests**: scope.bats (four: push refuses a source link by id, `-n` and with a space's own
  repository too, nothing pushed; `--all` and a spec skip it; `--all --space` and `--space all`
  skip it; repo show reads it) and sources.bats' source entry test; scope, sources, repos, list:
  56 ok. ownership, layering, calls ok; `anfs tool validate tool packages/wsm` 0 fails (its
  warnings as on main).
- **Commits**: kernel 7eaed240.

**Decided:** (the person, 2026-12-26) `wsm repo install` keeps cloning a source a `source:`
entry names that is not cloned yet (through sources.sh's `gitsrc_update`, as `anfs source pull`):
it only creates a missing clone, never changes one, and `wsm install` on a new machine needs it.
Nothing to build.

**Decided:** (the person, 2026-12-26) `wsm repo ssh` goes entirely (no alias, no message): a space's
clones' origin is not wsm's to switch. `anfs source ssh` keeps the `ssh` verb (anfs-gptfs renames
it, separately).

**Decided:** (the person, 2026-12-27) source links are a space's repositories again, for every
`wsm repo` verb (`ls`, `show`, `push` by name, spec, `-a`/`--all` and `--space`, `install`,
`move`), as before the exclusion: "if the user has made that symlink into sources, it's because
they want them there", so `wsm repo push -a` in a space with the anfs link pushes it. This reverses
the two 2026-12-26 decisions above that wsm never pushes a source and that `wsm repo` skips source
links.

## Built (2026-12-26): repo ssh gone

- **wsm**: `cmd_repo_ssh` and its `cli_cmd` gone; the repositories topic and the active space's
  comment no longer name it. `anfs_repo_ssh` (lib/anfs/repo.sh) stays: `anfs source ssh` uses it.
- **Docs**: wsm's README (its row, the active space's list of actions), kernel AGENTS.md, the
  space schema's `url` description, core's `verbs` (the `ssh` row names `anfs source ssh` only).
- **Tests**: manage.bats' repo ssh test and sources.bats' check gone; repos, scope, sources, list,
  manage 94 ok; ownership, layering, calls ok; `anfs tool validate tool packages/wsm` 0 fails; the
  SDK's 85 runs ok (RuboCop's 2 offenses are on main too). No caller in agm, extensions or
  cnfs/technical's partitia and testbed.
- **Commits**: kernel 69c658d0, sdk f1bcd60 (`wsm.repo.ssh` gone from the schema and the stubs),
  kernel b0ba2c0d (ui and fleet-ui vendor sdk f1bcd60). The live ui picks it up at its next restart.

## Built (2026-12-26): wsm repo skips source links

- **Landed** (kernel 86615610, sdk cfd6a42, kernel 55df998e: ui and fleet-ui vendor it): `wsm ls
  --json` gains `sources`, each space's `source:` entries by path, `{source, name, dir (the
  source's clone), status (the link's)}`, `{}` for none: how another tool finds the sources a space
  works on, with its space, without `repo ls`. agm's guard takes a space's own repositories from
  `repo ls` (a row with `source` left out) and its sources from `ls --json`'s `sources`; an
  `except` may still name one by its path. The live guard still covers `anfs/kernel`,
  `anfs/extensions`, `anfs/anfs` (`agm guard show anfs`).
- **Held, on kernel branch `nozzle-src`** (worktree `~/.local/share/anfs/work/nozzle-src-kernel`,
  rebased on 55df998e; commit "wsm repo leaves source links out"): every `repo` verb leaves source
  links out; `repo ls` loses `source` and `source_dir`; by id, `_repo_source_refuse` exits 1
  (`push`: `anfs source push <source>`; `show`, `install`, `move`, a bare name to `move` too: `anfs
  source ls <source>`); `repo move` no longer moves a link (its path still taken in the space);
  `repo install` lists no link already there. `wsm show` keeps a source among the space's
  repositories, `source` named (the ui's space page reads it there). Tests: scope.bats (new: repo
  ls leaves it out, by a spec, `acme/`, `--space`; show by id and `--new`; install by id and a
  missing link made), sources.bats, repo-move.bats, manage.bats; repos, scope, sources, list,
  manage, repo-move, install and agm's guard, hooks, agm: 189 ok.
- **Why held**: dsm counts a space's sources among its store's repos only through `wsm repo list
  --json`'s source rows (stores.sh's `_pj_lists`): merged alone, the anfs store would stop counting
  kernel, extensions and anfs commits. dsm's files are out of this job (the wim job is in them):
  `_pj_lists` must first add each space's `wsm ls --json` `sources` entry (`<space>/<path>`, its
  `dir`, `name`, space) as it adds a wsm repository now. Then merge `nozzle-src`, export the
  schema (`wsm.repo.list` loses `source`, `source_dir`; descriptions) and vendor it.
- **repo install's cloning of a missing source** is `_space_links`, shared by `wsm install` and
  `wsm repo install` (both clone a missing source, then link it).
- **Other callers checked**: agm's job (sources first from `anfs source`, then `repo list`'s
  clones), pim's deployments (a space's own repositories), the ui's Repositories kind (repo ls's
  rows) and space page (`wsm show`'s repos): none needs a source from `repo ls`. dsm's ui plugin
  reads `wsm.repo.list` too (dsm's files: unchecked beyond that).

## Built (2026-12-26): wsm's links absolute

- **Landed** (kernel 7e082e14, wsm 0.52.0-dev.2): a relative `space.yml` link broke when a space
  moved to another depth (rws -> rws/technical). `lib/anfs/link.sh` gains `ANFS_LINK_ABSOLUTE` (a
  shell variable, never exported: wsm sets it, ppm does not): plan, apply, `anfs_link_one` and
  `anfs_res_link` write the target's canonical path; a relative link to the right file is
  `replace` (the check marks it `_ANFS_REDO`, was `_ANFS_ABS`), so the next `wsm install`
  rewrites it; an absolute one already right stays; a non-link is never overwritten.
- **Each link wsm makes**: a space's files (`space.yml` and the rest) were relative, now absolute;
  its skills' links (`.agents/skills/<name>`, the harnesses' folders) were relative, now absolute;
  `wsm file adopt`'s link back was relative, now absolute; a `source:` entry's link (and `repo
  move`'s) was absolute already, to the source's directory where anfs keeps it.
- **Readers**: wsm's (`_leftovers_scan`, `_points_into`, `anfs_link_src_state`), `job.sh`,
  `commit.sh`, `rename.sh` and `cli.sh` take either form; agm, dsm and the ui read through the link.
- **Tests**: core link.bats (new: absolute mode), install.bats (new: a relative link rewritten,
  idempotent, a file never overwritten; a moved directory keeps its links), skills.bats (a
  relative skill link rewritten), move.bats; install, sources, list, manage, repo-move, move,
  skills, validate, core link, resource, skill, ppm plan: all ok; ownership, layering, calls and
  `anfs tool validate wsm` ok. `nozzle-src` merges with it cleanly (git merge-tree).
- **The live spaces keep their relative links** until the person runs `wsm install` on them.

## Built (2026-12-27): source links back in wsm repo

- **Undone** (kernel 4a8abbe6): 5915396e (every `repo` verb left source links out) and 7eaed240
  (`repo push` never pushed a source), by behaviour, not whole commits: `repo ls` has its `source`
  and `source_dir` columns again, `repo show` reads a link's id (`--new` never writes one), `repo
  install` links one by its id, `repo move` moves its link, `repo push` takes it by id, spec,
  `-a`/`--all` and `--space` and pushes the source's clone as `anfs source push` does, said on
  stderr. `_repo_source_refuse` gone. Kept: `repo ssh` gone (69c658d0), `--space`, the absolute
  links, the wim split.
- **Pushed once**: `repo push` pushes each clone once by its canonical directory, named or not (a
  source linked into two spaces, or named by both ids, is one row and one push), so a row's `pushed
  N` is what its upstream gained. scope.bats' new test checks the bare remote's count.
- **Kept**: `wsm ls --json`'s `sources`, agm's guard and dsm's `_pj_lists` (kernel 15f4b25f) and
  its and wim's ui plugins' reads of it: each sets repo ls's source rows aside and reads the same
  sources from ls, so they are right with the rows back and need no second change; only their
  comments changed.
- **SDK**: sdk 0bbc074 (`wsm.repo.list`'s `source`, `source_dir` back; the descriptions), kernel
  1def6061 (ui and fleet-ui vendor it). The live ui picks it up at its next restart.
- **Tests**: wsm scope (18), repos, sources, list, manage, repo-move, install: 135 ok; agm guard,
  hooks, agm: 51 ok; dsm store-records, store-config, store-migrate: 12 ok; ownership, layering,
  calls ok; `anfs tool validate tool packages/wsm` 0 fails; the SDK's 85 runs ok. The live `wsm
  repo ls` in the anfs space lists `anfs/kernel`, `anfs/extensions`, `anfs/anfs`.

**Needs the person:** `wsm ls` marking the active space (a column or a `*`): Claude did not
build it; the list starts at it and its stderr line names it. Rec: no mark.

## Log

- 2026-12-26 (claude-code): the person decided wsm never pushes a source; `repo push` passes source
  links over and refuses one by id, pointing to `anfs source push` (kernel 7eaed240); `repo
  install`'s cloning of a missing source handed back.
- 2026-12-26 (claude-code): the person kept repo install's cloning of a missing source; `wsm repo
  ssh` removed, `wsm.repo.ssh` gone from the SDK and the ui's copies (kernel 69c658d0, b0ba2c0d; sdk
  f1bcd60).
- 2026-12-26 (claude-code): the person decided `wsm repo` skips source links; `wsm ls --json`'s
  `sources` and agm's guard on it landed (kernel 86615610, 55df998e; sdk cfd6a42); the repo verbs'
  change is on kernel branch `nozzle-src`, held until dsm's store tree reads `sources`.
- 2026-12-26 (claude-code): wsm's links made absolute (a space's files, its skills', file adopt's;
  `source:` links were already): kernel 7e082e14, wsm 0.52.0-dev.2; the live spaces relink on the
  person's next `wsm install`.
- 2026-12-27 (claude-code): the person reversed the source-link exclusion; `wsm repo` takes source
  links again in every verb, each clone pushed once (kernel 4a8abbe6, 1def6061; sdk 0bbc074).
