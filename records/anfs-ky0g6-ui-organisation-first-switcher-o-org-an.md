---
type: item
id: anfs-ky0g6
title: "ui: organisation-first (switcher, /<org>/<kind>/<name>, an org's Home), System under /admin"
kind: plan
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-25m4x, anfs-2l8z9]
name: seashell
created_at: "2026-12-22T13:23:28+08:00"
generated: {by: claude-code, at: "2026-12-22T13:23:20+08:00"}
---

# ui: organisation-first (switcher, /<org>/<kind>/<name>, an org's Home), System under /admin

The person, 2026-12-22: with the organisation as the namespace (anfs-t0r8s), the ui should be
structured around it, as Cloudflare's and Tailscale's are around an account or a tailnet: select
an organisation and you are inside it. That is where a non-technical person spends their time; a
technical person switches to an admin mode for what belongs to no organisation.

**Decided:** the shape (the person, 2026-12-22):
1. An organisation switcher at the app's level (the top of the rail): the organisations with
   `ui: true`, and All; "Organizations → New organization" there (anfs-fdmwe's form).
2. Inside an organisation, everything is scoped to it: its Home (what waits on the person, its
   running containers as tiles with links into them, its spaces, recent activity), then
   Containers, Items, Docs, Spaces, Machines, Skills. An organisation with several document stores keeps
   a store picker on its Items pages.
3. All: the summary across the `ui: true` organisations (anfs-tfja3's `dsm counts`).
4. An admin mode for the technical person: System, what belongs to no organisation (the host's
   health, the kernel and its tools, sources, events, the bus, Help, the ui's settings).
5. Deferred: Tailscale per organisation (a design of its own, to settle first); several hosts
   (belongs with System and the bus).

Proposed by Claude (not decided):
- The organisation in the URL, not a cookie: `/o/<org>/containers`, so links and tabs carry it.
- Owned versus used: a resource shows under the organisation that owns it (`anfs/postgres` under
  anfs), and an organisation's pages also show what it uses from others ("used by lgat's app"),
  from the declared dependencies.
- Admin mode is a view at first, not a permission; the read and write grants stay what decides
  what a caller may do.

This supersedes anfs-z4d1u's store dropdown on the Items pages and its Home: Home becomes an
organisation's Home, or All.

Open:
1. (answered below)
2. Standing rule check: "one ui, for operators only, never outside-facing". A non-technical person
   inside their organisation: still an operator on the tailnet (the rule holds), or the first step
   toward a ui for an organisation's members (the rule changes)?

**Decided:** scoped down for the first version (the person, 2026-12-22): the switcher lists every
organisation declared on the machine (`ui: true` is ignored for now); no All view; New organization
is in. The work is to model an organisation in the pages and get a flow going: its Home; its items
(only that organisation's stores); its events (only events about it); and so on. Nothing the ui has
today is removed.

How the reads line up (Claude, 2026-12-22): anfs-tfja3's pages already read only the selected
store, and `dsm counts` takes the stores it is given: an organisation's pages pass its stores only,
and the rail counts the current organisation's. Events: a space's own log is that space's; the
host's log (containers, packages, sources) is filtered by the subject's organisation, which every
subject now carries (`<org>/<name>`, anfs-t0r8s).

**Decided:** URLs are `/<org>/<kind>/<name>`: `/donwunder33` an organisation's Home,
`/donwunder33/containers` its containers, `/donwunder33/containers/home-assistant` one,
`/lgat/spaces/marketing/social-media` a space. Every URL means one thing and can be shared; the
switcher navigates (a cookie only remembers the last organisation, for `/`). What belongs to no
organisation is under `/admin/...`, beside `/help` and the ui's assets; those top-level words
(`admin`, `help`, `assets`, `new`, ...) are reserved, and an organisation declaring one as its name
is refused when it is added (the person, 2026-12-22). Reason: under anfs-t0r8s the organisation is
part of every resource's name, so a resource's URL carries it anyway, and a URL never grants access:
a token and a membership check on every request do (Claude; the person agreed).

**Decided:** order: after anfs-25m4x's switch-over and push and anfs-2l8z9's renames, before
`anfs organization new` and the person's end-to-end test (anfs-fdmwe), which then runs in this ui
(the person, 2026-12-22).

## Log

2026-12-22 (Claude): built on branch `ky0g6` of anfs-io/system (worktree `~/work/ky0g6-kernel`),
not merged or pushed. Three commits:
- `anfs organization add` refuses the ui's top-level words (`GITSRC_RESERVED_ORGS` in
  `distro/lib/anfs/sources.sh`: about, admin, assets, commands, controllers, help, jobs, new,
  plugins, restart, up, updates, vendor); organization.bats covers it.
- ui: every declared organisation at `/<org>`: Home (what waits on you in its stores, its running
  containers as tiles, its spaces, catalog counts, recent events), `/<org>/spaces` and a space
  (`/<org>/spaces/<path>`, the root space at `/<org>/spaces/<org>`: its repositories, skills, events,
  the plugins' sections), `/<org>/events` (about its spaces or a subject in its namespace), and the
  catalog: packages, containers, images, skills, blueprints, targets, each the shared list page and
  a page per resource. A blueprint's page shows its contract (description, categories, inputs,
  outputs) and its implementation folders; a target's its provider and its credentials' names
  only; read only. The switcher (beside the brand) lists every declared organisation, then New
  organization (`/new`, a placeholder pointing at `anfs organization add` until anfs-fdmwe's form)
  and Admin. The cookie `anfs_ui.org` remembers the last one for `/`. The machine's pages moved
  to `/admin` (Home, System, Events, Spaces, every kind), every internal link with them; no
  redirects from the old URLs. No `/~/` resolver exists yet (anfs-9s6kb), so none was changed.
  Plugins may offer pages per organisation (`organization_pages`), with `organization` set.
- dsm's ui: Items, Documents, Units and the Register at `/<org>/...`, over that organisation's
  stores only (a store's repository's first segment), every link kept under `/<org>`; Home's
  attention lines scoped too. Its pages stay at `/items` etc. for every store together.

Tests: ui 388 runs, 0 failures (organizations_test.rb new: the organisations, the catalog, the
pages; a test holds the ui's reserved list equal to the bash one); dsm plugin 123 runs, 0
failures; RuboCop clean on both. Headless Chrome against a trial ui from the worktree (port
9494, read-only): 1440x900 and 390x844, light and dark, over an org's Home, spaces, a space,
items, events, the six catalog lists, a blueprint, Admin and New; a facet ticked (count and Clear
change), a header sorted, the filters folded, the phone's sheet opened, the switcher opened; no
page errors. Screenshots in `~/work/ky0g6-shots/`. Core docs updated (sources-and-the-catalog,
the dsm guide, signals-events-work) and the ui's README.

Open (not decided):
1. Plugins' machine-wide pages (`/items`, `/docs`, `/register`, agm's) stay at the top, and
   their prefixes are refused as organisation names in the ui (the switcher names one it cannot
   show). Move them under `/admin`, or keep them?
2. Blueprints and targets: no core tool lists them, so the ui reads `blueprint.yml` and
   `target.yml` from the sources' checkouts. The ui's container does not mount the sources yet
   (compose.yml), so the live ui shows those lists empty with a note until it does, or until a
   core read exists (anfs-0bw53 is about catalog resources in the kernel). Which?
3. The root space's URL `/<org>/spaces/<org>` repeats the name; a space named like its
   organisation's first segment is ambiguous with it.
4. The rail's counts are machine-wide, so an organisation's rail shows none; per-organisation
   counts need anfs-tfja3's `dsm counts` over its stores.
5. Container events name podman's container (no organisation), so an organisation's Events
   miss them unless their subject carries `<org>/<name>`.
6. Who owns the reserved list: it is in bash (sources.sh) and in the ui, held equal by a test;
   a plugin's prefixes are refused only in the ui.

**Decided:** (the person, 2026-12-22) open question 1: dsm's and agm's machine-wide pages move
under `/admin` (`/admin/items`, `/admin/docs`, ...); those words are then free as organisation
names (the reserved list shrinks).

**Decided:** (the person, 2026-12-22) open question 2: blueprints and targets come from a core
read over RPC (a kernel anfs command exposed as an RPC method; the kernel names no tool), not from
the files; no sources mount.

**Decided:** (the person, 2026-12-22) open question 3: an organisation's Home is its root space:
`/<org>` shows the root space's repositories, items, events and resources; child spaces at
`/<org>/spaces/<path>`; no `/<org>/spaces/<org>`.

**Decided:** (the person, 2026-12-22) open question 6: the reserved words live in one kernel data
file that both bash and the ui read (no second copy, no equality test); the ui refuses plugin page
names from it.

2026-12-22 (Claude): the decisions built on branch `ky0g6`:
- `distro/lib/anfs/reserved-names`: about, admin, commands, controllers, help, jobs, new, plugins,
  restart, updates, vendor (assets and up dropped: no top-level page uses them). `anfs
  organization add` reads it (sources.sh); the ui reads it (`Anfs::ReservedNames`, the file
  mounted read-only beside Help's docs in compose.yml) for organisation names and plugin prefixes.
  The ui's copy and its equality test are gone.
- `anfs catalog list <blueprints|targets> [--organization=<org>] [--json]` (resolve.sh's
  `anfs_catalog_rows`, first source wins, a name two sources define refused naming both), exposed
  as `anfs.catalog.list`; the SDK regenerated from the worktree's kernel (the only change), the ui
  re-vendored and reading it (`Anfs::Catalog`).
- A plugin's pages are Admin's (`/admin/items`) and, for its `organization_pages`, an
  organisation's (`/<org>/items`): the plugin writes `/items/...`, the ui places it (`Anfs.place`,
  the app's `place_path`: nav, attention lines, search, named paths). dsm's CLI links
  (`DSM_UI_URL`) go to the project's organisation (`/<org>/items/<id>`), else `/admin`.
- `/<org>` is the root space's page under the organisation's header, what waits and its
  containers above it, its other spaces and catalog counts below; `/<org>/spaces` lists the
  others; an organisation with no root space shows its recent events in its place.
- `chorus`'s ui plugin (anfs-io/stack; the guard is agm's now): its guard section read
  `wsm show` as a Hash and failed on the typed result (already on main); fixed, and its tests
  moved to `/admin/spaces`.

Tests: ui 390 runs, 0 failures; dsm plugin 124, `chorus` plugin 11, 0 failures; RuboCop clean on
all three; bats organization (22), source (33), dsm docs, notices, search, refs all ok; SDK 76
runs, 0 failures with the worktree's kernel (its drift test against the installed anfs fails
until this kernel is installed). Headless Chrome against a trial ui (port 9494), screenshots in
`~/work/ky0g6-shots/decided/`, no page errors; the trial talks to the installed anfs, which has
no `anfs.catalog.list` yet, so its blueprints and targets show "Could not be read" until the live
machine runs this kernel.

Still open (not decided): the rail's counts per organisation (question 4 above) and container
events naming no organisation (question 5).
