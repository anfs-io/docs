---
type: item
id: anfs-r43pk
title: "A space governs its own repositories: a sub-space's guard is delegated to its own space.yml"
kind: bug
state: draft
unit: agents
needs: person
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T00:28:18+08:00"}
---

# A space governs its own repositories: a sub-space's guard is delegated to its own space.yml


Found 2026-12-24: the anfs space's guard (`agents.hooks.before-edit.guard.except` in
anfs-io/.anfs `spaces/space.yml`) named `anfs/orig/marketplace` and `anfs/orig/ans`, repositories
of a sub-space, and now names `anfs/marketing/ans`. A parent reaching into a sub-space is a leak:
the person looked for ans's guard in the space that holds ans, and it was not there.

Today (agm guard.sh, `agm help guard`): the guard cascades as every hook does (the machine's
defaults, the organisation's root space, each ancestor, the space, the machine's overrides); a
level comes down the tree, and `except` is a union down the tree that takes a repository's name
(the stating space's) or an id (`<space>/<name>`, any space's).

**Decided:** (the person, 2026-12-24) a space.yml is responsible for everything in its space; a
sub-space is delegated: its own space.yml governs its repositories, and a parent does not name
them. The current behaviour is a bug.

## Proposal (Claude's)

1. `except` names only the stating space's own repositories (a bare name); an id of another
   space's repository is an error: `agm guard show` reports the space's guard as wrong, `wsm
   validate` says to move it into that space's space.yml.
2. A sub-space states its own guard: anfs/marketing's space.yml gets
   `agents.hooks.before-edit.guard: {except: [ans]}` (or `off`), and the anfs space's except loses
   `anfs/marketing/ans`.
3. `wsm migrate` moves an except id into the space it names (shown with `-n`, committed with
   `--commit`), so an old space.yml is fixed by the command, not by hand.
4. "delegate" into the glossaries (the domain-modeling skill): a sub-space is delegated its own
   repositories' rules.

**Decided:** (the person, 2026-12-24) a sub-space inherits: one that states nothing gets
everything from its parent space, and so on up to the root space. Only what a space names
(its own repositories) stops at the boundary.

**Decided:** (the person, 2026-12-24) the words, Unix's directory words for spaces: root space,
parent space (the nearest space above: a directory between with no `space.yml` is a directory, not
a space), subspace (one word, as subdirectory), inherit, delegate; a setting a subspace may change
freely, a policy it may tighten and never loosen (the guard's level, approvals, tsm's checks, the
update policy). Cascade stays the builders' word for the mechanism, linking the consumers' inherit
and policy. Written in kernel 731f9019 (consumers') and the docs store's GLOSSARY.md. Policy's
tighten-only is not built yet: today a subspace may loosen anything, so this item builds it before
the glossary's word is true.

**Needs the person:**

1. The same rule for the other things a parent names in a sub-space (stores:, a rule's job
   repos, links), or the guard alone in this item (Claude's recommendation: the guard here, an
   audit of the others written on this item for the next)?
