---
type: item
id: anfs-r43pk
title: "A space governs its own repositories: a subspace's guard is delegated to its own space.yml"
kind: bug
state: draft
unit_id: 4oxn1ouk65
needs: person
tags: [security]
name: cocoa
created_at: "2026-12-24T00:28:18+08:00"
generated: {by: claude-code, at: "2026-12-24T00:28:18+08:00"}
---

# A space governs its own repositories: a child space's guard is delegated to its own space.yml


Found 2026-12-24: the anfs space's guard (`agents.hooks.before-edit.guard.except` in
anfs-io/.anfs `spaces/space.yml`) named `anfs/orig/marketplace` and `anfs/orig/ans`, repositories
of a child space, and now names `anfs/marketing/ans`. A parent reaching into a child space is a leak:
the person looked for ans's guard in the space that holds ans, and it was not there.

Today (agm guard.sh, `agm help guard`): the guard cascades as every hook does (the machine's
defaults, the organisation's root space, each ancestor, the space, the machine's overrides); a
level comes down the tree, and `except` is a union down the tree that takes a repository's name
(the stating space's) or an id (`<space>/<name>`, any space's).

**Decided:** (the person, 2026-12-24) a space.yml is responsible for everything in its space; a
child space is delegated: its own space.yml governs its repositories, and a parent does not name
them. The current behaviour is a bug.

## Proposal (Claude's)

1. `except` names only the stating space's own repositories (a bare name); an id of another
   space's repository is an error: `agm guard show` reports the space's guard as wrong, `wsm
   validate` says to move it into that space's space.yml.
2. A child space states its own guard: anfs/marketing's space.yml gets
   `agents.hooks.before-edit.guard: {except: [ans]}` (or `off`), and the anfs space's except loses
   `anfs/marketing/ans`.
3. `wsm migrate` moves an except id into the space it names (shown with `-n`, committed with
   `--commit`), so an old space.yml is fixed by the command, not by hand.
4. "delegate" into the glossaries (the domain-modeling skill): a child space is delegated its own
   repositories' rules.

**Decided:** (the person, 2026-12-24) a child space inherits: one that states nothing gets
everything from its parent space, and so on up to the root space. Only what a space names
(its own repositories) stops at the boundary.

**Decided:** (the person, 2026-12-24) the words, Unix's directory words for spaces: root space,
parent space (the nearest space above: a directory between with no `space.yml` is a directory, not
a space), child space (one word, as subdirectory), inherit, delegate; a setting a child space may change
freely, a policy it may tighten and never loosen (the guard's level, approvals, tsm's checks, the
update policy). Cascade stays the developers' word for the mechanism, linking the consumers' inherit
and policy. Written in kernel 731f9019 (consumers') and the document store's GLOSSARY.md. Policy's
tighten-only is not built yet: today a child space may loosen anything, so this item builds it before
the glossary's word is true.

**Needs the person:**

1. The same rule for the other things a parent names in a child space (stores:, a rule's job
   repos, links), or the guard alone in this item (Claude's recommendation: the guard here, an
   audit of the others written on this item for the next)?
2. approvals: is a policy in `lib/anfs/policies`, but anfsd reads each space's own `approvals:`
   (no cascade): a looser one than a space above is an error in `wsm validate`, not held to by
   anfsd. Build the cascade in anfsd (runtime: the stricter step stands, a child space that states
   nothing inherits), as a new item (Claude's recommendation)?
3. The developers' cascade (GLOSSARY.md) says "the later winning": for a policy the stricter wins.
   Change it to "the later winning, but a policy, which a later layer only tightens" (the
   domain-modeling skill, yours to settle)?

## Log

2026-12-24 (Claude): built on branch `r43pk`, not merged or pushed: kernel `~/work/r43pk-kernel`
(733552de, 35c39393, ad128c2e, 992b8488, 56a07d21, on main 853a8fcc), anfs/anfs
`~/work/r43pk-anfs` (5a3ac8d), the document store `~/work/r43pk-docs` (501a7f5).
- Delegation: a guard's `except` names the stating space's own repositories (a bare name, or its
  own id). An id of another space's repository is left out of the guard (the rest of it stands, so
  the repository is guarded by its own space's cascade) and said: `agm guard show` (errors, naming
  the child space whose space.yml states it, "wsm migrate"), `agm guard ls`, `agm check` (invalid),
  `wsm validate` (an error). `wsm migrate` moves each such id into the space it names, by its
  name (`_mg_delegate`: keys created as needed, a `guard: <level>` made `{level, except}`), `-n`
  the diffs, `--commit` each source; a `role: reference` goes into the space's own except now.
- Policies tighten only: `lib/anfs/policies` is the one place (`<path> <values, loosest first>
  <by>`): the guard's level (off warn block, agm) and approvals' merge, install, push (auto
  person, by none yet). layers.sh has the `tighten` rule (`anfs_layers_policies`, `--default`,
  `--override`, `ANFS_LAYERS_LOOSE`). A child space's looser level is not applied: the stricter
  stands, `agm guard show` (Loosened) and `wsm validate` (a warning) name the layer that tried.
  The machine's overrides (hooks.override.yml, AGM_HOOKS=off, AGM_HOOKS_OFF, AGM_GUARD_LEVEL) loosen
  and `agm guard show` says so (Override: the person's escape). tsm's checks have no key in a
  space.yml today; the update policy (machine.yml's `updates:`, anfs-c1d9b) has no space layer:
  neither is in the file, which says so.
- Live: anfs/anfs's branch drops `anfs/marketing/ans` from the anfs space's except and gives
  anfs/marketing `agents.hooks.before-edit.guard: {except: [ans]}`. Merge it with the kernel's: the
  new kernel with today's anfs space.yml blocks ans (the id left out) and `wsm validate anfs` errs.
- The words: 19 lines in the kernel (AGENTS.md, READMEs, FORMAT.md, wsm's comments and schema, a
  skill, the ui's invalid message), the overview's spaces section (root space, parent space,
  child space, inherit, delegate, setting, policy, the person's example), 24 lines in 10 open items
  and units; `dsm lint --info` 44 findings to 20, the 20 left in history (dated sections, Log,
  Built, Decided, g85i's review, wsm-spaces' decisions). The ui's code and tests keep theirs.
- Tests: agm guard.bats (3 new: a child space's off, warn and before-edit: off under block still
  block; its own except allows; a parent naming it is left out and said) and hooks.bats, core
  layers.bats (tighten, policies), wsm roles.bats (migrate's delegation, -n, --commit; validate's),
  validate.bats, sources.bats: 68 ok after the rebase.
- Claude's choice, not confirmed by the person: tightening binds the space layers only (the
  machine's defaults bind no space); a delegated except is left out, not the whole guard skipped;
  `before-edit: off` is the guard's level off; a space's own id in except is its own; each space
  says its own loosening (one below inherits silently); migrate leaves an id whose space is none
  here, or whose before-edit is off, as it is (said); the overview's example has marketing/ a
  child space and technical/ a directory; kernel comments carried with the help.
- Question 1's audit (the other things a parent names below it): `stores:` names the space's own
  repositories by name; a rule's `job.repos` names sources or the space's own; `links:` is gone;
  `notices` names spaces, not repositories. As their readers document them (not traced in the
  code), none reaches into a child space: the guard was the one leak.
