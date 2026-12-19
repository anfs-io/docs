---
type: item
id: anfs-pvkbg
title: "Extension keys (x-<tool>): which anfs files take them, user content (space.yml) or packaging"
kind: idea
state: draft
unit: chorus
created: 2026-12-20
generated: {by: claude-code, at: "2026-12-20T05:40:58+08:00"}
---

# Extension keys (x-<tool>): which anfs files take them, user content (space.yml) or packaging

From anfs-hgiui (2026-12-20): a tool's settings in another tool's file without the owner naming
it. Proposed: compose's rule, a key starting `x-` belongs to the tool it names (`x-chorus`) and the
file's owner skips it (pcm already uses `x-pcm:` in compose files, `core/containers/ui/compose.yml`).

The person: space.yml is content a user manages; package.yml is an internal format for packaging.
Explore before making it a standard across the toolkit. What differs:

- **Who writes it.** space.yml: the person or an operator, by hand, per space. package.yml: a
  package's author, once, shipped with the code.
- **What the extra section is for.** space.yml's: settings for an opt-in tool layered above that
  acts on the space (chorus: the guard, rules, reports). package.yml's `meta:` (`ui`, `rpc`, `vsm`):
  the package declaring what it provides to a host tool (a ui plugin, rpc verbs, a backend), read
  by core tools, so a capability declaration more than another tool's settings; a typed key
  (`provides:`) may name it better than `meta:` or `x-`.
- **compose.yml** is user content extended by other tools, the same shape as space.yml: `x-`
  fits it, and is where the rule comes from.

So a possible line: `x-<tool>` in the files a person manages and other tools extend (space.yml,
compose.yml); packaging manifests keep a typed section of their own. Decided for now: chorus's
section of space.yml (anfs-hgiui) waits on this.

Questions (the person):
1. The line above (user content takes `x-`, packaging keeps its own section), or one rule
   everywhere? Deferred by the person (2026-12-20).
2. In space.yml, `x-` at the top only, or also on a repository entry (a repo's chorus settings)?
