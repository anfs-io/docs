---
type: item
id: anfs-e1qgw
title: "The fleet in the organisation's sources: .anfs by default, nodes a kind, private sources"
kind: plan
state: ready
unit: machines
after: [anfs-k61py]
created: 2026-12-23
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
   README and the builders' glossary ("fleet": its `.fleet` repository) say the organisation's
   sources. The fleet design (`.fleet.md`) gets a note that this item replaces its repo choice.
8. Tests: bats with two sources (public and private) in a temp HOME; a node in both; a node
   without the private source; join's warning; leave and implode.

Access to a private source (an ssh or deploy key, the bootstrap secret) stays anfs-gu7u9's
question.

## Log

### 2026-12-23

- state: draft → ready (claude-code)
