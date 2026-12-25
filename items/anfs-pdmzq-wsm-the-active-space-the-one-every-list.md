---
type: item
id: anfs-pdmzq
title: "wsm: the active space, the one every list and repo command follows from the directory"
kind: plan
state: ready
needs: person
tags: [christmas-2026]
alias: [nozzle]
created: 2026-12-25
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

## Plan

- [x] Reproduce `--all` and `-a` in a temp HOME with fakes.
- [x] One function, the active space, in wsm; every list and every action on several things uses it.
- [x] The widening flag.
- [x] A source link's id in push and show.
- [x] The glossary term and the rename through docs and help.
- [x] Tests (scope.bats, list.bats, sources.bats, agm's stubs), ownership, layering, calls, `anfs tool validate`.
- [x] The SDK regenerated and the ui's and fleet-ui's copies vendored again (the params changed).
- [x] `--space SPACES` in place of `--all-spaces`; `all` reserved (2026-12-26).

## Built (2026-12-25)

- **Reproduced** (temp HOME, local bare remotes): `--all` works, from a space's clone too (`-n
  --all` would push every space's ahead ones: the bug was point 1, not `--all`); `-a` was not
  declared (`-all` is `-a` then `l`: `unknown option '-a'`). `-a` is now `--all`'s short form.
- **The function**: wsm's `_active_space [SPEC] [list|action]`, which `_ls_scope` (wsm ls's, the
  space and below) became and `_spec_scope` (repo ls's and skill ls's, the organisation) is gone
  into: a SPEC named wins; none, with `ANFS_SCOPE=directory`, the command typed (scope.sh's
  `ANFS_SCOPE_RUN`) and no `--all-spaces`, the current directory's space and its subspaces (an
  organisation's root space or folder: the organisation; outside every organisation: every
  space). A list says it on stderr (`cnfs/technical and below (from the current directory);
  --all-spaces for every space`); an action with `-v` or `-n` (scope.sh's `anfs_scope_note`).
- **Per command**: `ls`, `repo ls`, `repo show`, `skill ls`, `policy ls` (lists) and `repo push`,
  `repo install`, `repo ssh`, `skill install`, `mcp apply` (actions on several spaces' things):
  the active space and below. `repo push --all` in cnfs/technical/partitia pushes cnfs/technical's.
  Unchanged, already the directory's: `event ls`, `exec`, `install`, `validate`, `migrate` (the
  space at `.`); `show`, `path`, `cd`, `remove`, `create`, `repo move` (a bare name from the
  directory, anfs-xt1ee). Unchanged by meaning: `implode` (the machine), `skill show`, `skill
  remove`, `id create`, `section list` (an argument required). A subspace's folder now scopes
  to the subspace, not its organisation (anfs-xt1ee's open question, settled by point 1).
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
  organisation; repo ls|show, policy ls, repo install in a subspace, another tool's run; a source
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
  subspaces; `all` (any case) every space. One that names no space exits 1 naming it (`wsm:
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

**Needs the person:** `wsm ls` marking the active space (a column or a `*`): Claude did not
build it; the list starts at it and its stderr line names it. Rec: no mark.
