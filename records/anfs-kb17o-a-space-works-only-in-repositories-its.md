---
type: item
id: anfs-kb17o
title: "A space works only in repositories its organisation owns; cim moves to an rws repository"
kind: plan
state: draft
unit_id: 5lzols7sd3
needs: person
tags: [kiv, security, opening-night]
name: summit
created_at: "2026-12-29T20:31:25+08:00"
generated: {by: claude, at: "2026-12-29T20:31:26+08:00"}
---

# A space works only in repositories its organisation owns; cim moves to an rws repository

## Goal

The person (2026-12-29): an organisation's space works only in the repositories it owns, and owns the documents of that work: cross-organisation work, and work across spaces, is not permitted, and anfs enforces it. Who works on a repository owns it and its documents.

What showed it: rws/technical has been building cim in anfs's repository (anfs/extensions, `packages/cloud-infrastructure-manager`): 24 commits since 2026-12-20, the latest cim 0.16.4 (5693a5e, 2026-12-29 18:54), most naming rws's items (rws-vvs7, rws-g3tc, rws-zu8c, rws-sx63), some none, while its decisions and tracking are in rws/technical's store. The code is anfs's, the record rws's; anfs's cleanup of outside contributions earlier on 2026-12-29 came of the same split.

## The work

1. **The rule**, written where the person and agents read it (kernel AGENTS.md, the agm skill, the glossary if a word is needed): a space commits only to the repositories its organisation owns and its space.yml names; work another organisation or space needs goes to that space as a report, a request or an interaction (agm message, anfs-interactions), never as commits.
2. **Enforcement**, by the tools: agm's guard refuses a commit in a repository the session's space does not own (a source linked in from another organisation is read-only to it); wim and dsm refuse a `Dsm-Item:` that names an item of a store the repository does not count; wsm refuses to add another organisation's repository as a space's clone (a read-only link allowed). Each with its test.
3. **cim moves to rws**: an extensions repository of rws's own (rws-io), cim's package with its history, rws's source of it (`anfs source create`), rws's stack installing it; anfs/extensions drops it; anfs's items on cim (anfs-vkl9, anfs-j0v8, anfs-lgqc, anfs-4uh9n, anfs-vuxkp, others by search) move to rws's store or are closed with a pointer. Agreed with rws/technical first, who is active on it; done after its current work.

**Needs the person:** the rule's scope, the enforcement points, and cim's move (its repository's name, its timing, and the items): asked once the design is written.

## Log

### 2026-12-30

- The publisher rule (anfs-xd0jk, decided 2026-12-30): .anfs holds an organisation's operation and may be private; published package repositories are public and stand alone, named after their publisher. Read this item against it.
- Deferred (kiv, the person, 2026-12-30): the note to rws/technical waits; it is in the middle of its work.
