---
type: item
id: anfs-akuyt
title: "dsm's readers as consumers of wim's contract: index, Q&A, refs, attachments, validate"
kind: plan
state: draft
unit: dsm
after: [anfs-wlhl8]
alias: [optic]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T11:25:20+08:00"}
---

# dsm's readers as consumers of wim's contract: index, Q&A, refs, attachments, validate

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): step (2) of Q8's order.

## Spec

Every reader of the native item files inside dsm becomes a consumer of wim's contract, so a store
whose items live in another backend is indexed, searched, asked about and validated as ours is.

## Plan

The readers lamb's research (part 9.1) found, all inside dsm: the index (items, attachments and
`.qa.yml` by path glob) with search and counts over it; the Q&A sidecars (`dsm ask|answer|wait`,
`dsm question`); references and backlinks; `dsm show|list` of records; attachments (`dsm doc
create --attach`); migrate; `dsm validate`; `path` in `--json` (concert Q10 keeps it, optional in
the model). Each asks wim for items; what a backend lacks comes from wim's overlay (lamb Q3).
Progress from trailers needs only a resolvable id and stays as it is.

After the contract; then venture's items round (anfs-pfjaa) on the contract.

Size (*unsure*, lamb): medium.
