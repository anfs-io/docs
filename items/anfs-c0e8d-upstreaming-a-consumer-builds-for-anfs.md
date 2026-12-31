---
type: item
id: anfs-c0e8d
title: "Upstreaming: a consumer builds for anfs and hands over code, docs and items in one move"
kind: plan
state: draft
unit_id: workflow
name: rubber
created_at: "2026-12-31T12:10:49+08:00"
generated: {by: claude, at: "2026-12-31T12:10:50+08:00"}
---

# Upstreaming: a consumer builds for anfs and hands over code, docs and items in one move

## Why

The person (2026-12-31): the layers that consume anfs build what anfs will later own. rws builds the Terraform provider and the cloud tools (ctm, cim) its cluster needs, with ui plugins; Roteoh builds the Google Cloud integration (every business has Google Workspace; agents will want mail and the rest). The natural place to build them is the consumer that needs them, and the natural end is upstream, anfs, as in open source. Today a hand-over is "build the spike, toss it over, anfs looks at it, maybe refactors, publishes": inefficient, and the docs (guides, items) stay behind in the consumer's store. Wanted: a formal process, like the release manager's, for a consumer to develop and then submit to upstream, in one smooth move: the code, its guides and documents, its items.

## The proposal

Two tracks, as open source has (a pull request for a change; incubation for a donated project):

**1. A change to something anfs already owns** (a fix, a feature of an existing package): today's path, a report or a request to anfs's coordinator, as now; never a patch kept in the consumer's own copy.

**2. A new capability built downstream to move upstream ("incubation")**
- **Declared at the start**, not at the end: the consumer files an epic in its own store with `upstream: anfs` (a field Quire's schema offers), and anfs's coordinator reviews its design then (a design review item in anfs's store), so it is built anfs-shaped from the first commit: anfs's conventions (the anfs-tool skill, layering, the glossary's words, tests, no consumer's names in code), in packages of their own in the consumer's source.
- **Everything belongs to the epic**: its items by `epic_id`; its guides, ADRs and notes naming it (a document's `epic_id`, yardstick's reflection makes it any record's); its packages listed on the epic (`packages: [rws/ctm, rws/cim]`). "Lift it all" is then a query, not a hunt.
- **The submission**: the consumer's coordinator sends anfs's coordinator a contribution (`agm message send --kind contribution`, naming the epic). anfs's coordinator reviews against a checklist (conventions, tests, security, the docs' audience, the words, layering, licence) and answers: accepted, changes asked (back to the consumer, as review items), or declined.
- **The move, by commands, with history**: the packages by `ppm move` (core's move.sh: history replayed); the documents and items by a store-to-store move (new: dsm, ids re-issued, each old id kept as `moved_to:` so links still resolve); in one transaction per kind, nothing pushed.
- **After**: anfs owns and releases it; the consumer depends on `anfs/<pkg>` and drops its copy; its later needs come back as track 1.

## Questions

1. Two tracks, incubation declared at the start with an early design review. Rec: yes.
2. `upstream:` on an epic, offered by Quire's schema, and `epic_id` on documents (yardstick). Rec: yes.
3. A message kind `contribution`, and the review checklist as a standard in anfs's store. Rec: yes.
4. A store-to-store move for items and documents, old ids kept as `moved_to:`. Rec: yes.
5. The first incubations: rws's ctm and cim with their ui plugins, the Terraform provider, and Roteoh's Google Cloud integration. Rec: yes, each declared now.

**Decided:** (the person, 2026-12-31) Q6, reversing Q1-Q4's "build downstream, then move": a capability meant for anfs is incubated upstream from the start. Its component (today a unit; `owner:` naming its maintainer, e.g. rws, as CODEOWNERS) is the lasting record of what it is; its epic is the building of it; both in anfs's store. The consumer works from a child space of anfs/technical (kebab, anfs-wyuw9: e.g. anfs/technical/cloud for rws's ctm, cim and the provider; anfs/technical/google for Roteoh's) on the parent's store, its coordinator the consumer's agent, seated by hrm, filing within its component. Their code goes on job branches in anfs's repos, merged to main only after anfs's review against the checklist (the pull request), under the space's approvals; they consume it live from the linked sources at once. What stays downstream is only their use of it (deployments, values, credentials, product glue). What is already built downstream (ctm, cim, the provider, Roteoh's Google Cloud work) moves once (`ppm move` with history; items and documents by a store-to-store move, old ids kept as `moved_to:`). Q1-Q4 are superseded; Q5 (the first incubations) stays open, reframed by Q6.

