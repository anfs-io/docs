---
type: item
id: anfs-imyze
title: "A repository holds a kind by having its directory: instances: true, no space-name convention"
kind: plan
state: ready
unit_id: 5lzols7sd3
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

**Decided:** (the person, 2026-12-30, "yes to all"; Q5 superseded by Q10) Q6: an organisation's resources live beside a space's `space.yml` in its `.anfs`, under `resources/<kind>/` (`spaces/<path>/resources/fleet/`, `.../deployments/`, `.../targets/`, `.../people/`), linked into the space's directory as `space.yml` is; a write goes to the nearest `resources/<kind>/` up the space tree, a read takes the union down a subtree. Q7: the root space's `resources/` (`spaces/resources/`) is the organisation's own, created by its first write; people move there from `.anfs/people/`; only `organization.yml` and `spaces/` stay at `.anfs`'s top. Q8: the escape hatch: a space keeps its `resources/` in one of its own repositories marked `resources: true` (renamed from `instances: true`), same layout, when it needs its own access (git's access is the boundary). Q9: a policy of which kinds may sit in which spaces comes later, off by default. Q10: the words: *resource definition* (what a source defines: today's "resource"; a blueprint, a container, an image) and *resource* (what an organisation keeps a record of, made from a definition, in a space's `resources/`: a node, a person, a target, a deployment); *resource kind* the sort, shared by both; packages and skills are definitions only; the key `meta.resources: [{directory}]`; the verb `wsm repo find`; the rename sweep of today's "resource" is its own item, after the layout lands. Q11: an organisation may rename the directory and the ui's label in `organization.yml` (default `resources`); commands, flags, the toolkit API, `package.yml`'s key and the docs keep the word "resources"; every tool resolves the directory through `wsm repo find`.

**The process** (the person, 2026-12-30): built as a spike first, on branches, not merged; the person browses the directories, then reviews every question and answer of this item against what was built (what we want, and nothing we don't), before it merges.

**Needs the person:** the spike's review, when it's built.

**Decided:** (the person, 2026-12-30) R13, the person's: every organisation has a root space: its `.anfs` always has `spaces/space.yml` with a document store (and whatever else a root requires); `anfs setup` and creating an organisation make it; installing any space installs the spaces above it, the root at least; `wsm validate` fails without one. Reverses anfs-g85i's "a file in spaces/ belongs to the root space if there is one" and "installing a space never installs the spaces above it". Fixes a child space looking up to a parent that isn't there, and makes R1's "always a place" hold.

**Decided:** (the person, 2026-12-30) R1 yes (a write with no `--space` goes to the root's `spaces/resources/<kind>/`; sound with R13), R2 yes (the "only organization.yml and spaces/ at the top" rule is about records; definitions stay at the top).

**Decided:** (the person, 2026-12-30) R4, the person's, reversing Q3's "presence, not a declaration": `space.yml` is a manifest of the kinds a space holds: a child space holds a kind only if its `space.yml` declares it (`resources: [people, targets]`), committed and reviewed in git; the root holds every kind without declaring it (R1, R13). A write with `--space S` goes in S exactly, for a kind S declares, the tool creating its directory on the first write (nobody makes it by hand); for a kind S doesn't declare it is refused, naming the spaces that do and how to add it (a line in space.yml, or wsm's command). Writes never walk up; reads and names look up the tree (R9). `wsm validate` reports a kind's directory no declaration covers and a declared kind no tool provides. `--space` replaces `--repository` and `--source`.

**Decided:** (the person, 2026-12-30) R3 closed: the escape hatch (a space's records in a repository of its own, `instances: true`) is taken out of the merge, its code kept on a tag, and moved to its own item, anfs-ct7lo (tagged post-curtain: after release 1.0). Every record lives in the `.anfs`. "Presence still matters, but it's declared, not made" (R4).

**Decided:** (the person, 2026-12-30) R5 yes, built in tonight's fixes (wsm validate reports a space's missing `resources/` link; wsm install fixes it). R6 yes, built tonight, and generic (the person asked about nodes and devices): the pre-commit check validates every kind the kinds register declares, in any space's declared `resources/<kind>/`, not a list of kinds: fleet's nodes, hrm's people and pim's targets today, fleet's devices the day badger (anfs-gu7u9) declares that kind.

## Log

### 2026-12-30

- R3 deferred (the person, 2026-12-30, kiv): where kinds sit inside a flagged repository; 'maybe we'll need it in the future, but we definitely don't need that now. We need to keep it simple.'
- Spike built (job wombat-spike, branches only, not merged or pushed): kernel 3b149b55..1694b2c4, extensions db1dc9d, anfs 2711e03, infra 56d32cc, docs 6d558de3, roteoh scratch 130e48a; the review R1-R12 beside it
- state: done → ready (claude): Q6-Q11 decided; the spike next
- state: ready → done (claude)
- Built (job wombat-build, merged ff-only, not pushed): kernel b44250e0 wsm (instances: true in the schema; wsm repo list --instances, DIRECTORIES; wsm repo find <directory> [--space S] [--write], the verb find wsm's own in core's verbs, a read in the toolkit API as wsm.repo.find; wsm validate: organization.yml or spaces/ in any repository but an organisation's .anfs an error, two flagged repositories of one space holding one directory a warning; tests/instances.bats 8; README, the consumers' spaces page and glossary's instances), 67217456 hrm (meta.instances: people, holder .anfs), f7c8e1d3 fleet (its home through wsm repo find; <org>/operations and ANFS_FLEET_REPOSITORY removed, no alias; --repository a flagged repository or a space with one names the first; reads the union, a node in two an error; fleet.bats rewritten on a fake wsm that lists and finds, 24 of 24; README), 7b82f5b0 (find's directory column dropped: the toolkit API's param is directory); extensions 3521495 pim (meta.instances: deployments). The flags: roteoh's .anfs 456c431 (roteoh-operations), anfs's .anfs d54dbcd (anfs/technical/infra); the developers' glossary's instance directory (docs e3747f9a). Tests: bats packages/wsm/tests 282 of 285 after two expectations updated (repo ls's new key directories, validate's key list), the 3 left fail on main too (migrate.bats 2, run.bats wsm cd); fleet 24/24; hrm 28/28; pim 20 of 21, its 12 failing on main too; core verbs.bats 8/8; tool.bats 29/29; anfs tool validate wsm (with the job's library), fleet, hrm: no fail but wsm's grammar space.completed, on main too; tests/ownership.sh, layering.sh, calls.sh exit 0; fleet's ui plugin-test 4 runs 0 failures. Live: wsm repo list --instances lists roteoh/operations/roteoh-operations (holding nothing yet) and anfs/technical/infra (deployments); wsm repo find fleet --write --space roteoh/operations: none (no fleet/ yet: the first join names it); fleet show roteoh: 0 nodes, none holding fleet/. Follow-up: pim and hrm read through the helper, pinwheel (anfs-bk7mp). Open: Q5, the names.
- state: draft → ready (claude): Q1-Q4 decided
