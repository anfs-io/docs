---
type: item
id: anfs-pydub
title: "One organisation, one repo: anfs-dev and anfs-admin merge into anfs-io/.anfs"
kind: plan
state: draft
unit_id: shqle1y94k
tags: [opening-night]
name: rooftop
created_at: "2026-12-22T02:47:17+08:00"
generated: {by: claude-code, at: "2026-12-22T02:46:38+08:00"}
---

# One organisation, one repo: anfs-dev and anfs-admin merge into anfs-io/.anfs

**Decided:** the person, 2026-12-22: an organisation and the repo that defines it are one-to-one.
Every GitHub organisation has one repo named `anfs` (`<org>/anfs`): the authoritative record to
bootstrap the organisation and define it and all its resources (people, hosts, spaces,
packages, containers, images, blueprints...). A repo no longer stands for a person or an operator:
with people and hosts in it, it stands for the organisation. For anfs-io this means
`anfs-io/dev-anfs` and `anfs-io/admin-anfs` merge into one repo, renamed `anfs-io/anfs`.

## Today

| Org | Repos defining it | Local source |
| --- | --- | --- |
| anfs-io | `dev-anfs` (78 commits: packages/dev, containers, images, a machine, the anfs-dev space), `admin-anfs` (1 commit: the anfs-admin space only) | `anfs-dev`, `anfs-admin` |
| cnfs-io | `anfs` | `cnfs` |
| rws-io | `anfs` | `rws` |
| lgat-io | `anfs` | `lgat` |
| rjayroach (a user, not an org) | `anfs` | `rjayroach` |

`anfs-io/system` (core) and `anfs-io/stack` are the toolkit's sources, not an organisation's
record; they stay. anfs-ox8dn already puts people in "the organisation's root source"; this makes
that root source the org's one `anfs` repo.

## Proposed

1. Merge: `dev-anfs` is renamed on GitHub to `anfs` (history and redirects kept); admin-anfs's
   one file moves in as a second space; `admin-anfs` is archived. The spaces stay two spaces
   (anfs-dev, anfs-admin), their ids, `~/spaces/` paths and agm's guard unchanged.
2. The convention written down (core docs, consumers' voice): an organisation is `<org>/anfs`;
   `anfs src add <org>` with no URL resolves to it.
3. Follow-ups: space.yml `also:` lists, agm's governed repos, AGENTS.md and docs that name
   `anfs-dev`/`anfs-admin` as sources; every machine's `anfs src` (this Mac, node2, bp1,
   Sapphire). Waits for anfs-l2q6l, which is editing the anfs-dev repo now.

Asked the person (answered below):

1. Local source names: keep short names (`cnfs`, `rws`, `lgat`, and `anfs` for anfs-io), or name
   every source by its GitHub owner (`anfs-io`, `cnfs-io`, ...)? Recommended: the owner, since
   `anfs` as a source name reads as the tool, and the rule then has no exceptions.
2. Two spaces in one repo (anfs-dev, anfs-admin), or merge them into one space too? Recommended:
   two.
3. rjayroach/anfs: a GitHub user, not an org. Is it an organisation of one under this rule, or
   does it become the `rjm` package (your personal layer) plus your person record in the orgs
   you belong to? And does Roteoh get its own `roteoh/anfs`?
4. `anfs src add <org>` resolving to `github.com/<org>/anfs` by default: yes or no?
5. The GitHub steps are yours (rename `dev-anfs`, archive `admin-anfs`); I prepare the merge
   commit and the local re-pointing. Agreed?

## The repo name as a marker (the person, 2026-12-22, discussing question 1)

The person: the repo's name works like a `.github` directory in a repo, a marker that says "this
holds the anfs record for this organisation"; perhaps `.anfs`. Not decided. Notes:

- Precedent: GitHub's own special org repo is named `.github` (org-wide health files, the org
  profile in `profile/README.md`), so a leading dot is a legal, recognised repo name there.
- For `.anfs`: it reads as metadata, not a product; it sorts first; it removes the clash in anfs-io
  itself, where `anfs-io/anfs` would look like the toolkit's source; discovery by convention, as
  GitHub finds `.github`.
- Against: a clone named after the repo is hidden on disk (moot if the local source is named by
  its owner); other forges' rules on a leading dot are to be checked before relying on it.
- Either way the marker framing settles question 1: the organisation is the identity, so the local
  source is named by the owner (`anfs-io`), and question 4 becomes `anfs src add <owner>` resolving
  to `<owner>/.anfs`.

**Decided:** the person, 2026-12-22 (questions 1 and 4): `anfs src add <org>` with no URL finds the
organisation's repo by convention, and the source is named by its owner (`anfs-io`, `cnfs-io`):
GitHub's owner names are unique across GitHub, so local names never clash. Still open: the repo's
own name (`anfs` or `.anfs`), questions 2, 3 and 5.

Notes for the build: GitHub's users and organisations share one namespace, case-insensitive; a
renamed or deleted owner's name can be claimed by someone else, and the old redirects then stop, so
a source may record the owner's numeric id to notice (anfs-w3tnj's stable id). Another forge's
owner of the same name is a different organisation: GitHub is the default, another forge is named
(`anfs src add gitlab.com/<org>`), and its source name carries the forge only when it would clash.

**Decided:** the person, 2026-12-22: the organisation's repo is named `.anfs` (`<org>/.anfs`), the
convention. `anfs src add <org>` is a shortcut; a URL (any forge, any repo name) and the local
name can always be given instead (`--as`). The case already here: Roteoh's organisation on GitHub
is `maxcole`, so its record is `maxcole/.anfs`, and its source may be named `roteoh` with `--as`.

**Decided:** the person, 2026-12-22 (the rest):
- `anfs src add <org> [label]`: the label is the optional second argument, as `anfs src add <URL>
  [ALIAS]` takes it today (no `--as`). The first argument is a bare owner (resolves to
  `github.com/<owner>/.anfs`) or a URL.
- Question 2: the person arranges the spaces in the merged repo.
- Question 3: `rjayroach` is treated as an organisation for now (`rjayroach/.anfs`).
- Question 5: the person renames the repos on GitHub and says which orgs are done; then the
  origins of the local clones are re-pointed and confirmed.
- Local labels stay as they are (`anfs-dev`, `anfs-admin`, `cnfs`, `rws`, `lgat`, `rjayroach`):
  they are linked everywhere. A clean install gives each source its label with `anfs src add`.

## Left to build

1. `anfs src add`: a first argument with no scheme, host or path is an owner, resolved to
   `git@github.com:<owner>/.anfs` (or https, as the other sources); the alias defaults to the owner.
   Done: core d48e512.
2. Core's docs (consumers' voice): an organisation is `<org>/.anfs`; the shortcut and its overrides.
   Done: core d48e512.
3. After each GitHub rename the person reports: `git remote set-url origin` on each clone (this Mac,
   then node2, bp1, Sapphire), and confirm with `git fetch`.

## Log

2026-12-22, core d48e512 (steps 1 and 2): `anfs src add <owner> [alias]`. A first argument with
no `://`, no `git@`, no `:` and no `/`, that is no directory where it runs and is a GitHub owner
name (letters, digits, `-`), is `https://github.com/<owner>/.anfs`: https, as system.yml's shipped
sources are written (`anfs src ssh` switches it). The alias defaults to the owner; a given alias
wins; URLs and paths as before. `--help` and the declared arguments (`url`, `[alias]` with their
help) say so (the vendored SDK in the ui picks the help text up at its next vendoring). Docs:
`docs/concepts/sources-and-the-catalog.md`, "An organisation's source". Tests: one new case in
`packages/anfs/tests/sources.bats` (owner to URL, alias default, alias override, a directory
named like an owner, a URL unchanged, a non-owner word refused); sources.bats 43/43,
src-list-edit 6/6, src-ref 10/10, no network. Left: step 3 (the person's GitHub renames).

## Proposal: `anfs org`, one file per organisation (Claude, 2026-12-22; not decided)

The person, 2026-12-22: if a source is now an organisation, maybe the command is `anfs org`
(`anfs org list`: the organisations with a record here), and each organisation's settings could be
its own file named after it: no conflicts, no links, no priorities in `user.yml`, the tool managing
the files instead of repos overwriting them.

Today: `~/.config/anfs/user.yml` is a link into the person's own source
(`rjayroach/packages/anfs/home/.config/anfs/user.yml`), one file for every organisation, order as
priority, one active source; `anfs src add` writes into a repo's checkout. `system.yml` (core,
stack) is core's, linked from core.

Notes:
- GitHub's API cannot create an organisation on github.com (only on GitHub Enterprise Server's
  admin API), so `gh` cannot either: an organisation is made in the browser, like a domain. A
  create command can open that page, then make `<org>/.anfs` and scaffold it with `gh`.
- Not every source is an organisation: core and stack are the toolkit's, shipped in `system.yml`,
  and a local directory can be a source. `anfs org` is the noun people use; sources stay the
  mechanism underneath.
- One active organisation (the person's own), the rest reached by full name, is today's rule; it
  makes priority between organisations unnecessary, so per-org files need no order.
- Files written by the tool on this machine are not carried by git; a new machine learns the
  person's organisations from their own `.anfs` (their memberships, hrm's person record).

Questions:
1. `anfs org add|list|remove|show` replaces `anfs src` for people; core and stack stay in
   `system.yml` with no command; a local directory is an org with `path:`?
2. `~/.config/anfs/orgs/<label>.yml`, one per organisation (url, owner id, active, ref), written
   only by the tool, never linked; `user.yml` goes (a clean cut)?
3. Keep "one active organisation, the others by full name", so there is no priority to manage?
4. The person's `.anfs` lists the organisations they belong to, so a new machine gets them all from
   `anfs org add rjayroach`?
5. `anfs org create <name>`: the browser for GitHub's part, then `<org>/.anfs` made and
   scaffolded?

**Decided:** the person, 2026-12-22: no `anfs org`; the command stays `anfs src` (the proposal
above is dropped).

## Proposal: a sources directory, one file per organisation (the person, 2026-12-22; not decided)

`~/.config/anfs/sources/<org>.yml` (`anfs-io.yml`, `lgat-io.yml`), in today's source format, one
per GitHub organisation; `.anfs` is implied (or stated) in each; an organisation with more repos
lists them (anfs-io: `.anfs`, `stack`, `core`). A resource's address gains a segment:
`<org>/<repo>/<name>`. wsm simplifies: a source's spaces always land under `~/spaces/<org>/`,
instead of a source naming the space it writes into.

Claude's notes:
- It removes `system.yml` as a special case: core and stack are anfs-io's repos, in anfs-io's file.
  But someone outside anfs-io gets `anfs-io.yml` with core and stack only: anfs-io's `.anfs` is
  its private record. So `.anfs` is the default, not always present.
- Priority comes back across files: anfs-io's core and stack must be active for everyone, under the
  person's own organisation. A rule instead of an order: the toolkit's lowest, the person's own
  (named once, in anfs.env) highest, the rest by full name; within a file, its listed order.
- Addresses: `rjayroach/.anfs/nvim` reads badly; `<org>/<name>` could mean the org's `.anfs`, and
  `<org>/<repo>/<name>` the other repos (a repo's name and a resource's name in `.anfs` must then
  not clash). Bare names keep resolving by priority, so people rarely type the full address.
- Checkouts follow: `~/.local/share/anfs/sources/<org>/<repo>`.
- The cost of the paths: `~/spaces/anfs-dev`, `~/spaces/cnfs` are named in agm's governed
  repos, space.yml `also:` lists, memory rules and cnfs's agents. The person said local labels
  stay as they are for now; this layout is for clean installs, or one planned move.

Questions:
1. `.anfs` the default in each file, optional (a file with only `core` and `stack` for an outsider)?
2. Priority by rule (toolkit lowest, your own org highest, others by full name), no order to keep?
3. Addresses: `<org>/<name>` for the org's `.anfs`, `<org>/<repo>/<name>` for other repos?
4. Spaces under `~/spaces/<org>/<space>` (anfs-dev and anfs-admin becoming `~/spaces/anfs-io/dev`
   and `admin`, or one space `~/spaces/anfs-io`)? And now, or only on a clean install?
5. Files written by `anfs src` only, never linked from a repo?

**Decided:** the person, 2026-12-22, on the sources-file proposal: (1) `.anfs` is the default in
each organisation's file, not always present; (3) a two-segment address `<org>/<name>` means the
org's `.anfs`, three segments `<org>/<repo>/<name>` another repo; (5) only `anfs src` writes the
files, none is linked from a repo. (2) Priority as apt's pin priority: a number on each repo in
its organisation's file, replacing `active:`; the numbers and defaults are to be proposed. (4)
open: the person asked what the path cost means.

The person, 2026-12-22, revisiting (5): the list of an organisation's repos must come from
somewhere: from its `.anfs`, so a change travels with the repo instead of staying local to one
machine. Claude's proposal (not decided), apt's own split:
- the declaration (the org's repos, their URLs, default priorities) is a file in `<org>/.anfs`,
  read by `anfs src` from the checkout (no copy, no link): apt's `sources.list.d` file that a
  vendor's package ships;
- the machine's choices (a pin that differs from the default, a repo left out) are
  `~/.config/anfs/sources/<org>.yml`, written only by `anfs src`, often absent: apt's
  `preferences.d`. Shared text and local choice never share a file, which was the conflict.
- An outsider cannot read anfs-io's private `.anfs`, so the toolkit's declaration (core, stack)
  ships with the distro (the formula), or anfs-io's `.anfs` is public.

**Decided:** the person, 2026-12-22, on where the files come from: an organisation's file in
`~/.config/anfs/sources/` is a declaration of its repos and what they are, linked from the repo;
a machine's priorities are one separate file, specific to the machine and often absent, declaring
the priorities applied to each organisation's repos. The tool ships `anfs-io.yml` listing core and
stack (public repos, meant for the tool). Open: anfs-io's `.anfs` is implied by default, but most
machines must not get it (only the developers and the person).

Claude's recommendation on the open point and the file's name (not decided):
- the implied `.anfs` applies when an organisation is added (`anfs src add <org>`); a file says
  what it holds, and the shipped `anfs-io.yml` states its repos (core, stack) and no `.anfs`. A
  developer who runs `anfs src add anfs-io` gets the `.anfs`, whose own declaration replaces the
  shipped one (and still lists core and stack). No clone of a private repo is ever attempted on a
  machine that did not ask: it would fail at every update, or prompt for credentials.
- the priorities file cannot be named `priorities.yml` beside the organisations' files: a GitHub
  organisation could be named `priorities`. A name no owner can have (owners are letters, digits
  and hyphens), `_priorities.yml`, or the file one level up (`~/.config/anfs/priorities.yml`).

**Decided:** the person, 2026-12-22, on paths after the space move: rewrite only the live
instructions (AGENTS.md files and skills that name a path, the shared agent brief, memory rules,
space.yml `also:` and agm's settings; cnfs's by its own agents), the bare minimum, in the move's
commit; one note in MIGRATION.md and the store's AGENTS.md maps the old paths to the new; history
keeps its words; no symlink from an old path.

**Decided:** the person, 2026-12-22: the machine's priorities file is `~/.config/anfs/priorities.yml`,
one level above the organisations' files (no clash with an organisation named `priorities`).

**Decided:** the person, 2026-12-22: `.anfs` is not implied; every organisation's file states it,
as its first repo, then any other repos with their labels (`cnfs-io.yml`: `.anfs`, ...). The
shipped `anfs-io.yml` lists core and stack only. This replaces "implied" above.

## Proposal: the machine's file lists its organisations (the person, 2026-12-22; not decided)

Instead of `priorities.yml`, the machine's file (`spaces.yml` or `orgs.yml`) declares each GitHub
organisation that should be on this machine, each mapped one-to-one to a space by the tools; an
entry may list repos of that organisation to clone too, and may give them priorities. Listing an
organisation implies its `.anfs`: the tools clone it, and its declaration of its repos is linked
into `~/.config/anfs/sources/<org>.yml`, as decided. Two places, merged: the organisation's
declaration (from its `.anfs`) and the machine's file, which overrides, sets priorities across all
sources, and says which organisations are here.

Claude's notes:
- Name: `orgs.yml`; `spaces.yml` would sit beside wsm's `space.yml` and mean something else.
- It answers anfs-eg9ko's question 1: the machine's pins (`ref`) live here with the priorities.
- The toolkit (core, stack) stays out of it: the tool ships `sources/anfs-io.yml` (core, stack),
  always present, so an outsider's `orgs.yml` need not name anfs-io and no private clone is
  tried. A developer lists anfs-io; its `.anfs` is cloned and its declaration replaces the shipped
  link.
- Shape, for example:
  `anfs-io: {repos: {core: {priority: 100, ref: main}, stack: {priority: 200}}}`,
  `rjayroach: {priority: 900}` (the org's priority is its repos' default), `cnfs-io: {}`.
- Written by `anfs src` (add, remove, set-ref, a priority command); never linked from a repo.

**Decided:** the person, 2026-12-22: the machine's file is `~/.config/anfs/sources.yml` (it
replaces `user.yml`, `system.yml` and the priorities file), beside the `~/.config/anfs/sources/`
directory where each organisation's `.anfs` links its declaration (`<org>.yml`). The tool ships
`sources.yml` declaring anfs-io with core and stack, no `.anfs`. A developer adds `.anfs` to
anfs-io's entry on their machine; its declaration is then merged in, and repos added to it (in
the `.anfs` repo's own file) reach every developer. The machine's file overrides and sets
priorities and refs. Apt's layout: `sources.list` and `sources.list.d/`.

Claude's refinement (not decided): a file the tool ships and the person edits conflicts at the
next upgrade (dpkg's conffile problem). So the tool's default (anfs-io: core, stack) is read from
the installed tool itself, read-only, as the lowest layer; `~/.config/anfs/sources.yml` starts
empty and holds only this machine's additions and overrides. Merge order, lowest first: the tool's
default, the organisations' declarations (`sources/<org>.yml`), the machine's `sources.yml`. A new
release can then change the toolkit's list without touching anyone's file.

**Decided:** the person, 2026-12-22: the layers above (the tool's read-only default, the
organisations' declarations, the machine's `sources.yml`, which starts empty).

## Spaces when an organisation has several source repos (the person, 2026-12-22; open)

`~/spaces/<org>/` is the organisation's; `.anfs`'s spaces go straight under it. A second source
repo of the same organisation that declares spaces would want `~/spaces/<org>/<repo>/...`, and a
repo named `marketing` clashes with a space named `marketing` in `.anfs`.

Claude's recommendation (not decided): only an organisation's `.anfs` declares spaces. A space is
the organisation's structure (its repos, its people's seats, hrm's records), so it belongs in the
record; the other source repos bring resources (packages, containers, skills...), never spaces. A
marketing team's repo is then a repository of the `marketing` space (`~/spaces/<org>/marketing/
<repo>`), declared in `.anfs`; the team can own that space's file through CODEOWNERS on
`.anfs/spaces/marketing/`. One declarer per organisation: no clash is possible. The alternative,
every repo declaring spaces under its own name, needs the clash rule (a repo's name and a `.anfs`
space's name never equal), checked at `anfs src add`, across repos owned by different people.

The person, 2026-12-22, on "only `.anfs` declares spaces": then what of people and hosts? It is
fine for a small organisation, but at 10,000 people nothing can be delegated: a 400-person
marketing team does everything through `.anfs` instead of its own repo with its own spaces.
Perhaps the reverse (`.anfs` declares no spaces, every other repo does)? Not settled: to keep
discussing; flexibility has paid off before.

Claude's thinking (2026-12-22, not decided): the question is not which repo may declare which
kind, but who owns which name. DNS's answer: the root zone holds names and delegates subtrees;
a delegate is authoritative inside its subtree and nowhere else.
- `.anfs` is the organisation's root. Every name under the organisation (a space, a team) has
  exactly one owning repo; `.anfs` holds the table of delegations (`spaces: {marketing:
  {delegate: <org>/marketing}}`), and owns whatever it has not delegated.
- A small organisation delegates nothing: `.anfs` declares everything, one repo. A large one keeps
  `.anfs` thin (the delegations, the owners, the app, org-wide policy); marketing's repo declares
  its spaces under `~/spaces/<org>/marketing/`, and may delegate further.
- No clash is possible: a repo can declare only under names delegated to it, and the tools check
  it. "Only `.anfs` declares spaces" and "`.anfs` declares none" are the two ends of this.
- Resources need none of it: their addresses already carry the repo (`<org>/<repo>/<name>`).
- People and hosts: identities are organisation-wide (one person in two teams must be one
  record), so a delegated team holds its members and seats, not separate identities. At thousands
  of people the source of identities is the IdP (authentik, Google Workspace) and the host
  manager, not files in git; the records in a repo then name and reference them.

**Decided:** the person, 2026-12-22: delegation by name is the model (DNS-style, above): `.anfs`
is the organisation's root and holds the delegations; each name has one owning repo. The details
(the table's shape, how deep, what the tools check) are still to design.

Use cases to test it (the person and Claude, 2026-12-22):
1. A large organisation (above): holds.
2. A marketing firm with many clients: `.anfs` delegates `clients/<client>` to a repo per client
   in the firm's organisation. Holds.
3. The client is itself an anfs organisation (stretch): the work's home is the client's, or the
   firm's? Delegation across organisations (the client's `.anfs` delegates a space to the firm's
   repo, or the reverse); outsiders' seats (anfs-pz4sy's tiers); at the engagement's end the
   delegation is removed, or the repo transferred to the client and the delegation follows it.
4. Roteoh, a consultancy inside its clients' organisations (stretch, the person's own case): one
   person and one laptop in several organisations; a host is the person's (their own `.anfs`),
   and each organisation references it rather than owning a copy.
5. RWS and its tenants, LGAT first (stretch): resources owned by one organisation (RWS's hosts)
   run another's workloads (LGAT's); a reference across organisations, not a delegated name.
6. Policy over a delegation (stretch): what the root requires (a security setting, a skill) must
   hold inside delegated subtrees; a delegate can add but not override what the root enforces
   (group policy's "enforced"). Ties to the open priority question (anfs-vlxf0).
7. A reorganisation: a team splits, or a delegated repo is renamed or moves to another
   organisation (an acquisition): the delegation table changes, ids keep references (anfs-w3tnj),
   paths move with notice (anfs-582d5).

## `links:` and `also:` (the person, 2026-12-22; open)

Goal (the person): remove both keys from space.yml without losing what they do. Today `links:` only
makes a link (anfs-dev's `sources` -> `~/.local/share/anfs/sources`); `stores.also` names repos
outside the space's tree that dsm and rsm count and agm's guard covers (anfs-dev: core, stack,
anfs-dev; rws: its own source). Two ideas, Claude's evaluation:

A. On a machine with the organisation's space, its source repos live in the space and
   `~/.local/share/anfs/sources/<name>` links to them: one copy, in the tree, so neither key is
   needed. Holds, and needs little new: `anfs src add` already takes a local directory and links
   it. It generalises beyond anfs-io: any organisation's source repos (rws's `.anfs` is today's
   `also: [rws]`) sit under `~/spaces/<org>/` when that space is installed, and stay plain clones
   in `sources/` when it is not (an outsider's core and stack). To watch: tools that remove or
   re-clone a source must treat the link as a link (never delete through it), and tools keyed on
   paths (agm's guard, harness state) must resolve the link to the space's path.
B. Two copies, the space's for development and `sources/` for the running tools, switched by an
   env (as `ANFS_LIB`). Brittle: installed packages are links into one checkout, so a switch is a
   re-link, not an env flip; services (launchd, the ui's container) and agents' shells each need
   the switch; two copies drift. The goal behind it (develop without breaking the tools this
   machine runs on) is met elsewhere: running a release (anfs-eg9ko's pins) and, later,
   development in the dev VM (anfs-c5s5e's target layout).

Recommendation: A, and both keys go.
