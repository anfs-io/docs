---
type: item
id: anfs-lm4ae
title: "Glossary: a section on sharing, across one person's machines and between organisations"
kind: task
state: draft
unit_id: remote-agents
blocked_by_ids: [anfs-74cd8]
needs: person
name: atoll
created_at: "2026-12-29T05:37:33+08:00"
generated: {by: claude-code, at: "2026-12-29T05:37:25+08:00"}
---

# Glossary: a section on sharing, across one person's machines and between organisations

**Needs the person:** 

A section of the glossaries on **sharing**, settled by the person (the domain-modeling skill), from dresser (anfs-74cd8) and its words in silver's session (anfs-t11yo, Q17).

Two cases, one vocabulary:

- **One person, several machines**: the same organisation's spaces on two of its own hosts (a laptop and a desktop; node2 and node3 as regions later).
- **Two organisations**: a consultancy and its customer (Roteoh and LGAT), a join sharing one space and its child spaces, never the machine scope.

The terms to settle (each in one glossary, its audience's): the join and its scope (a space and its subtree, dresser Q2), leave, federation, customer (against a product's tenant), hub and leaf as a person meets them, and what "shared" means for events, items and approvals. The consumers' terms go to `kernel/docs/concepts/glossary.md` with the guide that uses them (the user guide item); the builders' to `docs/GLOSSARY.md`.

Done when both glossaries have the section, `dsm lint` shows no glossary or vocabulary findings for it, and the user guide links it.
