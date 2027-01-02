---
type: item
id: anfs-wyuw9
title: "Two child spaces: anfs/technical/ui on the parent's store, a second with a store of its own"
kind: plan
state: draft
unit_id: 5lzols7sd3
name: kebab
created_at: "2026-12-30T17:08:52+08:00"
generated: {by: claude, at: "2026-12-30T17:08:52+08:00"}
---

# Two child spaces: anfs/technical/ui on the parent's store, a second with a store of its own

## Why

The person (2026-12-30): agents are ramping up and the coordinator's chat covers all of anfs (the domain, the CLI, the kernel, extensions, the ui). Segment it, the anfs way, and test child spaces by using them (dogfooding: day one of real use, "3 degrees north and you're in Canada").

**Decided:** (the person, 2026-12-30) a part of anfs gets a child space of its own when its decisions and its traffic need a chat of their own (not by repository); a second session in the same space does not fit (one coordinator a space: it would be deaf to its own events and messages). Two child spaces, as variations that test different things:

1. **`anfs/technical/ui`, no store of its own**: its records resolve up to anfs/technical's store (the ui unit's items, dill anfs-l3ntf, elk anfs-m8uj0 stay where they are); its own coordinator, address (cnfs's ui notes go there), AGENTS.md and skills (psm.skills: the ui's: ux-design, ruby-ui, anfs-ui-page, dataviz; mountain anfs-fk39q). Tests: a child space working through its parent's store; two coordinators in one store and the same repositories (jobs, the guard).
2. **A second child space with a store of its own**: tests ids and links across stores (global ids; record_links' store, sagebrush anfs-89xei Q4). After seaside (anfs-2ie2u) has landed.

Made by wsm commands the person runs (the end-to-end test; restructure by command, never by hand); where a command is missing, an item.

**Decided:** (the person, 2026-12-30) the coordinator watches its own load and proposes a child space when it crosses a threshold: one or two major topics are fine; four or five at once, with heavy traffic from other agents, is the signal ("we're getting a lot of ui stuff: let's put someone in charge"). Manual first (the coordinator proposes it to the person, they make it together), automated later. The new space's coordinator reports up through its parent's report (a space's report composes its child spaces': `composition: true`), its reporting line. "Just like how a company actually works." The word for it (the person proposes "hire") is settled through domain-modeling.

**Decided:** (the person, 2026-12-30) no new glossary term yet: the words come after doing it once; and they are the person's words, human-friendly ("put someone in charge"), never "make a child space" (the technical how). The order: (1) after the demo, the person and the coordinator do it by hand with wsm's commands (`wsm create`, the child space on its parent's store, reporting up: nothing more); (2) then the ui's first write action: a button on a space's page, a dialog asking its name and what it is for (later: which items go with it, whether it gets a store of its own; first only the simple case), calling wsm's command through RPC (a method with its grant; the CLI first, then its ui, the space's rule). "And so then a new coordinator is born."

## Questions

1. Whether the ui child space waits for seaside too, or comes first (it needs no link across stores).
2. Which part is the second child space (fleet is the likeliest next with its own decisions).
3. What the parent's coordinator keeps: cross-cutting work and routing; the ui space's notes to and from it.
