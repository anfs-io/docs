---
type: document
kind: research
created_at: "2026-12-23T12:51:25+08:00"
description: "The fleet tool's first version is six commands (join, leave, show, path, node list, node show) over a clone of the owner's .fleet repo, a node's entry a folder holding node.yml and the adopted machine.yml, linked back; no kind, no core change, everything else later"
generated: {by: claude-code, at: "2026-12-23T12:40:00+08:00"}
---

# Design: the fleet tool (task 5)

> Replaced in part by [anfs-e1qgw](anfs-e1qgw-the-fleet-in-the-organisation-s-sources.md) (decided
> by the person, 2026-12-23): the fleet lives in its organisation's sources, not a separate
> `<owner>/.fleet` repository with its own clone; nodes are a kind; there is no `fleet.yml`.
> Questions 1, 3 and 9 below are answered there; the rest of this design stands.

For [anfs-k61py](anfs-k61py-three-formulas-core-libraries-ppm-stm.md), task 5, with
[anfs-gu7u9](anfs-gu7u9-fleets-a-fleet-repo-per-owner-the.md) and the
[architecture note](34ty0utnsu-architecture-core-anfs-and-fleet.md). Written against the direction of
branch `k61py` (core names nothing above it; kinds declared by their packages with `order:` and
`stack:`), which was read, not changed. Read: core's `lib/anfs/{cli,commit,config,layers,sections,
sources,kinds,kinds.sh,paths,platform}.sh`, the default `lib/anfs/machine.yml`, `anfs organization
add`, dvm's README and package.yml, tsm's package.yml and README, the anfs-tool skill, this Mac's
`~/.config/anfs/` (no secrets file opened).

The person asked for a proposal, then (through the coordinator, 2026-12-23, while away) for the
first version to be built at once, each question below answered by Claude with the smallest
reversible choice. Every such answer is marked "Claude's choice, not confirmed by the person".

## The first version: what it does

One machine joins one fleet (decided). `fleet join` takes the machine's `machine.yml` into the
fleet's repo and links it back; every anfs command that writes `machine.yml` (`anfs organization`,
`anfs source`) then writes the fleet's copy, because sources.sh writes the file in place (`cat >
"$f"`: through the link). Nothing in core changes.

| Command | What it does | Class |
|---|---|---|
| `fleet join <owner>[/<node>] [--origin <url\|dir>] [--commit]` | clone the owner's `.fleet` (or reuse the clone), write the node's entry, move `machine.yml` into it, link it back | writes a source |
| `fleet leave [--commit]` | the link replaced by a copy of the entry's `machine.yml`; the entry stays in the repo | changes this machine |
| `fleet show` | the fleet: owner, origin, its clone, its file, this node, how many nodes | read |
| `fleet path` | the fleet's clone, for `cd "$(fleet path)"` | read |
| `fleet node list` | NODE OS ARCH HOST, this node marked | read |
| `fleet node show [<node>]` | one node's entry (default this one): its facts, its organisations | read |
| `fleet config ...` | the library's config group | settings |

Each list and show has `--json`; each is a `--grant read` RPC method, so the fleet ui calls the CLI
(CLI first). Messages follow the quiet convention: `join` and `leave` say nothing on success but
the library's `committed <sha>` or `next:` line, `-v` each step, `-n` the plan.

### Finding and cloning the fleet

- An owner is an account (decided): its fleet is `github.com/<owner>/.fleet`, from core's
  `ANFS_GITHUB` (https) or `ANFS_GITHUB_SSH=true` (ssh), as `anfs organization add` builds `.anfs`'s
  URL. `--origin` names another: a git URL, or a local directory or bare repo (tests, a fleet not on
  GitHub).
- The clone: `$XDG_DATA_HOME/fleet/<owner>` (`~/.local/share/fleet/<owner>`), the tool's own data,
  not an anfs source. Claude's choice, not confirmed by the person (question 1).
- An empty repo is a new fleet: `join` writes its `fleet.yml` too.
- `join` never pushes; `--commit` commits the paths it wrote (`--writes-source`, lib/anfs/commit.sh),
  on the clone's branch. Pushing is git's, or a later `fleet push`.

### The files

The fleet's repo:

```
fleet.yml                    the fleet's own file
nodes/<node>/node.yml        a node's entry: its facts
nodes/<node>/machine.yml     its machine.yml, anfs's format, adopted verbatim and linked back
```

```yaml
# fleet.yml: rjayroach's fleet (fleet join). References only: never a secret.
owner: rjayroach
```

```yaml
# nodes/roberts-mbp/node.yml: a node of rjayroach's fleet (fleet join). References only.
host: roberts-macbook-pro   # the host name at join
os: macos                   # macos or linux
arch: arm64                 # arm64 or amd64
joined: 2026-12-23
```

- The node's id is the folder's name (no `id:` key to disagree with it): `[a-z0-9][a-z0-9-]*`,
  default the short host name, lower case, other characters as `-`. Decided: an id within its
  fleet; host-level identities are attributes.
- A folder per node, not `nodes/<node>.yml`: anfs's `machine.yml` keeps its own format and owner
  (sources.sh), and the folder is the resource standard's shape (`<kind>/<name>/<manifest>`).
  Claude's choice, not confirmed by the person (question 2).
- Reserved for later, written by nothing in the first version (each a reference, never a value):
  `operator:` (who manages it: a person, or `ansible`), `role:` (laptop, server, cluster node),
  `identities:` (dvm's: tailscale, ssh, bus), `secrets:` (the backend and the bootstrap
  credential's reference), `tailnets:` (tsm's), `bus:` (hub or leaf, its links), `stacks:` (what
  anfs runs on it). In `fleet.yml`: `tailnet:`, `hub:`, `federations:`, `defaults:`.

### What `join` adopts from machine.yml

The whole file, verbatim (organisations, their origins, priorities, sources, `sections:`): moved
to `nodes/<node>/machine.yml`, `~/.config/anfs/machine.yml` a link to it (decided: joining adopts
the machine's existing machine.yml). A machine with none gets the header and `organizations: {}`.
Nothing else moves: `anfs.local.env`, `*.local.env` and agm's `hooks.override.yml` are this
machine's overrides and stay local.

When the entry is there already (a node rebuilt, or the clone made elsewhere): the entry wins; a
local `machine.yml` that differs is kept as `machine.yml.before-fleet` beside the link, after a
confirmation (`-y`). The same entry and an identical file: the link alone. A `machine.yml` that is
already a link into this fleet: nothing to do. Into another fleet: refused (one fleet a machine;
`fleet leave` first). Claude's choice, not confirmed by the person (question 5).

### Where it reads and writes

| What | Class | Where |
|---|---|---|
| the fleet's file, the nodes' entries | resource | the `.fleet` repo (a deliberate definition, versioned) |
| this machine's membership | config | the link itself: `~/.config/anfs/machine.yml` → `<clone>/nodes/<node>/machine.yml` says the owner and the node; no second record |
| the clone | data | `~/.local/share/fleet/<owner>` |
| the tool's settings | config | `~/.config/fleet/fleet.env` (shipped), `fleet.local.env` |

No record (nothing for a docs store) and no state of its own in the first version. Membership read
from the link: Claude's choice, not confirmed by the person (question 4).

### Kinds

None in the first version. The kinds register's resources are found in sources' `<kind>/`
folders; the fleet's repo is not a source (question 1), so a declared `nodes` kind would count
nothing in `anfs catalog list` and reserve a space name for nothing. When the fleet's repo is
reachable by the resolver (a source, or a register entry with a root of its own), fleet declares
`{name: nodes, noun: node}` in its package.yml (k61py's direction: a kind is its package's
declaration, never core's file). Claude's choice, not confirmed by the person (question 3).

### The cascade's machine layers

The glossary's cascade: the machine's defaults, the organisation, the ancestor spaces, the space,
the machine's overrides. In the first version the node's entry is the machine's defaults layer
with no change anywhere: every reader of `$ANFS_CONFIG_HOME/machine.yml` (sources.sh, sections.sh's
`machine` layer) reads the entry through the link. Later, a fleet-wide layer below it: `fleet.yml`'s
`defaults:` (a `machine.yml` shape), so the lowest layers read tool default → fleet defaults →
node. That needs core to name a second file for the machine layer without naming fleet: a setting
or a contract (`ANFS_MACHINE_LAYERS`, a list of files below `machine.yml`) that fleet fills. The
machine's overrides stay local, never in the fleet's repo.

### dvm, tsm and the secrets backends

- dvm: untouched. Later (the research's recommendation 7, decided "a fleet thing"): a device's
  identities (tailnet node, ssh host key fingerprint, bus key's public half) move to `node.yml`'s
  `identities:`, gathered by `fleet join` through the same tailnet adapter (`dvm.d/*/tailnet facts`,
  then a core contract); dvm keeps the joins to hubs and reads identities from the entry.
- tsm: untouched. Later `tailnets:` names the tailnets a node joins (one per organisation it hosts,
  decided) by reference to tsm's config; tsm reads the entry.
- Secrets backends (1Password, Bitwarden, fnox, OpenBao): references only, never a value.
  `secrets: {backend: 1password, credential: <where the bootstrap credential is kept>}` later.

### The bootstrap credential (concept)

One credential per node (decided), the only secret a node holds before its secrets backend: with
1Password a service account's token. The entry names the backend and where the credential is kept
on the node (a keychain item, a file's path, an environment variable), never its value. Putting it
on the node is the operator's (the person by hand; Ansible on RWS's machines). No mechanism in the
first version.

### Federation (stub)

Decided at the fleet level. `fleet.yml`'s `federations:` will name another fleet (`<owner>`) and
what both declare for a bus link (hub and leaf, the spaces shared) and a tailnet (shared, or nodes
shared between tailnets). Nothing in the first version; anfs-gu7u9's question 6 stays open.

## Later, in order

1. `fleet update` and `fleet push` (pull and push the clone; or the clone becomes a source and
   `anfs source update|push` does it).
2. The `nodes` kind declared, once the resolver reaches the fleet's repo.
3. `identities:` from the tailnet adapter at join; dvm reads them.
4. The fleet's defaults layer (`fleet.yml` `defaults:`) in the machine's cascade, through a core
   contract.
5. `secrets:` and the bootstrap credential's reference; `tailnets:`; `bus:`.
6. `stacks:` per node, applied by `fleet apply` (stm); a node rebuilt from its entry.
7. Federation.
8. The package moves to the fleet's repo with the repo split (the cutover's last step).

## Tests

bats in a temp HOME (every XDG directory in it), a bare git repo as the fleet's origin, never
GitHub:

- join into an empty repo: `fleet.yml` and the entry written, `machine.yml` moved and linked, the
  link's target the adopted content; `--commit` makes one commit of those paths in the clone.
- join with no `machine.yml`: the entry's has `organizations: {}`, `anfs organization ls` works.
- `anfs organization add|set` after join writes through the link (the entry changes).
- rejoin: the same entry is no change; an existing entry and a differing local file keep
  `machine.yml.before-fleet` (`-y`); a link into another fleet is refused.
- leave: the link becomes a regular file with the entry's content; `fleet show` says not joined.
- show, path, node list, node show: their text and `--json`; an unknown node is an error with
  `next: fleet node list`; every read before a join says "not joined" with `next: fleet join`.
- bad ids and owners refused (64); `--origin` a missing directory refused.
- `anfs tool validate fleet` passes.

## Questions for the person

**Needs the person:** each was answered by Claude to build the first version (the person away,
2026-12-23); each is Claude's choice, not confirmed by the person, and cheap to change.

1. The clone at `~/.local/share/fleet/<owner>`, not an anfs source? An owner need not be an anfs
   organisation (decided), and sources.sh gives every organisation a default `.anfs` source.
   Claude's choice, not confirmed by the person: its own clone.
2. A node's entry a folder (`nodes/<node>/node.yml` beside the adopted `machine.yml`) rather than
   one file `nodes/<node>.yml` holding the organisations? Claude's choice, not confirmed by the
   person: the folder.
3. No kind declared until the resolver reaches the fleet's repo? Claude's choice, not confirmed by
   the person: none yet; `nodes` later.
4. Membership read from the link (`machine.yml` → the entry), with no setting or state recording
   it? Claude's choice, not confirmed by the person: the link.
5. Rejoining a node whose entry exists: the entry wins, a differing local `machine.yml` kept as
   `machine.yml.before-fleet` after a confirmation? Claude's choice, not confirmed by the person: yes.
6. The node's id defaulting to the short host name (`fleet join rjayroach` alone)? Claude's
   choice, not confirmed by the person: yes, `<owner>/<node>` to name it.
7. `fleet leave` in the first version, so a join can be undone by a command? Claude's choice, not
   confirmed by the person: yes; the entry stays in the repo (removing it is a git change).
8. `node.yml`'s first keys `host`, `os`, `arch`, `joined` only, the rest reserved (operator, role,
   identities, secrets, tailnets, bus, stacks)? Claude's choice, not confirmed by the person: yes.
9. The fleet's origin from core's `ANFS_GITHUB` and `ANFS_GITHUB_SSH`, with `--origin` for any
   other, rather than settings of its own? Claude's choice, not confirmed by the person: core's.
10. The package in kernel (`packages/fleet`) until the repos are split? Claude's choice (the
    coordinator's instruction), not confirmed by the person: kernel.
11. The fleet's defaults as a layer below the node in the machine's cascade, through a core setting
    that names files below `machine.yml` (fleet fills it, core names no fleet)? Claude's choice,
    not confirmed by the person: later, as described; nothing built.
12. dvm's identities to `node.yml` and dvm reading them, the joins staying dvm's? Claude's choice,
    not confirmed by the person: later, as described; nothing built.
