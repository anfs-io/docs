---
type: item
id: anfs-2zt2u
title: "after becomes blocked by / blocks everywhere: data, schema, commands, ui, sdk"
kind: task
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-gzh5w]
name: quasar
created_at: "2026-12-29T16:33:42+08:00"
closed_at: "2026-12-29T18:27:55+08:00"
generated: {by: claude, at: "2026-12-29T16:33:42+08:00"}
---

# after becomes blocked by / blocks everywhere: data, schema, commands, ui, sdk

## Goal

One word for the relation between items that wim calls "after" (seaside anfs-2ie2u, Q4 and Q13, the person 2026-12-29): **blocked by / blocks**, in the data, the schema, the models, the SDK, the commands and the ui.

## Scope

1. dsm's name map gains `after_ids` → `blocked_by_ids` (and `after_outside`/cross-store entries → `external_blocked_by`); `dsm migrate` on this store, rws/technical's and cnfs/technical's, as acorn did.
2. wim: `--after` → `--blocked-by`; `after_ids=` → `blocked_by_ids=`; its derived `blocked_by_ids`/`unblocks_ids` go (the open ones are a filter); its `links:` leave `package.yml` and come from Quire's schema (Q1).
3. The marker **Blocked by:** → **Waiting on:** in dsm's FORMAT, its lint, and every item and unit.
4. Quire's schema (hearth's step 2) declares it with `x-quire-association: {class_name, name, inverse_of, external}`.
5. The ui (wim's plugin) and the SDK on the new names; the spike's schema too.
6. The glossaries: "blocked by" in the consumers' (with the docs change), the builders' marker entry, `after` under Avoid and Old names; the skills (wim, dsm) and the docs.

No alias, no shim: the old names go.

## Log

### 2026-12-29

- state: draft → done (claude): merged in kernel and sdk, the three stores on FORMAT 3.1
- rws/technical store migrated to 3.1 by the coordinator after a note to its coordinator (c651cbb6): rws docs 5e3d819 (11 files), index rebuilt, dsm and wim validate clean. All three stores on 3.1.
- Merged: kernel 479b9d93..f24d0920 (dsm FORMAT 3.1 and dsm migrate --to 3.1, wim, wim ui, docs and skills with the consumers' glossary's blocked by, the vendored sdk), sdk beeb48e (0.52.0, schema and stubs). Stores migrated: anfs/technical a62f48e (207 files), cnfs/technical 5846f38 (14 files); GLOSSARY 7b83917. rws/technical waits on the coordinator (it is active): 11 files, blocked_by_ids and 1 marker. Job blocked-by removed. Not pushed; the live ui needs a restart.
