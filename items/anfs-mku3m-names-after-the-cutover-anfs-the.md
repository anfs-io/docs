---
type: item
id: anfs-mku3m
title: "Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door"
kind: plan
state: draft
unit: setup
after: [anfs-k61py]
needs: person
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T21:43:40+08:00"}
---

# Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door

**Needs the person:** 

After the 0.51.0 release (the person, 2026-12-23: "file it as an item for after the release"). It
is the rename anfs-k61py left for later ("will do a rename after the cutover as structure and
names become clearer", the person's answer 17).

## The problem

The functions are in the right places after anfs-k61py; the names are not. "anfs" names five
things at once:

1. the organisation and brand (anfs.io, anfs-io on GitHub);
2. the agent layer (dsm, wsm, agm, anfsd, herdr): the formula `anfs`;
3. core's command `anfs` (setup, source, implode), which ships in `anfs-core`, not in `anfs`;
4. core's package `anfs/anfs`, which every package depends on: the reason the agent door's
   package had to be called `anfs/anfs-temp`;
5. the organisation id in every package name (`anfs/ppm`, `anfs/fleet`).

A person who uses ppm alone for their own packages (the person will: their own repo, like nvim
and tmux) runs `anfs`, from `anfs-core`, with packages named `anfs/...`, and never an agent.

## The framing proposed

"Agent-native" is not "for agents only": a stack a person and an agent can both operate, every
part (CLI first, typed lists, `--json`, the RPC with grants, a plan before a change, every change
reversible). By that reading ppm and fleet are agent-native without an agent near them, and the
full stack is core (one machine's software) plus agents plus fleet (many machines).

## The proposal

- anfs stays the umbrella: the brand, the organisation, and the `anfs` command that spans the
  layers.
- The layers carry layer names under it: `anfs-core` (as now), the agent layer's own name (for
  example `anfs-agents`), and fleet's (for example `anfs-fleet`). The agent door's package becomes
  `anfs/agents` (today `anfs/anfs-temp`); fleet's stays `anfs/fleet`.
- Core alone is a third door, made official: `install.sh --core` and a page in the docs ("just the
  package manager, for your own machines"). `brew install anfs-io/tap/anfs-core` already works
  (anfs-k61py task 7).
- ppm keeps its name: "portable" (the person's answer 13) fits a person's packages on any of
  their machines and an organisation's (RWS) alike.

The cost: renaming the agent layer's formula and core's `anfs/anfs` touches every `depends:
[anfs]`, the tap, install.sh and the docs: a release of its own. Each settled name goes into its
glossary through the domain-modeling skill.

**Needs the person:**

1. Is "anfs is the umbrella; the agent layer gets its own name" the direction?
2. The agent layer's name, and fleet's formula's (`anfs-agents` and `anfs-fleet`, or others)?
3. Make the core-alone door official (`install.sh --core` and a docs page)?
4. Core's package `anfs/anfs`: renamed (`anfs/core`), or kept, with only the formulas renamed?
