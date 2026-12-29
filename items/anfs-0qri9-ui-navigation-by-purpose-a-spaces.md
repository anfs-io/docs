---
type: item
id: anfs-0qri9
title: "UI navigation by purpose: a Spaces accordion, space home pages, Infrastructure (blueprints, targets)"
kind: idea
state: draft
tags: [christmas-2026]
name: goggle
created_at: "2026-12-23T02:39:00+08:00"
generated: {by: claude-code, at: "2026-12-23T02:39:00+08:00"}
---

# UI navigation by purpose: a Spaces accordion, space home pages, Infrastructure (blueprints, targets)

The person's idea (2026-12-23), as Claude summarised it back:

1. Pick the organisation (the selector); its home page is a top view of its spaces.
2. The rail's Spaces entry is an accordion: opened, it lists the organisation's spaces in the rail.
3. A space's own page (e.g. marketing) is its home: the reports generated for that space (what is
   new, what is happening) and its items summary, as now.
4. Catalog resources grouped by what they do, not by kind: e.g. an Infrastructure accordion with
   Blueprints (what can be deployed) and Targets (where things run: the tailnet's other hosts,
   VMs, running containers).

Open: "targets" is also pim's word for a deployment destination (`lgat/digitalocean`); one idea if
a target is anywhere a blueprint can deploy to, else a separate word (e.g. Machines) for what is
running. The other groups (besides Infrastructure) to be worked out from the catalog's kinds.
Follows the CLI-then-ui pattern: what a page shows comes from the CLI's RPC.
Related: anfs-aa3l4 (the ui improvements list), anfs-3cypa (feeds and contexts per space).

## Log

### 2026-12-30

- gathered by anfs-s6o0e (the person, 2026-12-30): the organisation's and spaces' home pages redesigned for people after dill, with the design tools' integration (toolbox) as the precursor.
