---
type: item
id: anfs-nqwgb
title: "ui shell after Cloudflare and Tailscale: hover rail, sections, Home notice, profile, hosts"
kind: plan
state: draft
unit: ui

created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T06:45:06+08:00"}
---

# ui shell after Cloudflare and Tailscale: hover rail, sections, Home notice, profile, hosts

**Needs the person:** 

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
