---
type: item
id: anfs-nqwgb
title: "ui shell after Cloudflare and Tailscale: hover rail, sections, Home notice, profile, hosts"
kind: plan
state: draft
unit_id: 8mw2aomzbf
name: salad
created_at: "2026-12-19T06:45:12+08:00"
generated: {by: claude-code, at: "2026-12-19T06:45:06+08:00"}
---

# ui shell after Cloudflare and Tailscale: hover rail, sections, Home notice, profile, hosts

The person (2026-12-19), with screenshots of Cloudflare's dashboard (light, icon rail that expands
on hover into labelled, sectioned menu entries) and Tailscale's console (dark; a "Did you know"
notice with a button; a profile at the lower left; a Resource hub link; expandable menu trees).
The list pages stay on the UniFi model (anfs-kygen, anfs-8fdma).

Evaluation and proposal:

1. **Rail expands on hover (Cloudflare):** it overlays the page (no reflow), after a short delay
   (~150 ms) so passing the mouse does not flash it; keyboard focus expands it too; no pin
   toggle (anfs-pl69r removed toggling). The phone keeps its tab bar.
2. **Sections and trees (Tailscale):** labelled groups, e.g. Work (Items, Docs), Toolkit
   (Packages, Containers, Images, Machines, Sources, Repos, Skills, Spaces), Observe (Events,
   System). Plugins declare their entry, section and children (views/plugin_nav.rb grows a tree);
   collapsed, the rail shows top-level icons only. cim's Clusters > Networks > Hosts is a tree.
3. **Hosts before cim:** the bus spans hosts, so a Hosts entry listing the bus's members, each
   expanding to that host's kinds. Needs anfsd to say who is on the bus and the kinds to be read
   per host (today the ui reads its own host); its own item.
4. **A notice on Home (Tailscale's "Did you know"):** from the toolkit's state, not marketing: a
   newer version to upgrade to, items that need the person, a failing check; one at a time, a
   button that does it or goes there, dismissible (remembered in the session).
5. **Profile at the lower left:** after auth (anfs-3u87v): Tailscale's serve sends the login, name
   and picture (Tailscale-User-Login, -Name, -Profile-Pic). Until then the host's name.
6. **Resource hub:** core's consumer docs (core/docs, the guides), rendered by the ui from the
   installed core (offline, the installed version), with a link to GitHub.

Suggested order: 1-2 after anfs-8fdma and before the Skills and Spaces pages (anfs-ewljy,
anfs-iaonu), so they land in their sections; 4 and 6 small, any time; 5 after anfs-3u87v; 3 its
own item.

The person (2026-12-19): agreed, all six, in the suggested order. Point 3 is anfs-ltpq3.

## Log

### 2026-12-19

Points 1 and 2 done: core@58827c1 (ui 0.25.0), stack@13e7998 (`chorus` 0.23.0, needs core/ui 0.25).

- **The rail opens on hover** after 150 ms into a labelled menu over the page (fixed, 56 to 240 px,
  no reflow), at once with the keyboard's focus; leaving closes it after 300 ms, taking the focus
  out at once; Esc closes it and holds it until the pointer or the focus leaves. No pin. Tooltips
  stay for the narrow icons (held after Esc; no JS) and are off while it is open or about to open,
  so none flashes before the menu. `public/rail.js` (node tests), `rail_controller.js`, `app.css`.
- **Sections**: Home on its own; Work (Items, Documents: dsm's entries); Toolkit (every kind:
  Packages, Containers, Images, Machines, Sources, Stacks, Repositories, Skills, Spaces); a
  plugin's own section after Toolkit; Observe (Events, System, with Open on your phone under it).
  Narrow, a rule between sections; open, their headings.
- **Trees**: an entry's children under it with a chevron, the current page's branch open; the
  current entry is the deepest whose path the page is at or under (else its `show`'s; a command's
  page is Events'), its ancestors lit while narrow. A count is on the icon narrow, on the row open.
- **Plugin API** (`Anfs::PluginNavs`): `nav` takes `section:`, `icon:`, a block of child navs (any
  depth), and `children: -> { [...] }` read per page (Navs or Hashes, kept 30 s), so cim's Clusters
  > Networks > Hosts and a Hosts entry (anfs-z9q7r) are a declaration. A plugin whose navs name no
  section is one entry in Work as before, its other navs its children. `navs` is every nav (counts,
  home), `entries` the top-level ones.
- **The top bar's places** now show only from 640 to 767 px (where there is no rail); the phone
  keeps its tab bar.
- The rail's foot (lower left) is empty, for point 6 (Resource hub) and point 5 (profile).

Verified in headless Chrome, 1440x900 and 390x844, light and dark, live data: hover after the
delay, overlay, grace, Tab, Esc, the chevrons, the current page, the phone unchanged, no page errors.
Open: points 5 and 6.

Point 6 done: core@d884629 (ui 0.26.0).

- **The Resource hub** is the rail's foot (pinned at the lower left; the profile, point 5, goes
  beside it): `/resources` is core's `docs/README.md` (the contents) and every document by section,
  `/resources/<path>` one document (`guides/chorus`; a directory's README is the directory's:
  `reference`), rendered with `Views::Markdown` (new `ids:`, GitHub's heading ids under `doc-`, and
  `links:`, a block each link goes through). Mermaid shows as its source: the ui draws none.
- **How it reads them**: compose.yml mounts `~/.local/share/anfs/sources/core/docs` read-only at
  `ANFS_UI_DOCS_DIR` (`/core/docs`), an `x-pcm.allow_mounts` as the bus's and the event log's are
  (pcm refuses `..` from the resource, and the anfs-sources mount set would mount every source);
  so it is offline and the installed version. On the host, the checkout's own `docs/`.
- **Links**: between documents, the hub's pages; out of `docs/` (a package's README) and each
  page's **On GitHub**, the file at core's origin from the Sources row (`anfs src list`: url and
  branch), no URL written in code. A slug is word segments only and the file must be a regular file
  under `docs/`'s real path (`Anfs::Resources`).
- **Phone**: a section of System (the System tab, lit there); 640-767 px the System menu's last
  entry.
- **The rail scrolls on its own** (the person's addition): the body scrolls inside the rail,
  overscroll contained, the foot pinned; at 1440x600 a wheel over it scrolled the rail 160 px and
  the page 0.

Verified in headless Chrome, 1440x900, 1440x600 and 390x844, light and dark, live data: the entry,
the index, a guide, an internal link, the GitHub link (200), no page errors.
Open: point 5.
