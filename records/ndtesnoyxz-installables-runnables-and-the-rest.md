---
type: item
id: ndtesnoyxz
title: "Installables, runnables and the rest: categories, one dependency word, scope, shared code"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: sage
created_at: "2027-01-02T10:13:44+08:00"
generated: {by: claude, at: "2027-01-02T10:13:45+08:00"}
---

# Installables, runnables and the rest: categories, one dependency word, scope, shared code

## What

The person (2027-01-02): packages, skills and schemas are installables, unlike containers and
machines (runnables); name the categories in the glossary, share their library code and their
words (one dependency word, not depends: and requires:), and their scope (where each installs to).
Follows caddy (zn8kdngoc6): schemas a catalog resource, dsm's, installed into a store.

## The review (research agent, 2027-01-02, read-only)

| kind | category | tool | verbs | dependency field | scope |
|---|---|---|---|---|---|
| packages | installable | ppm | install/remove/upgrade/prune/implode | depends: (63 package.yml) | user (+ machine-wide brew/apt) |
| skills | installable | psm/wsm | install/remove/apply/upgrade/prune | requires: (24 skill.yml) | user, space (psm.inherit cascade to the root space) |
| schemas | installable (to come) | dsm | install/remove | $ref | store |
| stacks | bundle | stm | install/remove | stacks: + members | -t host |
| spaces | installable/definition | wsm | install/remove/create/move | (depends: gone) | nested spaces |
| containers | runnable | pcm | install/up/down/build/bind/remove | x-pcm.depends_on (start order + bind) | host |
| machines | runnable | pmm | install/run/up/down/apply/remove | image: (a reference) | host |
| images | artifact | pmm | build/show | from: (a parent), iso: | host |
| isos | artifact | iso | pull/remove/prune | - | the iso store |
| blueprints+targets | deployable | pim | apply/destroy | inputs:/outputs: | another host |
| report-definitions | definition | rsm | run | reads: (an input) | - |
| releases | definition | vrm | cut/freeze/record | parts: | - |
| people | definition | hrm | create/show | - | - |

- Installable: placed from a source into a scope, linked live, recorded with by: claims, removed
  when none claims it. Runnable: has run state beyond its links (a process, a VM). Artifact: built
  or fetched, used by a runnable. Deployable: applied to another host. Definition: data its tool
  reads, never placed. Bundle: installs other kinds.
- Resolvers: lib/anfs/resolve.sh anfs_resolve (depth first, cycles refused, org-layer rule 3) is
  ppm's alone; psm rewrote it (_req_walk, for npx leaves); pcm (deps.sh), pmm (from:) and stm have
  their own. Claims: ppm dep:<pkg>, psm skill:<addr>, for the same meaning.
- Shared: record.sh (lock, atomic write, claims: ppm, psm), resource.sh (anfs_res_*: type, address,
  links, record, claims: psm only), link.sh, manifest.sh, skill.sh, schema.sh. dsm schema install
  needs almost nothing new: anfs_res_type schemas, anfs_resolve with the schema's depends, a record
  per store.
- Ecosystems: depends (apt, Homebrew, npm, Cargo, Helm, gemspec); requires (RPM, Python). JSON
  Schema's own required: beside a requires: in a schema file is a trap.
- Words taken: scope also names lib/anfs/scope.sh's ANFS_SCOPE (a list filter by directory);
  target is pim's kind and stm's -t; layer is ppm's org layering.
- A rename requires: -> depends: touches about 33 files; the reverse about 95.

## Log

### 2027-01-02

- landed: x-pcm in container.yml, the kinds register's marker
  - landed 2027-01-02: sage Q15, Q16 (and Q14's tags for containers): kernel 753f6da1, e8944303; extensions e26966c (15 containers); anfs/anfs 582144a (4); merged and pushed. pcm validate 23/23, optional 5/5, packages 14/15 (5 fails on main too); ui, traefik, postgres validate with the installed pcm. rws (console, powerdns) and cnfs (ruby-ci) told to move theirs.
- Q7's answer covers the subset and the $ref/depends agreement
  - The person's 'Y all' (2027-01-02) was on the synopsis of Q1-Q3, Q5, Q7 that said of Q7: schema.json is plain JSON Schema in our validator's subset (lib/anfs/schema.sh's), names its parent with $ref, the manifest's depends: lists the same, and validate checks they agree. So the subset rule and the $ref/depends agreement are decided with Q7 (not only in the withdrawn Q6, Q8, Q9). By: claude (coordinator); recorded for beret 1z8u88k7lm's spec.
