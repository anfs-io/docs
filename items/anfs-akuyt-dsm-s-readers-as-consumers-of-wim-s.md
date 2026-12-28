---
type: item
id: anfs-akuyt
title: "dsm's readers as consumers of wim's contract: index, Q&A, refs, attachments, validate"
kind: plan
state: draft
unit: dsm
after: [anfs-s38n0, anfs-vpwr0]
alias: [optic]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T11:25:20+08:00"}
---

# dsm's readers as consumers of wim's contract: index, Q&A, refs, attachments, validate

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): step (2) of Q8's order. Retargeted 2026-12-28 to
[pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md) once river
(anfs-wlhl8) and the task backends were dropped: no other backend, no overlay, no contract. Its
reason now is pasture's layers: dsm's commands are a client of the family tools, and the store
engine keeps the bytes, never the meaning.

## Spec

Every dsm command that answers about items (show, list, search, ask, validate, the index's counts)
gets them from wim's commands, never from its own parse of the item files; the store engine under
Quire stops interpreting items' fields. This closes the "readers going to files" and "store engine
holding the model" rows of pasture's section 3.

## Plan

The readers, from pasture's section 3 (kernel f5fbac00): the loader's second parse of every item's
fields with the alias rule and "active" (`format/format.sh:74-174`), and what runs on it (validate's
lint, git history, the documents' commands, migrate, the alias lookup `_fmt_find`); the index
telling an item, its attachments and its Q&A sidecar apart by a hard-coded `items/` path
(`index/index.sh:491-505`, `:726-771`) rather than the kind's declared place; references and
backlinks (`format/refs.sh:146-167`, `:284-292`); the Q&A sidecars (`format/qa.sh:478-490`, `dsm
ask|answer|wait`, `dsm question`); attachments (`dsm doc create --attach`); a notice's state from
its items (`format/notice.sh:91`); `path` in `--json` (concert Q10 keeps it). Each asks wim for an
item's meaning (its state, whether it is active, its aliases) and the store engine only for bytes.
Progress from trailers needs only a resolvable id and stays as it is.

Waits for [hearth (anfs-vpwr0)](anfs-vpwr0-the-quire-package-quire-s-specification.md), the
quire package: the meaning wim gives (a state's category, what is active, an item's aliases) is
quire's data, the rules computed in wim (pasture Q4 a). Pasture's answers are in (Q4 a, Q5, Q6 a,
Q10); the id grammar is [pendant (anfs-9dfza)](anfs-9dfza-configurable-ids-a-store-yml-s-id-scheme.md)'s.
Its counterpart on the write side is [zinc
(anfs-o3ny7)](anfs-o3ny7-the-store-engine-s-write-boundary-wim.md), the store engine's write
boundary: optic stops the engine reading items' meaning, zinc stops wim writing their bytes.
Then pasture's items round (its section 7, venture's moved there).

Size (*unsure*, lamb): medium.

## Log

### 2026-12-28

- Pointed at pasture's follow-ups (2026-12-28): after hearth (anfs-vpwr0), the quire package, whose data gives the meaning wim answers with; zinc (anfs-o3ny7), the store engine's write boundary, named as its write-side counterpart, not a blocker.
- Retargeted (2026-12-28) to pasture (anfs-s38n0): after: anfs-wlhl8 (dropped) to anfs-s38n0; the spec and plan rewritten to the layers (dsm's commands a client of wim; the store engine keeps bytes, not meaning), the overlay and other backends gone, the readers cited from pasture's section 3. Title kept (wim update sets no title): its word contract is river's.
