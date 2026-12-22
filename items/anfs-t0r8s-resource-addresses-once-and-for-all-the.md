---
type: item
id: anfs-t0r8s
title: "Resource addresses once and for all: the organisation as the namespace, repos as storage"
kind: idea
state: draft
unit: config
needs: person
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T10:22:50+08:00"}
---

# Resource addresses once and for all: the organisation as the namespace, repos as storage

The person, 2026-12-22: with per-organisation checkouts (anfs-25m4x), today's `core/pcm` and
`stack/chorus` no longer fit "`<org>/<name>` means the org's `anfs`"; options A (strict three
segments) and B (labels as addresses) were put; the person asked for a holistic option C that scales
and just works, and ties in: the `stack` name clashing with the stacks kind (anfs-6iad), the person's
packages leaving stack (anfs-vlxf0), and, still deferred, which tools ship with the formula.

## What an address has to do

1. Name any resource of any kind exactly, on any machine, for ever (in `depends:`, docs, commits).
2. Let a person type a bare name (`pcm`, `nvim`) and get the right one.
3. Not clash when two organisations pick the same repo or resource name.
4. Survive an organisation reorganising its repos (anfs-pydub use case 7): moving a package from one
   repo to another, splitting or merging repos, renaming `stack`.
5. Scale to many organisations (the consulting firm with 20 clients, RWS's tenants) and to
   delegation by name later (anfs-pydub).

## How others do it

- Homebrew: `brew install wget` is `homebrew/core/wget`; a tap is `<owner>/<tap>/<formula>`; a bare
  name resolves if only one tap has it. The repo is in the address, so moving a formula between taps
  changes its name.
- Ansible collections: `<namespace>.<collection>.<module>`, with `ansible.builtin` implied. Same
  property: the collection (the repo) is in the name.
- Docker: `docker.io/library/postgres` is `postgres`: one official namespace is implied, everyone
  else is `<owner>/<name>`.
- Nix flakes: the consumer names its inputs locally (`nixpkgs#hello`); the address is a local
  alias, the identity is the input's URL.
- Go: a module's path (`github.com/<owner>/<repo>`) is its identity; imports may be aliased.
- apt: names are flat within the archives a machine uses; pins decide between them.

The ones whose address includes the repo (Homebrew, Ansible) make reorganising a rename for every
consumer. The ones with an owner namespace and nothing below it (Docker) do not.

## Option C: the organisation is the namespace; repos are storage

1. An address is always `<org>/<name>`, for every kind: the org is the namespace (a GitHub owner,
   already unique world-wide; the machine may label it, `roteoh` for maxcole).
2. An organisation's declaration (`sources.yml` in its `.anfs`) lists its repos; together they form
   one namespace: `<org>/<name>` is looked up across that org's repos, in its declared order. A name
   two of an org's repos both define is the org's own conflict: `anfs src`/lint refuses it, as a
   package registry refuses a duplicate.
3. Repos never appear in an address. Moving a package from `stack` to `anfs`, splitting a repo,
   or renaming `stack` (anfs-6iad) changes no address and no `depends:`.
4. On disk, per-org checkouts stay (`sources/<org>/anfs`, `sources/<org>/<repo>`): that is where
   things are kept, not how they are named.
5. A bare name resolves by priority across organisations (anfs-25m4x), `resolve: explicit` keeping an
   org out of bare names.
6. The toolkit: anfs-io's namespace is `anfs`, so core's and stack's resources become `anfs/pcm`,
   `anfs/chorus`, `anfs/postgres`. Optionally, like Docker's `library`, the `anfs` namespace may be
   implied in a full name too, so `pcm` is unambiguous wherever anfs-io's is the only one.
7. The person's packages (anfs-vlxf0) are `rjayroach/<name>`, wherever they are kept.

What it costs: every `core/<name>` and `stack/<name>` reference becomes `anfs/<name>` (33 in core's
YAML alone, plus stack, docs, tests, skills, memory rules); a resource name must be unique within an
organisation across its repos (checked 2026-12-22: core and stack share no resource name of any kind today).

What it does not decide: which repo a resource lives in, which tools ship with the formula (still
deferred), or stack's new repo name (anfs-6iad), all of which become free choices.

## Compared

| | A: `<org>/<repo>/<name>` | B: `<label>/<name>`, labels unique | C: `<org>/<name>` across its repos |
|---|---|---|---|
| Today's names | all change (`anfs/core/pcm`) | none change | `core/`, `stack/` become `anfs/` |
| Reorganising repos | renames for consumers | renames (labels follow repos) | no change |
| Two orgs, same repo name | fine | label clash, someone renames | fine |
| Typing | longest | short | short |
| Scales to many orgs | yes | labels become a registry to manage | yes |

## Spaces: a path, not a name (the person, 2026-12-22)

Every other kind has a flat name; a space's name is a path in a tree, and the tree is the
organisation's. Today wsm already names a space by its path: the source's label, then its folders
(`lgat/next`, `cnfs/partitia`), installed at the same path under `~/spaces` (`~/spaces/lgat/next`),
each with a stable id (`id:` in its space.yml) that does not change when the path does.

The person's worked example: lgat's `anfs` defines spaces `product` and `technical`; marketing is its
own repo whose spaces are a root and `social-media`. Under option C, the organisation's space tree is:

```
lgat/                     lgat's anfs (its root space)
lgat/product              lgat's anfs
lgat/technical            lgat's anfs
lgat/marketing            the marketing repo's root space, mounted here
lgat/marketing/social-media   the marketing repo
```

`wsm install lgat/marketing/social-media` is the full path in that tree, never trimmed. The address
is still `<org>/<path>`, not `<org>/<repo>/<name>`: `marketing` is where lgat mounted the repo, not
the repo's name (the repo could be `lgat-io/mktg` and still mount at `marketing`). That is the
delegation (anfs-pydub), DNS's zone cut: the org's declaration says which subtree each repo serves.

Claude's proposal (not decided):
- an org's declaration gives each repo that holds spaces a mount point (`marketing`; default: none,
  its spaces sit at the org's root);
- the space tree is checked like a zone: two repos may not serve the same path, and a mount point
  may not be a space the parent already defines;
- what a space is (its id) never depends on its path, so moving a subtree to another repo, or
  remounting it, changes paths but no identity (chorus already uses ids: anfs-w3tnj).

A consequence to confirm: the root space of anfs-io's `anfs` is `anfs` under the new label, so
`~/spaces/anfs-dev` would become `~/spaces/anfs` unless a space can keep its own path.

**Needs the person:** the choice of model and the four questions after it.

## Open

1. Option C as the model (Claude recommends it), or A, B, or another?
2. Within an organisation, a name defined in two of its repos: refused (recommended), or the
   declared order wins?
3. The toolkit's namespace: `anfs` (recommended), and is it implied in full names (`pcm` meaning
   `anfs/pcm`) or always written?
4. The rename of `core/` and `stack/` to `anfs/`: in anfs-25m4x's one migration (recommended, one
   cut), or a step after it?
5. Does anfs-6iad (renaming `stack`) then stand on its own, now that the name is no longer in any
   address?
6. Spaces: mount points in the org's declaration and zone-style checks, as proposed above?
7. `~/spaces/anfs-dev` becoming `~/spaces/anfs` (the root space follows the org's label), or a
   space keeps a path of its own?
