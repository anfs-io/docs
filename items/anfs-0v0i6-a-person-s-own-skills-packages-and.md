---
type: item
id: anfs-0v0i6
title: "A person's own skills, packages and AGENTS.md travel with them: in their person entry"
kind: idea
state: draft
unit_id: operations
name: spider
created_at: "2026-12-30T15:32:46+08:00"
tags: [fleet]
generated: {by: claude, at: "2026-12-30T15:32:46+08:00"}
---

# A person's own skills, packages and AGENTS.md travel with them: in their person entry

## Why

The person (2026-12-30, in mountain's delivery talk, anfs-fk39q): some skills are a person's own, wanted in every space on every machine they use (Matt Pocock's grilling, domain-modeling and the like), and so is their way of working with agents (their AGENTS.md) and some packages (their editor and its config). Today the person carries theirs in a git repository of their own (rjayroach's `.anfs` and `anfs-extensions`). That works for one person; it does not for an organisation of 400: "Linda in accounting wants the Pocock skills and moves to a new machine: does she need a GitHub repo of her own?" With fleet's people and devices coming (badger anfs-gu7u9's fleet devices; hrm's people, scholar anfs-9w5zq Q2 deferred), this is the time to design it.

## The idea

A person's things are part of their person entry (a resource the organisation keeps: wombat anfs-imyze's `resources/people/<person>/`), not a repository of their own: their choices (skills and packages from the catalog, by address), their AGENTS.md (how they work with agents), small files of their own where a choice needs them. They travel with the person: every device that is theirs (fleet's device entries) installs them at the user scope; a shared node does not.

## Questions to settle (with fleet's devices and hrm's people)

1. What a person entry may hold: choices only (addresses of catalog definitions) and their AGENTS.md; or also small files (an editor's config), and where a definition of their own must live then (a source, as the person's rjayroach today).
2. Layering: the organisation's defaults for all its people (every person gets the `anfs` umbrella, or a starter set) under the person's own choices; who may change which.
3. Which machines apply a person's entry: their devices (fleet), any machine they sign in to, never a shared node; what leaving a device takes away.
4. Privacy and access: entries in a repository everyone in the organisation can read are fine for choices, never for secrets (those stay vsm's and sardine's, anfs-ftkl4); whether a person's AGENTS.md is private to them.
5. A person in several organisations (the person: anfs, Roteoh, rws...): one entry where (their home organisation), the others pointing at it.
6. The words (domain-modeling): no new term if "person" and its fields carry it.

**Decided:** (the person, 2026-12-30, "y all") the way forward: a person's things (their chosen skills and packages, their AGENTS.md) live in their person entry and travel with them to their devices, with no repository per person; an entry holds selectors (anfs-2fev4: `anfs/ --audience user`), not lists of names. Its numbered questions are settled with fleet's devices and hrm's people.
