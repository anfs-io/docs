---
type: item
id: anfs-glxb9
title: "One cd for every place anfs names: wrappers generated from the declarations, the gaps filled"
kind: plan
state: ready
unit: cli
alias: [tycoon]
created: 2026-12-29
generated: {by: claude, at: "2026-12-29T08:18:20+08:00"}
---

# One cd for every place anfs names: wrappers generated from the declarations, the gaps filled

The person (2026-12-29): anywhere in anfs a person goes to a place by its name, never its path
(`agm job cd quire-orm`, `wsm cd <space>`), and the behaviour is core's, written once, not each
tool's.

## What exists (audited 2026-12-29)

Most of it is built. Core's `sh/10-lib/anfs.sh` has `_anfs_cd [-s WORD] TOOL DEFAULT ARG...`: it
runs `TOOL [WORD] path ARG...` and cds on exit 0 or 3 (stale), returns any other status, and with
no ARG goes to DEFAULT (or asks `path` bare). Core's AGENTS.md ("Every `cd` goes through
`_anfs_cd`") and the anfs-tool skill make it the rule; `cd` and `path` are verbs in
`lib/anfs/verbs` (`cd`: grant `terminal`). The grammar is anfs-gptfs's `[<noun>] <verb>`:
`agm job cd x`, never `agm cd job x`.

What each tool still writes by hand, the same lines each time:

- a `cmd_<noun>_cd` in the binary that says the shell function is missing (12 copies, each its
  own words and exit: `echo` + 1 in ppm, pcm, pmm, psm, wsm, ovm, pim; `anfs_fail` in anfs, dsm;
  agm's alone names the fallback, `cd "$(agm job path <job>)"`);
- a wrapper in its `sh/20-tools/<tool>.sh` (`if [ "$1" = job ] && [ "$2" = cd ]; then shift 2;
  _anfs_cd -s job agm "" "$@"`), with the no-argument default as a path in the shell file
  (ppm's sources directory, pcm's containers directory, pmm's machines and images).

The job sandbox does not depend on cd: agm's `_agm_sb_chpwd` is a directory hook (zsh `chpwd`
through add-zsh-hook, confirmed in the live shell beside mise's and fnox's; bash
`PROMPT_COMMAND` when `$PWD` changed), so any cd into `organizations/<org>/jobs/<job>/` or its
scratch turns it on, `agm job cd` included. In bash it turns on at the next prompt, so `agm job cd
x && cmd` on one line runs `cmd` outside it; in zsh at once.

Without the shell function (a script, a shell opened before the wrapper): the binary's `cmd_cd`
prints its hint and exits 1. Verified: `agm job cd quire-orm` from the binary says
`agm job cd needs agm's shell function (...); or: cd "$(agm job path quire-orm)"`.

## The table

Today's cd and path commands (each tool's `__schema`, the `20-tools/` files) and the cd each
object should have. "via core": through `_anfs_cd`.

| Tool | Object | Today's path | Today's cd | Proposed |
| --- | --- | --- | --- | --- |
| agm | a job, its repo, scratch, vms | `agm job path <job> [repo\|scratch\|vms]` | `agm job cd` (via core) | as is |
| wsm | a space | `wsm path [query]` | `wsm cd` (via core, then `wsm exec`) | as is |
| wsm | a space's repo | none (`wsm repo show` is its id) | none | `wsm repo path\|cd [space] <repo>` |
| dsm | a document store | `dsm store path [store]` | `dsm store cd` (via core) | as is |
| anfs | a source's clone | `anfs source path [source]` | `anfs source cd` (via core) | as is |
| anfs | an organisation | none | none | `anfs organization path\|cd <org>` |
| anfs | any register directory (a tool's config/state, an org's cache, a scratch) | `anfs path show <activity> [name]` | none | `anfs path cd <activity> [name]` |
| anfs | an `anfs-<name>` package's | `anfs <name> path` | `anfs <name> cd` (via core) | as is |
| ppm | a package | `ppm path [package]` | `ppm cd` (via core) | as is |
| pcm | a container | `pcm path [service]` | `pcm cd` (via core) | as is |
| pmm | a machine (a job's VM too), an image | `pmm path`, `pmm image path` | `pmm cd`, `pmm image cd` (via core) | as is |
| psm | its config | `psm path` (works, not declared) | `psm cd` (via core) | declare `path` |
| psm | a skill | none | none | `psm skill path\|cd <skill>` |
| stm | a stack | `stm path <stack>` | none | `stm cd <stack>` |
| iso | a source | `iso source path` | `iso source cd` (via core) | as is |
| pim | a blueprint, a target | `pim path`, `pim target path` | `pim cd`, `pim target cd` (via core) | as is |
| ovm | a vault | `ovm path --dir` | `ovm cd` (via core) | as is |
| fleet | this node's clone | `fleet path` | none | `fleet cd` |
| cnfs (rails) | a cnfs app | `cnfs path` | `cnfs cd` (via core) | as is |
| gem-local, `bucd` (ruby) | a local gem | own | hand-rolled `builtin cd` | onto core |
| remotefs | a mount | own (mounts first) | hand-rolled `builtin cd` | onto core, the mount before |

Not cd-able (a file or a disk, not a directory): `pmm network path` (networks.yml), `cxm
context path` (CONTEXT.md), `iso path` (an ISO), `ventoy disk path`; wim's items and units
(files).

## The design

1. **Declared once.** A tool declares `cli_cmd "<noun> cd"` as now; cli.sh gives every `cd`
   command its binary side (no `cmd_<noun>_cd` in the tool): one message, `<tool>: <tool> <noun>
   cd needs the shell function: open a new shell (zsh: zsrc), or: cd "$(<tool> <noun> path
   <args>)"`, and exit 69. Its `path` is the resolver: no argument prints the default, so the
   default leaves the shell file.
2. **One wrapper, generated.** Core's shell init defines a tool's function from its declared cd
   commands, read from `<tool> __schema` and cached as completion is (regenerated when the tool is
   newer than the cache; zsh and bash): `<tool> [<noun>] cd ARGS` runs `_anfs_cd`, anything else
   `command <tool>`. A tool whose function does more (agm's sandbox, wsm's `exec` and `use`, ppm's
   reload, remotefs's mount) keeps its function and calls core's dispatcher for the rest, so no
   tool parses `cd` itself.
3. **Hooks after cd.** `_anfs_cd` runs the directory hooks at once in bash (the ones zsh's chpwd
   would run), so a sandbox or mise is on before the next command on the line.
4. **Held to it.** `anfs tool validate`'s `cd` row: every `path` that prints a directory has its
   `cd`, every `cd` has its `path`, and no `20-tools/` file runs `builtin cd` itself.
5. **Tests.** core's `cd.bats` (stub tools on a temp PATH, a temp HOME with every XDG directory
   inside it; bash and zsh): the generated wrapper, exit 0/3/other, no argument, the binary's
   message and 69, a tool with its own function; each new `path` in its tool's bats; a fresh shell
   (`zsh -ic '<tool> cd <x> && pwd'`) after a wrapper changes, as the anfs-tool skill says. macOS
   and Linux alike (portable sh, no zsh-only syntax in `20-tools/`).

What the person runs today: `agm job cd quire-orm` (the function is in the live zsh; the chpwd
hook turns the sandbox on), or anywhere `cd "$(agm job path quire-orm)"`
(`~/.local/share/anfs/organizations/anfs/jobs/quire-orm`; `agm job cd quire-orm sdk` the worktree).

**Decided:** (the person, 2026-12-29) Q1-Q7 yes (y all), Q7 added at their asking that every cd complete; Q8 yes (y all), the same day.

## Questions

1. **Generated wrappers**: cli.sh gives each declared `cd` its binary side, and core's shell init
   makes each tool's cd function from `__schema` (cached as completion is); the 12 hand-written
   `cmd_cd` stubs and wrapper branches go; a tool with more in its function calls core's
   dispatcher. Rec: yes.
2. **The default is `path`'s**: with no argument a tool's `path` prints its default (ppm's
   sources, pcm's containers, pmm's machines) and `_anfs_cd` loses its DEFAULT argument: cd goes
   where `path` says, always. Rec: yes.
3. **Without the shell function**: one message naming the fallback `cd "$(<tool> <noun> path
   ...)"`, exit 69 (missing) rather than today's 1. Rec: yes.
4. **The new cd's**: `wsm repo path|cd`, `anfs organization path|cd`, `anfs path cd <activity>`
   (any register directory: a tool's state, a scratch), `psm skill path|cd` (and declare `psm
   path`), `stm cd`, `fleet cd`; gem-local, `bucd` and remotefs onto core. Rec: yes, all.
5. **Bash runs the directory hooks in `_anfs_cd`**, so `agm job cd x && cmd` runs `cmd` in the
   sandbox in bash as in zsh. Rec: yes.
6. **A validate row** (`cd`): every directory `path` has its `cd` and the reverse; a hand-rolled
   `builtin cd` in a `20-tools/` file fails. Rec: yes.
7. **Every cd completes its arguments** (the person asked, 2026-12-29): a cd's arguments
   are its `path`'s, with their completion kinds; checked today with `<tool> __complete`: ppm, wsm,
   dsm store, anfs source, pmm and pmm image complete; `pcm cd [CONTAINER]` completes nothing
   (no kind declared), and `agm job cd <job> [REPO]` completes the sources, not the job's repos
   (kernel, sdk, scratch, vms). Both fixed with a test each, and Q6's validate row also fails a
   cd or path argument with no completion kind. Rec: yes.
8. **Every argument naming an object completes, not only cd's** (the person, 2026-12-29: ls,
   show, edit and the rest). Probed with `<tool> __complete` (on 2026-12-29): ppm show/remove, pmm
   show/up, agm job show and harness show, wsm show, psm skill show, anfs organization and source
   show, tsm config show, rsm report show complete; pcm (every container argument), agm session
   show, dsm doc show, wim show and unit show (every item and unit reference), anfs service
   show/restart complete nothing. No tool has an `edit` command today; one added later falls under
   the rule. The rule: an argument that names an existing object declares its completion kind
   (the tool's `complete_<kind>` lists them, fast, from the tool's own index); `__schema` carries
   the kind (`x-anfs-kind`, today missing on every argument), so the generated cd and the ui read
   it; Q6's validate row fails an object argument with none. The gaps fixed with a test each, in
   this item's job. Rec: yes.

## Log

### 2026-12-29

- state: draft → ready (claude)
