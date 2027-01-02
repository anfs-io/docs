---
type: item
id: anfs-534os
title: "dsm: several builders' glossaries a store, each with a scope (cnfs: one per repo family)"
kind: plan
state: draft
needs: person
name: fern
created_at: "2026-12-25T20:12:17+08:00"
generated: {by: claude-code, at: "2026-12-25T20:12:08+08:00"}
---

# dsm: several builders' glossaries a store, each with a scope (cnfs: one per repo family)

Reported by the cnfs/technical coordinator (agm message a3c5be55, 2026-12-25; cnfs-4p8l's log in
cnfs/technical/docs): dsm FORMAT 2.13 allows one builders' glossary a store (`GLOSSARY.md` at the
root, each term once). cnfs needs several: one per repo family (partitia, appwork), the person's
choice (cnfs-4p8l Q5), terms grouped by engine and split by engine when large; the same word is a
term of several engines (IAM Account, CRM Account); an avoided word is avoided in its glossary's
scope only. Today cnfs keeps `glossaries/partitia.md` as a note, which `dsm validate` does not lint.

## Proposal

- A store may hold several builders' glossaries: `GLOSSARY.md` (store-wide) and
  `glossaries/<name>.md`, each `type: glossary` with a `scope:` (the units or repos it covers).
- A term is unique within its glossary, not the store; the same word may be a term in two.
- `Avoid` words apply within the glossary's scope (its units' items and docs, its repos), and the
  store-wide glossary's everywhere; `vocabulary` findings say which glossary.
- `dsm doc create --type glossary --name <name> --scope <units>` writes one; FORMAT.md's
  "Glossaries" section, the domain-modeling skill, `dsm migrate` (a `glossaries/*.md` note becomes
  a glossary) and the lint change with it.

**Needs the person:**

1. Several builders' glossaries a store, `GLOSSARY.md` plus `glossaries/<name>.md` each with a
   `scope:`, terms unique within a glossary and avoided words scoped to it, as proposed above.
   Rec: yes.
