---
type: item
id: anfs-yf77n
title: "Retire chorus from the live documents"
kind: task
state: done
unit_id: 6ee2b9sfi6
created_at: "2026-12-24T11:19:00+08:00"
closed_at: "2026-12-24T11:19:08+08:00"
generated: {by: claude-code, at: "2026-12-24T11:05:56+08:00"}
---

# Retire chorus from the live documents

## Spec

The person, 2026-12-25: chorus is retired from the docs store's live documents; history stays.
`records/mwuwe6que9-chorus.md` is dropped and stays as the record; its top note names the owners of its pieces
(dsm, agm's lifecycle hooks, rsm, anfsd, anfs/claude, anfs/opencode, anfs/pi, core's stacks).

- Live documents (units, notes, guides, open items) name the owner, or lose the sentence when it
  only describes chorus's past.
- History is left: reports, done and dropped items, research and review attachments, accepted
  ADRs, `MIGRATION.md`, `records/ux1njp9s30-old-names.md`.
- GLOSSARY.md: chorus under agm's `- Avoid:` (and `- Old names:` of agm and dsm), never a term;
  `records/ux1njp9s30-old-names.md` lists it. `dsm lint --info`: no vocabulary findings for chorus in live
  documents.

## Log

### 2026-12-24

- state: draft → done (claude-code)
