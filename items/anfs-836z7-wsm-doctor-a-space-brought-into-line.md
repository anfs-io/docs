---
type: item
id: anfs-836z7
title: "wsm doctor: a space brought into line across its tools, each tool diagnosing its own part"
kind: plan
state: draft
unit_id: docs-cleanup
tags: [kiv]
name: judge
created_at: "2027-01-01T16:19:58+08:00"
generated: {by: claude, at: "2027-01-01T16:19:59+08:00"}
---

# wsm doctor: a space brought into line across its tools, each tool diagnosing its own part

The person, 2027-01-01, looking at partitia's console for cnfs/marketing (no docs repository: "This space has no docs store anfs can read", while `wsm list` says the space is `ok`): a space doctor that brings a space into line across all the tools, each tool looking after its own part (docs, agm, ...). It could create the docs repository by a naming convention; whether it asks or acts is a policy, maybe a setting at the user, machine or organisation level. Deferred for now.

## Proposed shape (for when it is picked up)

1. **Each tool diagnoses its own part of a space**, as each already contributes its block to space.yml (`wsm section`, anfs-01amm): dsm (a store it can read), agm (coordinator, hooks, guard), wsm (links, clones), cxm, vsm. One contributor verb per tool: rows of ok / warn / fail, each with the command that fixes it.
2. **`wsm validate [space]`** (the person, 2027-01-01: no new command; today it checks space.yml against its schema) runs them all and shows the rows, as `anfs validate` already asks every installed tool for the machine. `--fix` applies the fixes that are local and reversible (a clone, a link, `wsm repo create <space> docs` with the convention's label, a store's init). Anything beyond this host (a GitHub repository, a push, secrets) is listed as the person's, with its command, never done.
3. **`wsm list`, and the ui's space status, read the same diagnosis**, so cnfs/marketing shows what is wrong instead of `ok`.
4. **The policy comes later:** by default the doctor reports, and it fixes only with `--fix`. A setting (ask / auto / never, in the settings' layers: the organisation's source, the space, the machine) can come once the layers are settled.
5. **No new word:** validate, and `--fix` on it; `anfs validate --fix` is the machine's the same way (dusk).

Related: dusk (anfs-j7g6q), a machine's preflight and `anfs check`, the doctor for a machine; sled's `wsm repo create` (kernel 32cff5bc).
