---
type: item
id: anfs-s0vys
title: "Named releases: work staged toward a release by name, beside epics"
kind: idea
state: draft
unit_id: cqcsqv8hpd
blocked_by_ids: [anfs-lje1i]
needs: person
tags: [opening-night]
name: zephyr
created_at: "2026-12-29T15:56:05+08:00"
generated: {by: claude, at: "2026-12-29T15:56:06+08:00"}
---

# Named releases: work staged toward a release by name, beside epics

**Needs the person:** 

The person, 2026-12-29: releases get names, as milestones: "we're putting this in the XYZ release",
so work is staged over time toward a named release, not a version number. An epic groups work by
what it is for; a release by when it ships. Names can be meaningful (project codes) or random for
now.

Questions:
1. The word: "release" (the glossaries avoid "milestone": its term is epic) and its name (a word,
   as items' names are; a list to draw from, or chosen).
2. A release as a record (the store's `releases/`, as vrm's records are today, anfs-0.51.0.md): its
   name, its version once cut, its target date, its state (planned, cut, frozen, shipped).
3. Items targeted at one: a field (`release_id`), set by `wim update`, shown in `wim list`
   (`--release`), the ui's filters, and a release's page (what is in it, what is left).
4. vrm: `vrm cut <release>` takes the planned release's name; its notes list its items; what is
   not done moves to the next.
5. How it sits with chisel (anfs-lje1i: the manifest, edge and stable) and the version numbers.
