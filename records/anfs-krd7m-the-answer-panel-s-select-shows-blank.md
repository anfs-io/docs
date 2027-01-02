---
type: item
id: anfs-krd7m
title: "The answer panel's select shows blank options: a block's it shadowed the choice"
kind: bug
state: dropped
unit_id: mwuwe6que9
created_at: "2026-12-19T13:35:10+08:00"
closed_at: "2026-12-29T15:41:18+08:00"
generated: {by: claude-code, at: "2026-12-19T13:35:08+08:00"}
---

# The answer panel's select shows blank options: a block's it shadowed the choice

Found by the person answering anfs-nvjor's Q2 (2026-12-19): the dropdown had no options to pick.
`items_questions.rb`'s select rendered `option(value: it, ...) { it }`: inside the option's own
block `it` is that block's parameter, so every option had its value but no text. Fixed with a
named block parameter; the spec now checks the option's text, not only its value (chorus
0.24.1).

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): chorus is retired

### 2026-12-24

- state: ready → done (claude-code): fixed in chorus 0.24.1 and kept in dsm's ui (items_questions.rb names the block's parameter, choice); the chorus unit closed (anfs-ov2uo)
