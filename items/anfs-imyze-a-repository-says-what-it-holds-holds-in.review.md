---
type: document
kind: review
description: "The wombat spike against Q1-Q11: built as decided on job wombat-spike, nothing merged; Q7's .anfs top, the root as write default and the follow-ups raise R1-R12"
generated: {by: claude-code, at: "2026-12-30T16:00:00+08:00"}
created_at: "2026-12-30T10:39:59+08:00"
---

# Review: the wombat spike (anfs-imyze) against its questions

For [anfs-imyze](anfs-imyze-a-repository-says-what-it-holds-holds-in.md). The spike is the job
`wombat-spike`, on the branch `wombat-spike` in each repository, **not merged, not pushed**. Your
review of Q1-Q11 against it comes before anything merges. The questions this review raises are
R1-R12, at the end.

## Where to look

| Repository | Commits (main..wombat-spike) | `agm job cd wombat-spike <repo>` |
|---|---|---|
| kernel | `3b149b55` wsm, `63d55ddd` fleet, `0c1ea17d` columns.yml, `56d20d69` hrm, `1694b2c4` git.sh | `kernel` |
| extensions | `db1dc9d` pim 0.2.0 (rebased on main's 0.1.4) | `extensions` |
| anfs (the `.anfs`) | `2711e03` anfs/technical's resources | `anfs` |
| infra | `56d32cc` deployments and targets out, the Worker stays | `infra` |
| docs | `6d558de3` the developers' glossary (this review is on docs main) | `docs` |
| roteoh's `.anfs` | `130e48a`, a scratch clone (wsm gives roteoh no job) | `~/.cache/anfs/organizations/anfs/jobs/wombat-spike/scratch/roteoh-anfs` |

Two scripts build what you can look at. Both use a temp HOME in the job's scratch, the job's own
tools, and nothing of the machine's:

- `~/.cache/anfs/organizations/anfs/jobs/wombat-spike/scratch/bin/acme-sample` builds the
  sample organisation, acme, from nothing. It installs every space and prints each tool's view.
  The sample is left at `scratch/acme/`: `src/acme-anfs` is its `.anfs`, and
  `home/.local/share/anfs/organizations/acme/spaces` is the spaces as wsm installs them.
- `~/.cache/anfs/organizations/anfs/jobs/wombat-spike/scratch/bin/anfs-views` runs wsm and pim
  on the job's `anfs` worktree, which is anfs's real `.anfs` on the branch.

### acme's .anfs

Its parts:
- root: people and `fleet.yml`;
- technical: a fleet node, a deployment and its target;
- technical's regions, apac and emea, each with its own node;
- hr: people;
- sales: nothing;
- hr/payroll: the escape hatch, its people in a repository of its own.

```
.
├── organization.yml
└── spaces
    ├── hr
    │   ├── payroll
    │   │   └── space.yml
    │   ├── resources
    │   │   └── people
    │   │       └── kim
    │   │           └── person.yml
    │   └── space.yml
    ├── resources
    │   ├── fleet
    │   │   └── fleet.yml
    │   └── people
    │       ├── ann
    │       │   └── person.yml
    │       └── raj
    │           └── person.yml
    ├── sales
    │   └── space.yml
    ├── space.yml
    └── technical
        ├── apac
        │   ├── resources
        │   │   └── fleet
        │   │       └── nodes
        │   │           └── sg1
        │   │               ├── machine.yml
        │   │               └── node.yml
        │   └── space.yml
        ├── emea
        │   ├── resources
        │   │   └── fleet
        │   │       └── nodes
        │   │           └── fra1
        │   │               ├── machine.yml
        │   │               └── node.yml
        │   └── space.yml
        ├── resources
        │   ├── deployments
        │   │   └── site.yml
        │   ├── fleet
        │   │   └── nodes
        │   │       └── web1
        │   │           ├── machine.yml
        │   │           └── node.yml
        │   └── targets
        │       └── cloudflare
        │           └── target.yml
        └── space.yml

```

### What wsm install leaves

Each space's `resources/` is one directory link beside its `space.yml` link. hr/payroll's
repository is cloned as `payroll-records`.

```
.
├── hr
│   ├── payroll
│   │   ├── payroll-records
│   │   └── space.yml -> <acme .anfs>/spaces/hr/payroll/space.yml
│   ├── resources -> <acme .anfs>/spaces/hr/resources
│   └── space.yml -> <acme .anfs>/spaces/hr/space.yml
├── resources -> <acme .anfs>/spaces/resources
├── sales
│   └── space.yml -> <acme .anfs>/spaces/sales/space.yml
├── space.yml -> <acme .anfs>/spaces/space.yml
└── technical
    ├── apac
    │   ├── resources -> <acme .anfs>/spaces/technical/apac/resources
    │   └── space.yml -> <acme .anfs>/spaces/technical/apac/space.yml
    ├── emea
    │   ├── resources -> <acme .anfs>/spaces/technical/emea/resources
    │   └── space.yml -> <acme .anfs>/spaces/technical/emea/space.yml
    ├── resources -> <acme .anfs>/spaces/technical/resources
    └── space.yml -> <acme .anfs>/spaces/technical/space.yml
```

### What the tools say (columns: place, space, by, kinds)

```
$ wsm repo find --space acme
acme/resources	acme	space	fleet people
acme/hr/resources	acme/hr	space	people
acme/technical/resources	acme/technical	space	deployments fleet targets
acme/technical/apac/resources	acme/technical/apac	space	fleet
acme/technical/emea/resources	acme/technical/emea	space	fleet
acme/hr/payroll/payroll-records	acme/hr/payroll	repository	people

$ wsm repo find fleet --space acme
acme/resources	acme	space	fleet
acme/technical/resources	acme/technical	space	fleet
acme/technical/apac/resources	acme/technical/apac	space	fleet
acme/technical/emea/resources	acme/technical/emea	space	fleet

$ wsm repo find fleet --space acme/technical
acme/technical/resources	acme/technical	space	fleet
acme/technical/apac/resources	acme/technical/apac	space	fleet
acme/technical/emea/resources	acme/technical/emea	space	fleet

$ wsm repo find fleet --write --space acme/technical/apac
acme/technical/apac/resources	acme/technical/apac	nearest	fleet

$ wsm repo find people --space acme
acme/resources	acme	space	people
acme/hr/resources	acme/hr	space	people
acme/hr/payroll/payroll-records	acme/hr/payroll	repository	people

$ wsm repo find people --write --space acme/sales
acme/resources	acme	nearest	people

$ wsm repo find deployments --write --space acme/technical/emea
acme/technical/resources	acme/technical	nearest	deployments

$ wsm repo list --resources --space all
acme/hr/payroll/payroll-records	clean	people

$ wsm validate acme/
acme	ok	-	-
acme/hr	ok	-	-
acme/hr/payroll	ok	-	-
acme/sales	ok	-	-
acme/technical	ok	-	-
acme/technical/apac	ok	-	-
acme/technical/emea	ok	-	-

$ fleet node list acme
web1	linux	amd64	web1	2026-12-30	acme/technical/resources
sg1	linux	amd64	sg1	2026-12-30	acme/technical/apac/resources
fra1	linux	amd64	fra1	2026-12-30	acme/technical/emea/resources

$ fleet node validate acme
acme	fleet	ok	in acme/resources acme/technical/resources acme/technical/apac/resources acme/technical/emea/resources: 3 nodes
acme/web1	entry	ok	node.yml and machine.yml
acme/sg1	entry	ok	node.yml and machine.yml
acme/fra1	entry	ok	node.yml and machine.yml
acme/fleet.yml	fleet.yml	ok	tailnet, hub, defaults, rules

$ hrm list
acme/ann	ok	Ann Lee	employee	0
acme/kim	ok	Kim Ito	employee	0
acme/raj	ok	Raj Patel	employee	0
acme/zoe	ok	Zoe Kim	contractor	0

$ pim target list
acme/technical/cloudflare	cloudflare	sample	acme's Cloudflare account (a sample: no secret, no account)

$ pim deployment list
acme/technical/site	-	anfs/static-site	acme/technical/cloudflare
```

### anfs's own .anfs (anfs-views)

```
spaces
├── marketing/space.yml
├── space.yml
└── technical
    ├── AGENTS.md
    ├── resources
    │   ├── deployments/{anfs-io,website}.yml
    │   └── targets/cloudflare/target.yml
    └── space.yml

$ wsm repo find --space anfs
anfs/technical/resources	anfs/technical	space	deployments targets

$ wsm repo find deployments --write --space anfs/technical
anfs/technical/resources	anfs/technical	nearest	deployments

$ pim target list
anfs/technical/cloudflare	cloudflare	REPLACE_WITH_ACCOUNT_ID	anfs's Cloudflare account: the anfs.io zone and the website

$ pim deployment list
anfs/technical/anfs-io	-	anfs/dns-zone	anfs/technical/cloudflare
anfs/technical/website	-	anfs/static-site	anfs/technical/cloudflare
```

## Q1-Q11 against the build

**Q1, the shape** (packages declare, wsm answers, no name convention). Built as decided, now in
Q10's words:
- Each package's `package.yml` declares `meta.resources: [{directory}]`:
  - fleet `fleet`
  - hrm `people`
  - pim `deployments` and `targets`
- wsm reads the installed packages' declarations (`anfs_declared resources`).
- `wsm repo find` is the only way any tool finds a place.
- Where to look: `kernel/packages/wsm/home/.local/bin/wsm` (`_res_load`, `cmd_repo_find`).

**Q2, no holder in another organisation's space.** Built.
- Each place belongs to its space's organisation.
- `wsm repo find` reads one organisation, except `ANFS_SCOPE=all`. hrm uses that to list
  every organisation's people, each addressed `<org>/<handle>`.

**Q3, presence, not a declaration.** Built.
- A kind is held where its directory is: `<space>/resources/<kind>/`, or the top of a flagged
  repository.
- wsm refuses `organization.yml` or `spaces/` anywhere but the `.anfs` (validate's `resources`
  rule).
- `--repository` is gone (see R4).

**Q4, several places (c).** Built, with one difference from the text (R1).
- A write goes to the nearest space up the tree that has the kind, else to the root's own (`BY`
  shows `nearest` or `root`). Q4's "else the organisation's only one" is gone, because every
  organisation now has a root space to fall back to.
- A read is the union down a subtree (`--space`).
- Two places in one space holding one kind (its `resources/` and a flagged repository):
  validate warns, and a write is refused.
- The same record in two places: hrm marks it `duplicate` and fails validate's `place` rule.
  fleet takes the first place wsm returns.

**Q5.** Superseded by Q10. Nothing of Q5's words was kept.

**Q6, resources beside space.yml.** Built.
- They live at `spaces/<path>/resources/<kind>/`.
- `wsm install` links `resources/` into the space's directory as a single directory link (in
  `_mf_plan`), not one link per file, so a new resource shows up without a reinstall. The link
  is only made once the directory exists, though (R5).
- On anfs's own `.anfs`:
  - Before: infra (anfs-io/infra) held `deployments/` and `targets/`.
  - Now they are `spaces/technical/resources/` in the `.anfs`.
  - infra's branch drops them and keeps the Worker (`cloudflare/`).
  - Its `mise.toml` now reads the account id through the space's link (R10).

**Q7, the root's resources are the organisation's own.** Built, with one point to settle (R2).
- `spaces/resources/` is the root space's, and a write with no place found goes there.
- No organisation's `.anfs` has a `people/` today (anfs, cnfs, lgat, rjayroach, roteoh, rws),
  so nothing moved. The fixtures (hrm's, dvm's) moved to `spaces/resources/people`.
- Q7 says "only `organization.yml` and `spaces/` stay at `.anfs`'s top". anfs's `.anfs` also
  keeps resource definitions there (`containers/`, `images/`, `machines/`; others have
  `packages/`, `stacks/`). The spike leaves them where they are (R2).
- roteoh, in the scratch clone:
  - It gets a root space, `spaces/space.yml`. Its id was written by hand; `wsm create` would
    write it otherwise.
  - `spaces/resources/fleet/fleet.yml` is a commented, empty fleet.yml. It keeps `fleet/` in
    git: a real file of the kind rather than a `.keep`.
  - roteoh-operations: `instances: true` is removed and the repository is left unused, not
    flagged `resources: true`. Nothing was deleted (R11).

**Q8, the escape hatch.** Built.
- `resources: true` on a space's repository entry, with the same layout at its top (R3).
- `wsm repo list --resources` lists them with their kinds.
- In acme: hr/payroll's `payroll-records` holds `people/zoe`, and `hrm list` shows zoe beside
  the others.

**Q9, a policy later.** Nothing built. Any kind may sit in any space. sales has none, by
convention.

**Q10, the words.** Built on the branches:
- Code and docs:
  - `meta.resources` and `resources: true` (schema, wsm, the packages).
  - The verb text for `find`, in core's `verbs`.
  - `docs/concepts/spaces.md`'s "Where an organisation's resources are".
  - The columns `PLACE` and `KINDS` in core's `columns.yml`.
- The consumers' glossary (kernel `docs/concepts/glossary.md`):
  - `resource` is now `resource definition`.
  - A new `resource` term, avoiding *instance*.
  - `instances` removed.
- The developers' glossary (docs, branch): `instance directory` became `resources directory`.
- These glossary changes stay on the branches until you have reviewed them. They are not on
  main.
- The rename sweep of today's "resource" elsewhere (for example the consumers' `resources.md`
  page) is left to its own item, as Q10 says.

**Q11, a configurable name.** Built in core and wsm.
- `organization.yml`'s `resources: {directory, label}`, defaults `resources` and `Resources`,
  read by `anfs_org_resources_reply` (core's `sources.sh`).
- A name that is not plain, or is `spaces`, falls back to `resources` with a message.
- A space cannot be given the directory's name.
- Every tool goes through `wsm repo find`, so none of them knows the name. resources.bats tests
  this with `estate`.
- The label is read, but no ui shows it yet (R8).

## What came out differently, or may be unwanted

- **git.sh** (`1694b2c4`, outside the brief).
  - The problem: every pre-commit of a `.anfs` with `spaces/<path>/resources/deployments/`
    failed with "git could not read the index". The staged export listed the space's folder and
    the kind's record under it, so checkout-index met the same file twice.
  - The fix: a root inside another is exported once.
  - Core's git-api, hooks and validate suites pass with it.
- **The pre-commit no longer validates people, targets or fleet nodes** (hrm's finding).
  - These kinds are `class: state`, and the kinds register has no paths for
    `spaces/**/resources/<kind>/`.
  - `hrm validate` itself still checks them all (R6).
- **The ui.**
  - The people page lists through `anfs.catalog.list kind=people`, which returns nothing on the
    branch (its tests pass on fakes).
  - fleet's nodes page still says "Repository".
  - The SDK's generated `wsm.repo.find` parameter is stale (R8).
- **fleet pull** pulls the `.anfs` now, since that is where the fleet is.
- **pim.**
  - Targets are resources (`class: state`), addressed `<space>/<name>`. A bare name resolves to
    the nearest up the tree (R9).
  - Relative inputs resolve against the space's directory.
  - `pim target validate` is gone (`pim validate` covers it).
  - Main's `state:` and fnox work was kept through the rebase.

## Tests

A failure counts only if main has it too (anfs-78f4t).

| Suite | Branch | Main |
|---|---|---|
| wsm resources, manage, validate, install; fleet; hrm (after the rebase on main) | 151/151 | - |
| wsm, whole suite (before the rebase) | 279/287: migrate 144, 147; reserved 178-181; run 201 | the same 7 fail |
| wsm resources.bats (was instances.bats) | 10/10 | - |
| fleet | 24/24 | its own, rewritten |
| hrm | 32/32 | 28/28 |
| dvm (runs the real hrm and wsm) | 16/17: test 15, `anfs device` | 15 fails too |
| core git-api, hooks, validate; ppm git | 45/45 | - |
| core verbs, registry | 7 fail: 49-51, 60, 84, 86, 87 | the same 7 |
| pim (no OpenTofu) | 29: 15 ok, 14 skipped | 25: 11 ok, 14 skipped |

The OpenTofu tests (pim's 14) are skipped on both. ownership.sh, layering.sh and calls.sh: exit 0 on
the branch. `anfs tool validate` wsm, fleet, hrm, pim: no fail but wsm's `grammar` row for
`space.completed`, on main too.

## Questions

R1. **A write with no `--space` goes to the root.** Q4's "else the organisation's only one" is
dropped: with a root space there is always a place, so `fleet join`, `hrm create` and `pim` with
no `--space` write to `spaces/resources/<kind>/` even when the kind lives only in a subspace (a
fleet kept in `technical/`). The alternative: no `--space` and one place only, that place. Rec:
yes, the root (one rule, no surprise when a second place appears).

R2. **Q7's "only organization.yml and spaces/ at .anfs's top" is about resources.** The
definitions a `.anfs` keeps (`containers/`, `images/`, `machines/`, `packages/`, `stacks/`) stay
at its top, where the catalog reads them. Rec: yes, Q7 read as resources only.

R3. **A flagged repository's kinds sit at its top** (`payroll-records/people/`), not under
`<repo>/resources/`. Rec: yes, its top (the repository is the space's resources directory).

R4. **A first place in a subspace is made by presence.** `mkdir spaces/<path>/resources/<kind>/`
in the `.anfs` (with a file in it); no tool flag creates one. `--space S` (fleet join, hrm
create, pim) replaces `--repository` and `--source`, and writes the nearest place up from S.
Rec: yes, presence.

R5. **The `resources/` link appears after `wsm install`.** A space whose `resources/` is new in
the `.anfs` has no link in its directory until wsm install runs again (the tools write in the
`.anfs` clone, so nothing is lost; only the space's directory lacks the link). Rec: yes to a
follow-up: wsm validate (or status) reports the missing link, and `wsm install` is its fix.

R6. **The pre-commit checks of state-kind resources.** people, targets and fleet nodes under
`spaces/**/resources/<kind>/` are not validated at commit (the kinds register has no such paths).
Rec: yes to a follow-up item: git.sh's staged export and the register cover a kind's directory
under any space's `resources/`.

R7. **Classes.** people and targets are `class: state` on the spike, as fleet's nodes were (pim
Q3). Rec: fold into mango (anfs-bdu07), which settles the classes; no new class on the spike.

R8. **The ui and the SDK.** The people page (`anfs.catalog.list kind=people`, now empty), fleet's
"Repository" label, organization.yml's `resources.label` (read, shown nowhere) and the SDK's
generated `wsm.repo.find` param. Rec: yes to a follow-up item after the merge: the ui reads
`hrm ls --json` and fleet's lists, shows the label, the SDK regenerated.

R9. **pim's targets addressed `<space>/<name>`** (`anfs/technical/cloudflare`), a bare name in a
deployment the nearest up its space's tree, and relative inputs from the space's directory
(website's assets `../marketing/website/dist`). Rec: yes (pim Q1, Q2).

R10. **infra's `mise.toml` reads the account id** through `../../resources/targets/...`, so it
works only in the space's clone (anfs/technical/infra), not a clone elsewhere. The alternative:
ask pim (`pim target show anfs/technical/cloudflare --json`). Choice: (a) the path as built, (b)
pim's show. Rec: b.

R11. **roteoh.** Its fleet goes in the root's `spaces/resources/fleet/` (the placeholder a
commented `fleet.yml`, not a `.keep`), roteoh-operations left unflagged and unused (deleted
never). Rec: yes; roteoh-operations removed from the space later, at your go, if nothing uses it.

R12. **Merge.** Once R1-R11 are answered: the spike's branches land in order (kernel, extensions,
anfs, infra, docs) after main is rebased in again, then `wsm install` of anfs/technical, then
push at your go. Rec: yes, after the fixes R1-R11 ask for.
