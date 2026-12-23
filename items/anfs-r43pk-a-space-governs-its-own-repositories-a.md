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

**Needs the person:**

1. Inheritance: a sub-space that states no guard still inherits the level from above (anfs's
   `block` covers marketing's repos until marketing says otherwise), and only `except` stops at
   the boundary (Claude's recommendation: safe by default, and the sub-space can always say
   otherwise). Or nothing crosses the boundary: a sub-space that states no guard is not governed?
2. The same rule for the other things a parent names in a sub-space (stores:, a rule's job
   repos, links), or the guard alone in this item (Claude's recommendation: the guard here, an
   audit of the others written on this item for the next)?
