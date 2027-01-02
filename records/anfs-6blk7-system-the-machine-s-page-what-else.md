---
type: item
id: anfs-6blk7
title: "System, the machine's page: what else belongs on it, from what the CLI already reads"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: tennis
refs: [anfs-z1jkv, anfs-l2ulj, anfs-mszto]
created_at: "2026-12-23T08:00:25+08:00"
generated: {by: claude-code, at: "2026-12-23T07:59:02+08:00"}
---

# System, the machine's page: what else belongs on it, from what the CLI already reads

The person, 2026-12-23: System (`/admin/system`) is the page of the machine the ui runs on; the
Grafana and GlitchTip tiles and everything about the ui's performance belong there, not on an
organisation's Home, and so does anything else about this machine. The first part is done (kernel
a10fbb5): System has "The ui's performance" (the ui's dashboard, Grafana, GlitchTip, Telemetry),
Telemetry moved to `/admin/system/telemetry` under System in the rail (the old address
redirects), and Home lost its Observe tiles (added by anfs-z1jkv's work; the dashboard is
anfs-l2ulj's; the loop is anfs-mszto's).

This is the evaluation of what else belongs there. The rule (the person, 2026-12-22): the ui only
calls the CLI through RPC; anything new is a CLI read first, then its row.

## What System shows today

1. Every kind as a card (count, a bar of statuses): Sources, Stacks, Packages, Containers,
   Images, Machines, Spaces, Repositories, Skills.
2. The ui's performance (new).
3. Open on your phone (`tsm serve list`).
4. Help.
5. Sources against kinds (the old Overview's matrix).

Most of 1 and 5 is the toolkit's catalog, not this machine's health: what is installed and from
where. Nothing on the page says whether the machine itself is well: the bus, the disk, the
services.

## What could go on it

Surveyed on this Mac, 2026-12-23. "Read" is the command behind it; "to add" means no read exists.

| Section | What it shows | The CLI read behind it | Why it matters |
| --- | --- | --- | --- |
| Health | the bus: nats, jetstream (messages, size, last), anfsd, shipper, recorder, dispatch, its pause, harnesses, podman, notify, inbox, post-merge (agents too, once installed) | `anfs bus status` (`--grant read`, a table: SERVICE STATUS DETAIL) | The one read that says the machine works. Today the dot in the top bar is the only trace of it. Here: dispatch paused since 12-16 and post-merge core failed, neither visible anywhere in the ui |
| Health | disk: free space on the volumes the toolkit writes (the home's, JetStream's store) | to add: `anfs system disk` or a `disk` row in `anfs bus status` (df on the JetStream dir and the home; warn under 10 %, fail under 5 %) | The disk filled today and stopped JetStream (anfs-mszto's notes). This Mac's data volume is at 92 % now. A row would have warned |
| Health | the podman machine: its disk (100 GiB), what is reclaimable (images 12.8 of 15.3 GB) | to add: `pcm machine` (or a row of `anfs bus status`'s podman: `podman machine inspect`, `podman system df`); macOS only, Linux has no machine | The containers' disk is a second disk that fills apart from the host's |
| Health | the services: launchd agents (`io.anfs.nats`, `anfsd`, `rpc`, `node-exporter`, `bitwarden`) or systemd user units, loaded, running, last exit | to add: `anfs service ls` (lib/anfs/service.sh already writes and loads them; linger is in bus status) | A service that died is otherwise found by its symptom |
| Health | recent failures: the tools' runs that ended non-zero, the last day | to add: `anfs log --failed [--since 1d]` (`anfs log` has no grant and no `--json` rows) | Home's Broken counts "commands failed today" from the ui's own jobs only, not from what ran in a shell |
| The ui's performance | p95 and error rate of the ui's requests, the last hour, the slowest route | to add: a read of VictoriaMetrics (`traces_span_metrics_duration_milliseconds_bucket` by `http_route`), e.g. `anfs telemetry stats --json` in anfs/telemetry | A number on the tile instead of a link: whether to open Grafana at all |
| The ui's performance | GlitchTip's open issues count | to add: a read of GlitchTip's API (`pcm` hook or `anfs telemetry issues`), the token from glitchtip's bind | The same: a count on the tile |
| Software | anfs itself: version, from source or a release, newer available; the sources' state | `ppm list` (VERSION LATEST, outdated), `anfs source ls` (clean, unpushed, dirty, ahead/behind) | Already Packages' and Sources' cards; here only the toolkit's own line (anfs and its kernel packages), and the sources that are dirty or unpushed |
| Containers | what runs on this machine, with health | `pcm ls` (STATUS: running, explicit, undefined) | Already the Containers card; the machine's view is the running ones and any unhealthy, not the 23 known |
| Machines | the VMs running on this machine, their addresses | `pmm ls` | Already the Machines card; the same cut: what runs here |
| Network | the tailnet addresses served from here (the ui, Grafana, a VM's ui) | `tsm serve ls` | Already in Open on your phone (the ui's own, the rest folded); a Network section would list all |
| Agents | dispatch's pause, the hosts (herdr-core, tmux) and harnesses (claude ok; opencode, pi no adapter) | `agm status`, `agm host ls`, `agm harness ls` (agm's ui plugin has a page of them) | Whether agents can run here. A row and a link to agm's page, not a copy |
| Host | this machine's record and its joins to a hub | `anfs device` (dvm; not installed here) | Identity: which host this is, to the hub. Empty until dvm is installed |
| Footprint | what the toolkit put on this machine | to add: `anfs implode --dry-run` (its scan, nothing removed); today `implode` has only `--yes` and `--all` | Rare: a link, not a row |

## Proposed layout

Ordered sections; each a row of a table unless said.

1. Health (rows, the first thing on the page): bus (one row each from `anfs bus status`, the ok
   ones folded into one "all ok" line), disk, podman machine, services, failed runs. A bad row is
   also a Home Broken line and a banner, as the bus is today.
2. The ui's performance (tiles, as now): p95 and error rate on the dashboard's tile, the open
   issues count on GlitchTip's; Telemetry stays a tile.
3. This machine runs (rows): containers running, VMs running, tailnet addresses served; each a
   link to its list filtered to this machine.
4. Agents (one row and a link to agm's page).
5. Software (rows): anfs's version and newer, sources dirty or unpushed.
6. Open on your phone, Help (as now).
7. The catalog: the kind cards and the sources matrix, moved below, or off to Catalog (links).
8. Footprint, host (links).

## Questions for the person

1. Health first, the kind cards moved down: or do the kind cards leave System for the Catalog
   place, so System is only the machine?
2. Disk: a row of `anfs bus status` (one read, one place to warn, anfsd can raise an event when it
   turns), or its own `anfs system disk`? And the thresholds: warn under 10 %, fail under 5 %?
3. The podman machine's disk: pcm's (`pcm machine`), or the same disk read?
4. Services: a new `anfs service ls` over launchd and systemd units, or rows in `anfs bus status`
   (it already has linger)?
5. Failed runs: `anfs log --failed --json` (the log every tool writes), shown here and counted on
   Home's Broken?
6. The ui's numbers (p95, error rate, open issues): a read in anfs/telemetry and anfs/glitchtip's
   packages, so the ui calls them through RPC like any tool, or links only, as now?
7. Should a bad health row raise an event (anfsd, the bus) so the loop of anfs-mszto picks it up,
   not only show on the page?
8. Agents: one row linking to agm's page, or agm's plugin adds its own section to System?
9. `anfs implode --dry-run`: worth adding for a Footprint link, or leave it out?
