---
type: item
id: anfs-adru2
title: "Deferred: a SQLite index for the ui's lists (filter, order, counts); the files stay the truth"
kind: idea
state: draft
unit: ui
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T06:30:42+08:00"}
---

# Deferred: a SQLite index for the ui's lists (filter, order, counts); the files stay the truth

Deferred by the person (2026-12-19): not a performance problem today (12k events, 554 items
filtered in Ruby). Split out of anfs-8fdma's point 3. When it is taken up: the index belongs to
the data's owner (chorus for items, the event log for events), rebuildable, files on disk stay the
truth; facet counts are GROUP BYs, search FTS5. Measure first.
