---
type: item
id: anfs-25m4x
title: "anfs src: layered sources.yml (tool default, orgs' files, machine's) replaces user.yml, system.yml"
kind: plan
state: done
unit_id: v2w88ouq21
blocked_by_ids: [anfs-29jki]
created_at: "2026-12-22T09:33:18+08:00"
closed_at: "2026-12-22T15:15:00+08:00"
generated: {by: claude-code, at: "2026-12-22T09:32:42+08:00"}
---

# anfs src: layered sources.yml (tool default, orgs' files, machine's) replaces user.yml, system.yml

The build of what anfs-pydub decided (2026-12-22). A critical refactor: every tool that resolves a
resource by source reads it, and anfs-tfja3 and anfs-z4d1u need its per-source settings.

## Today

- `~/.config/anfs/user.yml`: your list, edited by `anfs src add/remove/set-url/ssh/set-ref`; on this
  Mac a link into the person's customization repo (rjayroach's anfs package ships it).
- `~/.config/anfs/system.yml`: the shipped list (core, stack), a link into core's anfs package.
- `active: false`: a source reached only by its full name, its layers never installed by a bare name.
  Read across `distro/lib/anfs/{sources,resolve,resource,config,paths,tool,onboard,service}.sh` and
  `distro/lib/ppm/software.sh`.

## What (decided in anfs-pydub)

1. Three layers, merged lowest first:
   1. the tool's default, read-only, from the installed tool itself (anfs-io: core and stack), never a
      file in `~/.config` (a new release changes it without touching anyone's file);
   2. each organisation's declaration, `~/.config/anfs/sources/<org>.yml`, linked from that org's
      `.anfs` checkout; it states `.anfs` as its first repo, then its other repos with their labels;
   3. the machine's `~/.config/anfs/sources.yml`, which starts empty, is written only by `anfs src`,
      overrides the layers below, and says which organisations are on this machine, with refs and
      priorities.
2. Each repo may have a priority, a plain number in the machine's file (Decided below).
3. `anfs src add <owner> [label]` adds `<owner>/.anfs` (anfs-pydub, core d48e512) to the machine's
   file; a URL and a label still override it.
4. Labels on this machine stay as they are (rjayroach, lgat, cnfs, anfs-dev, rws, core, stack); new
   labels only on clean installs.
5. A source's `ui:` map (anfs-z4d1u) is carried in the machine's file and returned by
   `anfs src list --json`.
6. `anfs src list --json` carries each source's layer (default, org, machine), priority and `ui:`;
   the ui's Sources page and the SDK follow.
7. A migration (`anfs src migrate`, or at the first run): user.yml's entries become the machine's
   `sources.yml`, `active: false` becomes the full-name-only priority, system.yml and user.yml go.
   Clean cut, no fallback reading of the old files.
8. `source.changed` (anfs-29jki) is computed over the merged view.

Out of scope: three-segment addresses (`<org>/<repo>/<name>`), delegation by name; each is its own
step later. Checkouts per organisation are in scope (Decided below).

## Decided

**Decided:** priorities are plain numbers with no meaning encoded in them: 1 wins over 2, 2 over 5,
and so on. They live only in the machine's `sources.yml`, so every priority is in one file. Tiers, if
ever needed, get names, not number ranges (the person, 2026-12-22).

**Decided:** whether a source takes part in resolving bare names is its own key, not a priority:
`resolve: auto` (the default: a bare name, typed or a dependency, may resolve to it) or
`resolve: explicit` (only `<label>/<name>` reaches it). It replaces `active:`, a clean cut: the
migration maps `active: false` to `resolve: explicit` (the person, 2026-12-22).

Claude's reading, for the build (not decided by the person): a source with no
priority comes after every numbered one, in layer order (the machine's, then the organisations', then
the tool's default) and, within a file, its listed order.

**Decided:** an organisation's declaration is `sources.yml` at the top of its `.anfs` repo: the repos
of that organisation, beyond `.anfs`, that are sources. `anfs src` links it to
`~/.config/anfs/sources/<org>.yml` when it clones or updates the org's `.anfs` (the person,
2026-12-22). It is the first step of delegation (anfs-pydub): the organisation names its own repos.

**Decided:** the agent changes the person's rjayroach repo (its anfs package stops shipping
`user.yml`), commits there, and sets its origin to `git@github.com:rjayroach/.anfs`; the person
renames the repo on GitHub and pushes (the person, 2026-12-22). A copy of today's `user.yml` is kept
at `~/user.yml.orgs-todo`, the person's list of organisations to rename.

**Decided:** the label `anfs-dev` (anfs-io/.anfs) becomes `anfs` (the person, 2026-12-22).

**Decided:** checkouts are per organisation: `~/.local/share/anfs/sources/<org>/` holds the org's
`.anfs` checkout and, beside it, each other repo the org declares (`sources/anfs/.anfs`,
`sources/anfs/core`, `sources/anfs/stack`), so two organisations' repos of the same name never
clash (the person, 2026-12-22). The migration moves the checkouts and repoints every link into them.

**Decided:** the `.anfs` checkout's directory is `anfs`, visible, not hidden: `sources/<org>/anfs`.
The name is reserved: no other repo an organisation declares may take it. A two-segment address
`<org>/<name>` resolves in `sources/<org>/anfs`, for every kind of resource (packages, containers,
spaces, machines, skills, stacks): the `anfs` part is implied, never typed (the person, 2026-12-22).

## Progress (2026-12-22, claude-code)

Built on branch `25m4x` in worktrees `~/work/25m4x-{core,stack,anfs,sdk}` and
`~/work/25m4x-rjayroach` (rjayroach's repo, not pushed); nothing merged, the machine untouched.

- Layers, `resolve:`, priorities, `ui:`, the new `src` commands (set-priority, set-resolve, set-ui,
  migrate), the events over the merged view: core `c921f01`, the ui and SDK 0.51.0-dev.5 `76243c6`.
- anfs-t0r8s option C in the same cut: `gitsrc_collect` gives each source an id (`<org>` for an
  organisation's default source, `<org>/<name>` for a delegated one), checked out at
  `sources/<org>/anfs` and `sources/<org>/<name>`; resolve.sh's origins are organisations, a name
  two of an org's sources define is refused with a warning naming both; the default list names
  its organisation (`org: {label: anfs, url: .../anfs-io/.anfs}`). `core/`, `stack/` references
  are `anfs/` in every non-test file of core, stack and the anfs repo.
- `anfs src migrate` relocates too (rename.sh's engine, shared with `anfs src rename`): each flat
  `sources/<label>` checkout to its place, the spaces root's directory with it, every link under
  ~/.local, ~/.config, ~/.claude, ~/.agents, the spaces root and the home's dotfile links repointed
  (relative stays relative, absolute absolute), ppm's trackers (`installed/{core,stack}` into
  `installed/anfs`), by: labels, claims, stacks records, psm, pmm, the update stamps, and git
  worktrees repaired. Run again, it moves what is left. `src update` moves an organisation's flat
  clone into place instead of cloning it again (roteoh). Proved in a temp HOME shaped like this
  machine.

Claude's reading, for the build (not decided by the person):
- the tool's own organisation is never explicit after the migration (anfs-dev was
  `active: false`, but core and stack, now its sources, were reached by bare names);
- priority and `resolve:` are an organisation's: a delegated source takes its org's;
- a machine-listed repo that is not an `.anfs` (lgat-io/anfs today) is its organisation's default
  source all the same, at `sources/<org>/anfs`;
- a delegated source's checkout is named by its label in the declaration
  (`sources/anfs/core` for anfs-io/system);
- a source's layer is the lowest that declares it (rjayroach lists itself: layer org).
## The file shapes (the person, 2026-12-22; superseded by the final shape below)

**Decided:** every layer's file has one top-level key, `sources:`, a map keyed by label. In the
machine's file and the tool's default the keys are organisation labels; in an organisation's
declaration they are source labels. Keys are spelt as upstream (GitHub): `organization:`,
`repository:`. Each is written only when it differs from the label: `rjayroach` needs no
`organization:`, a source `kernel` in repository `kernel` needs no `repository:` (`.anfs` always
differs from its label `anfs`, so it is always written). The person, 2026-12-22.

**Decided:** `anfs src merged` prints the merged view, the one every tool resolves against, as
YAML (`--json` as JSON), with `--origin` noting which layer each value came from: to see what the
machine actually reads when something does not resolve (the person, 2026-12-22).

The tool's default (inside kernel, read-only):

```yaml
sources:
  anfs:
    organization: anfs-io
    sources:
      kernel: {}
      modules: {}
```

anfs-io's declaration (`sources.yml` at the top of anfs-io/.anfs; linked as
`~/.config/anfs/sources/anfs.yml`):

```yaml
sources:
  anfs: {repository: .anfs}
  kernel: {}
  modules: {}
```

lgat's declaration (lgat-io/.anfs):

```yaml
sources:
  anfs: {repository: .anfs}
  marketing: {repository: lgat-marketing}
  chain: {url: https://gitlab.com/lgat/chain-tools}
```

The machine's `~/.config/anfs/sources.yml` (written by `anfs src`):

```yaml
sources:
  rjayroach:
    priority: 1
    ui: {home: true}
  roteoh:
    organization: maxcole
    priority: 2
    ui: {home: true}
  lgat:
    organization: lgat-io
    priority: 3
    sources:
      marketing: {ref: release}
      chain: {clone: false}
  cnfs:
    organization: cnfs-io
    resolve: explicit
  rws:
    organization: rws-io
    resolve: explicit
  anfs:
    sources:
      anfs: {repository: .anfs}
      kernel: {ref: main}
    ui: {home: true}
```

`anfs src merged --origin` on that machine:

```yaml
sources:
  rjayroach:                          # machine
    organization: rjayroach           # label
    priority: 1                       # machine
    resolve: auto                     # default
    ui: {home: true}                  # machine
    sources:
      anfs:                           # rjayroach/.anfs
        repository: .anfs             # rjayroach/.anfs
        path: ~/.local/share/anfs/sources/rjayroach/anfs
  roteoh:
    organization: maxcole             # machine
    priority: 2                       # machine
    resolve: auto                     # default
    ui: {home: true}                  # machine
    sources:
      anfs:
        repository: .anfs             # maxcole/.anfs
        path: ~/.local/share/anfs/sources/roteoh/anfs
  lgat:
    organization: lgat-io             # machine
    priority: 3                       # machine
    resolve: auto                     # default
    sources:
      anfs:
        repository: .anfs             # lgat-io/.anfs
        path: ~/.local/share/anfs/sources/lgat/anfs
      marketing:
        repository: lgat-marketing    # lgat-io/.anfs
        ref: release                  # machine
        path: ~/.local/share/anfs/sources/lgat/marketing
      chain:
        url: https://gitlab.com/lgat/chain-tools   # lgat-io/.anfs
        clone: false                  # machine
  cnfs:
    organization: cnfs-io             # machine
    resolve: explicit                 # machine
    sources:
      anfs: {repository: .anfs, path: ~/.local/share/anfs/sources/cnfs/anfs}
  rws:
    organization: rws-io              # machine
    resolve: explicit                 # machine
    sources:
      anfs: {repository: .anfs, path: ~/.local/share/anfs/sources/rws/anfs}
  anfs:
    organization: anfs-io             # tool default
    resolve: auto                     # default
    ui: {home: true}                  # machine
    sources:
      anfs:
        repository: .anfs             # machine (a developer's machine)
        path: ~/.local/share/anfs/sources/anfs/anfs
      kernel:
        repository: kernel            # label
        ref: main                     # machine
        path: ~/.local/share/anfs/sources/anfs/kernel
      modules:
        repository: modules           # label
        path: ~/.local/share/anfs/sources/anfs/modules
# bare names: rjayroach, roteoh, lgat, anfs (numbered first, then unnumbered; the tool's default last)
# explicit only: cnfs, rws
```


## The final shape (the person, 2026-12-22; supersedes the file shapes above)

**Decided:** the files.
- The machine's `~/.config/anfs/organizations.yml`: one top-level key `organizations:`, a map keyed
  by organisation label; written only by the commands.
- The tool's default, inside kernel, read-only, in the same shape: `anfs` with `origin: anfs-io`,
  `resolve: auto`, sources `kernel` and `modules`.
- Each organisation's `organization.yml` at the top of its `.anfs` (one organisation, so no wrapper
  and no origin of its own): `sources:`, a map keyed by source label. It is complete: anfs-io's lists
  `anfs`, `kernel` and `modules`, though the tool's default also ships the last two. Linked as
  `~/.config/anfs/organizations/<label>.yml`.
- Keys on an organisation: `origin` (the GitHub organisation), `resolve`, `priority`, `ui`,
  `sources`. Keys on a source: `origin` (a repository of the organisation, or a full URL: anything
  with `:` or `/`), `ref`, `clone` (`false`: declared, not cloned here). Nothing else.
- `origin` is written only when it differs from the label; the default source is always
  `anfs: {origin: .anfs}`.
- `resolve` defaults to `explicit`: a new organisation never answers bare names until
  `resolve: auto` is stated (the tool's default states it for anfs).
- Priority, a plain number on the organisation, lower wins; organisations without one follow; the
  tool's default is last.

**Decided:** the commands. `org` and `src` are spelt out; a label comes first, its origin second
and optional; settings use the same words as the files.

| Command | Does |
|---|---|
| `anfs organization add <label> [<origin>] [--resolve auto] [--priority <n>]` | adds an organisation to `organizations.yml`, clones its `.anfs`, links its `organization.yml` |
| `anfs organization new <label> [<origin>]` | starts a new organisation's `.anfs` (README, `AGENTS.md`, `organization.yml`, placeholders) and adds it here; never pushes (anfs-fdmwe) |
| `anfs organization remove <label>` | takes it off this machine |
| `anfs organization list` | the organisations in bare-name order, with resolve and priority |
| `anfs organization show [<label>]` | the merged view every tool resolves against, all or one, with a comment naming each value's layer; `--json` without them |
| `anfs organization set <label> <key> <value>` | `origin`, `resolve`, `priority`, `ui` |
| `anfs organization migrate` | once: `user.yml` and `system.yml` to `organizations.yml`, the per-organisation folders, the relinks |
| `anfs source add <org>/<label> [<origin>]` | adds a source to an organisation, on this machine only |
| `anfs source remove <org>/<label>` | takes a machine-added source off; on a declared one, sets `clone: false` |
| `anfs source list` | every repository: path, branch, where it stands |
| `anfs source show <org>/<label>` | one, and what it provides |
| `anfs source set <org>/<label> <key> <value>` | `origin`, `ref`, `clone` |
| `anfs source update [<org>/<label>]` | clone what is missing, pull the rest |
| `anfs source push [<org>/<label>]` | push |

**Decided:** `ui` is a boolean on an organisation: `ui: true` (the ui shows it: Home, the rail's
counts), not a map; `{home: true}` was YAGNI. If more is ever needed, it widens into a map then, a
clean cut (the person, 2026-12-22; supersedes anfs-z4d1u's map).

**Decided:** anfs-io's source labels are `kernel` (repository anfs-io/system) and `extensions`
(repository anfs-io/stack), not `modules`: "modules" would be the libraries the kernel loads
(`cli.sh` and the like), if ever. The GitHub repositories keep their names for now, so the label and
the repository differ: `kernel: {origin: system}`, `extensions: {origin: stack}`; folders and links
are `sources/anfs/kernel` and `sources/anfs/extensions` (the person, 2026-12-22).

**Decided:** an organisation's namespace name is global, declared by the organisation itself:
`name:` at the top of its `organization.yml` (`name: roteoh` in maxcole/.anfs, `name: anfs` in
anfs-io/.anfs); absent, it is the GitHub organisation (`origin`). That name is what shared files
write (`depends:`, space.yml, docs). There is no local relabelling of an organisation: the machine's
key in `organizations.yml` (and the tool's default's) must equal the declared name, checked when the
`.anfs` is cloned or updated, refused otherwise. Source labels are the organisation's (keys of its
`organization.yml`), equally global; the machine only overrides declared sources or adds its own.
Reason: an address written into a shared file must not depend on a name one machine chose (Claude's
review, 2026-12-22; the person, 2026-12-22).

## Progress: the final shape built (2026-12-22, claude-code)

Branch `25m4x` in `~/work/25m4x-{core,stack,anfs,sdk,rjayroach}`, rebased on main; nothing merged,
pushed or run on this machine. Core `a41c482`..`485d5a4` (lib and CLI, the tools, the ui, docs, the
SDK vendored from sdk `855d899`, 0.51.0-dev.6); stack `4944096`..`87f46ca`; anfs `0cfbdda`, `bf160e9`;
rjayroach `5620c03` (organization.yml, `name: rjayroach`; user.yml gone) and `fc9e054`
(tmuxinator gone).

- `anfs organization` and `anfs source` as in the final shape; `anfs src` is gone. `name:` is
  checked on add and update (a mismatch refused and unlinked; `organization show` says it).
- A checkout already at `sources/<org>/anfs` (lgat's VM mounts the host's there read-only) is
  used as it is: `organization add` clones nothing for it and does not pull; `source update` does
  not pull one this user cannot write; one of another repo is warned about and left.
  Local-path origins were built and then removed (cancelled).
- `anfs organization migrate` proved in a temp HOME shaped like this machine: every flat checkout
  moved (`core` to `anfs/kernel`, `stack` to `anfs/extensions`, `anfs-dev` to `anfs/anfs`, each
  `<x>` to `<x>/anfs`), `~/spaces/anfs-dev` to `~/spaces/anfs`, links repointed (none broken
  that was not already broken), trackers merged into `installed/anfs`, by: labels and records
  rewritten, the worktrees repaired; a second run changes nothing. `organization add roteoh
  maxcole` then moves the flat roteoh clone into place.

Cutover (the person's, in this order): merge sdk, then core, stack and anfs to main; from the core
worktree, `anfs organization migrate`; merge rjayroach's branch; `ppm install -f anfs/anfs
rjayroach/anfs`; `anfs source update`; `anfs organization add roteoh maxcole`; reinstall the space
(`~/spaces/anfs`). Other hosts: update the kernel, then migrate.

Left for others (anfs-anre3): lgat-io, cnfs-io, rws-io and maxcole's `.anfs` each need an
`organization.yml` (`name: lgat`, `name: cnfs`, `name: rws`, `name: roteoh`) in place of
user.yml; the runtime's post_merge keys, `land` naming a source by its last segment, and its
harness rule for `anfs src update`; stack's `instant-prompt.zsh` comment is uncommitted (its band
hook refuses that file).

## The cut on the Mac (2026-12-22, with the person)

Done in order: sdk, kernel, extensions, anfs merged; `anfs organization migrate` (exit 0); rjayroach,
then the four `.anfs` cleanups (anfs-anre3) merged; `organization add roteoh maxcole` (refused
before roteoh's `organization.yml` was merged: the namespace rule, as meant); the space reinstalled
at `~/spaces/anfs`; anfs-tfja3 rebased and merged. Found, for migrate before the other hosts run it:
1. `~/.config/anfs/anfs.local.env`'s `ANFS_LIB` kept `sources/core/...`: the toolkit API's launchd
   job failed to start until it was rewritten. Migrate rewrites no `*.local.env`; it should rewrite
   any path value into a moved checkout.
2. A stale `~/spaces/core` (17 Oct, clean) was moved to `~/spaces/anfs/kernel`, where the space's
   link goes: set aside as `~/spaces/.old-core-space-20261017`. Migrate should not move a space
   onto a link's place.
3. The space's old `core` and `stack` links stayed beside `kernel` and `extensions`.
4. dsm's, rsm's and vrm's help named the store `anfs-dev/docs` (fixed on the tfja3 merge); the
   tests' fixture ids still do.
5. Links that were broken before the cut are still broken, repointed (old `anfs-*-manager`,
   `~/.local/lib.orig`, tsm under extensions): a cleanup.
6. The ui's poller keeps a list's failure from its start until the next reconcile (300 s).

## Log

### 2026-12-22

- state: ready → done (claude-code)
