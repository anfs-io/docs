---
type: item
id: anfs-ky0g6
title: "ui: organisation-first (switcher, /<org>/<kind>/<name>, an org's Home), System under /admin"
kind: plan
state: draft
unit: ui
after: [anfs-25m4x, anfs-2l8z9]
created: 2026-12-22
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
   Containers, Items, Docs, Spaces, Machines, Skills. An organisation with several docs stores keeps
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
