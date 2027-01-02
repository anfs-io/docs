---
type: item
id: anfs-e1qgw
title: "The fleet in the organisation's sources: .anfs by default, nodes a kind, private sources"
kind: plan
state: done
unit_id: vyc5p2ov6a
blocked_by_ids: [anfs-k61py]
tags: [fleet]
name: rooster
created_at: "2026-12-23T22:02:27+08:00"
closed_at: "2026-12-30T05:11:40+08:00"
generated: {by: claude-code, at: "2026-12-23T22:02:07+08:00"}
---

# The fleet in the organisation's sources: .anfs by default, nodes a kind, private sources

After the 0.51.0 release. It replaces the fleet design's separate `<owner>/.fleet` repo
(anfs-k61py's `.fleet.md`, questions 1 and 3: Claude's choices, never confirmed by the person).

**Decided:** (the person, 2026-12-23: "I'm with you on all of that", then "Yes, please") the fleet
lives in its organisation's sources, the default source `.anfs` unless a setting names another;
nodes are a kind; private sources are a general pattern of organisations, not a fleet feature;
`fleet join` warns before writing into a public repo; a node's write access to its
organisation's source is accepted.

## Why

- A fleet's owner is an account, and every anfs organisation already is one with a `.anfs`
  (rjayroach's holds `organization.yml`, `packages/`, `spaces/`): owner and organisation are one
  name.
- One clone, not two: anfs clones `.anfs` as a source (`~/.local/share/anfs/sources/<org>/anfs`);
  fleet keeps its own clone and git code (`~/.local/share/fleet/<owner>`). In the sources, fleet
  uses core's clone, update, push and sync rules (never drop a commit).
- Nodes become a kind: the design left `nodes` out because the fleet's repo was no source; in the
  sources it is an ordinary kind, `nodes/<node>/node.yml` (with the node's `machine.yml` beside
  it), declared by the fleet package, counted by `anfs catalog`.
- The layering holds: organisations and sources are core's; fleet on core is allowed, and fleet
  loses code.
- Any door writes the same repo: fleet alone, anfs alone, or both.
- No migration: no `.fleet` repo exists yet (the runbook's step 11, `fleet join`, was never run).

## Private sources

An organisation already declares several sources (anfs-t0r8s: the organisation is the
namespace, repos are storage; anfs's own `organization.yml` has three), and an address never
names a source. A private repo is one more source:

```yaml
# rjayroach/.anfs: organization.yml
name: rjayroach
sources:
  anfs:    {origin: .anfs}           # public: packages, spaces
  private: {origin: .anfs-private}   # private: the fleet's nodes, or anything else
```

- Two on one node is normal (each a clone under `sources/<org>/<label>`); a node that may not read
  the private one lacks that source and has a partial, valid view (fleet says it cannot see the
  nodes).
- Moving resources between them is `lib/anfs/move.sh` (kernel AGENTS.md "Moving a resource between
  sources"): the fleet moved from `.anfs` to `.anfs-private` is a move of `nodes/`.
- When the private repo's name must stay private too, the source is listed in each node's
  `~/.config/anfs/machine.yml` only (the machine layer adds sources and overrides the rest), not in
  the public `organization.yml`.
- Any kind may live there: packages, spaces, containers, a person's own config.

## Spec

1. fleet reads its nodes from every source of its organisation (`fleet node list`, `show`,
   `fleet show`); its own clone, `~/.local/share/fleet/<owner>`, and its git code go.
2. `nodes` declared as a kind in the fleet package's `package.yml` (`meta: {kinds: [{name: nodes,
   noun: node}]}`), the folder `nodes/<node>/` with `node.yml` and the adopted `machine.yml`.
3. The source `fleet join` writes to: the organisation's default source unless a setting names
   another (in `organization.yml`, e.g. `fleet: {source: private}`, or a fleet setting: decided in
   the build, smallest reversible).
4. A node name in two sources of one organisation is an error (`fleet node list` and `join` say
   both), never a silent first-wins: two entries for one physical machine are always a mistake.
5. `fleet join` warns before writing into a source whose repository is public (asked first; `-y`).
6. `fleet leave` and `fleet join`'s machine.yml link: the link points into the source's clone;
   `leave` restores a file (as now), and `anfs implode` with the fleet joined leaves the machine as
   before (kernel AGENTS.md "Every change to the machine is shown and reversible").
7. Docs: the consumers' docs describe private sources as a pattern of organisations; the fleet's
   README and the developers' glossary ("fleet": its `.fleet` repository) say the organisation's
   sources. The fleet design (`.fleet.md`) gets a note that this item replaces its repo choice.
8. Tests: bats with two sources (public and private) in a temp HOME; a node in both; a node
   without the private source; join's warning; leave and implode.

Access to a private source (an ssh or deploy key, the bootstrap secret) stays anfs-gu7u9's
question.

## Log

### 2026-12-30

- state: ready → done (claude): Closed per badger Q5 (the person, 2026-12-30): built, merged 94ae2cbd, shipped 0.51.0 and 0.52.0; its source setting and nodes kind replaced by badger's change (kernel 2d32fb55: the operations space's repository, ANFS_FLEET_REPOSITORY)
- Read against the repository scope rule (oboe, anfs-mh1cm, 2026-12-30): .anfs the organisation, sources definitions, a space's repository instances.
- badger (anfs-gu7u9) rewritten 2026-12-30 (4da7ea0) into one current plan built on this item; its Q4 asks to close rooster as done and confirm the build's choices; its Q1 asks where a fleet's nodes are stored (Rec: a private source of the organisation, fleet).

### 2026-12-23

- state: draft → ready (claude-code)
- Built on kernel branch `e1qgw` (f5124748, worktree ~/work/e1qgw-kernel; not merged: the
  0.51.0 freeze): fleet reads its nodes from every source of its organisation (resolve.sh's
  `anfs_sources nodes`); its own clone, `--origin`, `fleet.yml` and its git code are gone; `nodes`
  declared in the fleet package's `meta.kinds` (`anfs catalog list nodes` counts them); a node in
  two sources an error naming both (`node list`, `join`, `node show`); `join` asks before writing
  into a public repository (`-y`); `show` and `node list` take an organisation and say which of
  its sources this machine cannot see; "owner" replaced by organisation in fleet's help, README
  and the fleet ui (which shows each node's source); the consumers' docs (`sources-and-the-catalog.md`,
  "Private sources") describe private sources as a pattern of organisations. Spec 1-8 done.
- Tests: `packages/fleet/tests/fleet.bats`, 21 of 21 (two sources, public and private, in a temp
  HOME, bare origins as GitHub, the real anfs cloning them; a node in both; a node without the
  private source; join's warning; leave; `anfs implode` with the fleet joined); `anfs tool check
  packages/fleet` clean; fleet-ui's rake 24 runs, rubocop clean.
- Which source join writes: the source that already holds the node's entry, else `--source`, else
  the setting `FLEET_SOURCE` (fleet.local.env, a label), else the default source. Claude's choice,
  not confirmed by the person: a fleet setting, not a `fleet:` key in `organization.yml` (core's
  format then names no fleet, and a private source's name need not be written in the public repo).
- Whether a repository is public: GitHub's REST API, unauthenticated (`FLEET_GITHUB_API`,
  `FLEET_GITHUB_TIMEOUT`): `private: false` is public, 404 is private, a local directory is
  private; anything else (another host, no network, the rate limit) cannot tell, and asks too.
  Claude's choice, not confirmed by the person.
- `join` needs the organisation on this machine (`next: anfs organization add <org>`) rather than
  adding it itself; `fleet.yml` dropped (the organisation is the fleet's name); reads take an
  organisation (`fleet show acme`, `fleet node list acme`, `fleet node show acme/n1`) so a machine
  outside the fleet can look. Claude's choices, not confirmed by the person.
- `leave` with the entry gone restores `machine.yml.before-fleet`, else a machine.yml of no
  organisations; `anfs implode` needs nothing of fleet's (it removes `~/.config/anfs` and the
  sources: the machine as before anfs, the pushed entry kept in the repository). Claude's choice,
  not confirmed by the person: no `fleet implode`.
- Not built: `fleet move` (the nodes from `.anfs` to a private source, with history, through
  `lib/anfs/move.sh`); until then leave, move by git, join. The developers' glossary's "fleet" and
  "fleet node" now say the organisation's sources; "owner" into the glossary's Avoid stays
  anfs-46eb9's. The package's version is not bumped (the release's).
- A consequence to know: every `anfs organization` or `anfs source` change after a join edits a
  file inside the organisation's source, so that clone has local changes until they are committed
  and pushed (as with the old `.fleet` clone).
- (claude-code) Merged after 0.51.0: `e1qgw` rebased on kernel main 5fbc1940 (fdl9a's merge) with
  no conflict (f5124748 → 94ae2cbd; fleet's version is the release's 0.51.0) and merged
  `--ff-only` into kernel main at 94ae2cbd; the worktree and branch removed, nothing pushed.
  Tests at the rebased head: packages/fleet/tests/fleet.bats 21/21; `ppm validate` 74 ok, 27 warn,
  no fail. `ppm upgrade -y` on this Mac re-stowed fleet (0.51.0); `fleet show`: this machine is
  in no fleet.
