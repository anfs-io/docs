---
type: item
id: anfs-j46zc
title: "anfs-model's gaps from anfs-console: question and document shows, space create's commit"
kind: task
state: draft
unit_id: toolkit-api
blocked_by_ids: [anfs-sbfx0]
name: piglet
created_at: "2026-12-27T05:42:10+08:00"
generated: {by: claude-code, at: "2026-12-27T05:42:03+08:00"}
---

# anfs-model's gaps from anfs-console: question and document shows, space create's commit

anfs-model makes a model of every noun with `list` and `show` (anfs-sbfx0). cnfs's anfs-console
moved onto it (cnfs-1ngm, testbed c6d067c) and had to fill three gaps with models of its own:

1. **No question model:** `dsm.record.question` has no `show` (dsm's questions: `dsm ask`, `dsm
   answer`); a show by id makes `Anfs::Question.find`.
2. **No document model:** `dsm.doc` has no `show`; likewise `Anfs::Document.find`.
3. **`Anfs::Space.create` has no commit option:** `wsm space create`'s `--commit`/`--no-commit` is
   not in the schema the model is generated from (or the generator drops it).

To do: the commands (with their tests and the schema), then `bin/generate model`, then tell
cnfs/technical so anfs-console drops its own models.
