---
type: item
id: anfs-imyze
title: "A repository holds a kind by having its directory: instances: true, no space-name convention"
kind: plan
state: ready
unit_id: wsm-spaces
name: wombat
needs: person
created_at: "2026-12-30T05:28:14+08:00"
generated: {by: claude, at: "2026-12-30T05:28:15+08:00"}
---

# A repository holds a kind by having its directory: instances: true, no space-name convention

## Why

A space's name carries no meaning to a tool (the person, 2026-12-30: "a space is meant to be completely flexible and make no assumptions about how the end user wants to use it"). fleet's change (kernel 2d32fb55, anfs-gu7u9) found its home by the name `<organisation>/operations` or a per-machine `ANFS_FLEET_REPOSITORY`: both go. A repository says what it holds instead; an organisation may keep its people in an hr repository, its fleet in the technical team's, each in its own space.

## Spec

1. **The flag**: a repository entry in a `space.yml` may say `instances: true` (wsm's schema): the
   repository holds instances, and only a flagged one is looked in. A code repository's own
   `people/` or `deployments/` is never read as the organisation's. The organisation
   (`organization.yml`) and its spaces (`spaces/`) are `.anfs`'s alone: `wsm validate` refuses
   either in any other repository of a space.
2. **Presence is the declaration**: a flagged repository holds a kind of instances when the kind's
   directory is at its top, laid out as in `.anfs` (`fleet/`, `deployments/`, `people/<handle>/`).
   Creating the directory is the declaration; nothing lists it.
3. **Packages declare their directory**, in `package.yml`: `meta.instances: [{directory: <dir>,
   holder: <default>}]`, `holder` optional (`.anfs`: the organisation's default source). fleet
   `fleet`, pim `deployments`, hrm `people` with holder `.anfs`. wsm reads the installed packages'
   declarations (`anfs_declared instances`) and names no package.
4. **What each flagged repository holds**: `wsm repo list --instances`, the flagged repositories
   alone, each with the declared directories found in its clone (derived by looking).
5. **One helper, every tool**: `wsm repo find <dir> [--space S] [--write]` (JSON for tools, a read in
   the toolkit API). A write: the nearest flagged repository up the space tree from S (the active
   space when none) that has the directory, else the organisation's only one that has it, else
   the package's default holder, else none (the tool asks for `--repository`, which names its
   place once). A read: every flagged repository of S's organisation installed here that has the
   directory (`--space` narrows to S's subtree), and the default holder when it has it.
6. **Several holders** (Q4 c): at most one flagged repository with a directory per space, else
   `wsm validate` warns (and a write there is refused as ambiguous); spaces may each have one, for
   departments or regions. A read takes the union; the same record in two is the tool's error.
   Who sees what is git's access to each repository.
7. **fleet** finds its home through the helper: `fleet join` writes to `wsm repo find fleet
   --write`, else `--repository` (a flagged repository of the organisation) names the first; its
   reads take the union (a node in two is an error). `<org>/operations` and
   `ANFS_FLEET_REPOSITORY` are gone, no alias.
8. **Flagged now**: roteoh's `roteoh/operations/roteoh-operations` (roteoh's `.anfs`) and anfs's
   `anfs/technical/infra` (anfs's `.anfs`). roteoh/operations stays, a name only; no data moves.
9. **Reverses**: kernel 2d32fb55's `<org>/operations` default and `ANFS_FLEET_REPOSITORY`; oboe
   (anfs-mh1cm) Q3's "rooster's setting names it"; Q1's `holds:` list (Q3). Badger (anfs-gu7u9)
   Q2's home through wsm is through the helper now; parade (anfs-mrzy0) Q4's secrets map is a
   directory of a flagged repository when sardine builds it.

## Plan

1. wsm (kernel): `instances` in the schema; `wsm repo list --instances`; `wsm repo find` (a verb
   `find` of wsm's own in core's verbs); validate's refusal and warning; tests in
   `packages/wsm/tests/instances.bats`; the README and help.
2. The declarations: `meta.instances` in fleet's and hrm's package.yml (kernel), pim's
   (extensions).
3. fleet (kernel): the helper for its home, the setting and the default removed, tests on a fake
   wsm, README.
4. The flags: `instances: true` in roteoh's `.anfs` (spaces/operations/space.yml) and anfs's
   (spaces/technical/space.yml), a commit each, not pushed.
5. The words: `instances` (consumers') and `instance directory` (developers').

Undo: `git revert` of the merges in kernel and extensions and of the two flag commits (nothing
pushed); no data moves, nothing on the machine changes (no fleet is joined).

## Questions

Q1. The shape above (holds: on a repository entry, packages declaring what they keep, wsm answering, no name convention). **Decided** (the person, 2026-12-30: "certainly the right direction for the shape").
Q2. A holder in another organisation's space? **Decided: no** (the person, 2026-12-30), as kb17o.
Q3. **Decided** (the person, 2026-12-30, revised in discussion; reverses Q1's `holds:` list): presence, not a declaration. A repository holds a kind when the kind's directory is in it, laid out as in `.anfs` (`fleet/nodes/`, `people/<handle>/`, `deployments/`); a repository entry's `instances: true` says which repositories are scanned (fast, and a code repository's own `people/` or `deployments/` is never read as the organisation's). Packages declare their directory in package.yml (Q1's part stands). The organisation (`organization.yml`) and its spaces are `.anfs`'s alone: wsm refuses them elsewhere. A kind with a default holder (people: `.anfs`) needs nothing; the first write of a kind found nowhere names its repository once (`--repository`), and creating the directory is the declaration. wsm shows what each flagged repository holds (`wsm repo list --instances`), derived. The word `instances` goes through the glossary.
Q4. **Decided: c** (the person, 2026-12-30): several repositories may hold a kind, for departments or regions as spaces: at most one flagged repository with a kind per space; a write goes to the nearest repository up the space tree that has the kind, else the organisation's only one, else it names its place (`--repository`); a read takes the union of those installed here (`--space` narrows it to a subtree); the same record in two is an error. Who sees what is git's access to each repository, not anfs's policy.
Q5. **The package's key and the words** (asked 2026-12-30; built per its Rec, a rename if not):
`meta.instances: [{directory: <dir>, holder: .anfs}]` in package.yml (one list, since a package
may keep several; `holder` its default where none has it); the consumers' term *instances* ("what
an organisation runs and keeps a record of ... in the repositories its spaces mark `instances:
true`"), the developers' *instance directory*; the helper's verb `find` (wsm's own, in core's
verbs: `wsm repo find <directory> [--space S] [--write]`). Rec: yes.

**Needs the person:** Q5 (the names only; the build stands either way).

## Log

### 2026-12-30

- state: draft → ready (claude): Q1-Q4 decided
