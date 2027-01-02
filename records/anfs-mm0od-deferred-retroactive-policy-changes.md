---
type: item
id: anfs-mm0od
title: "Deferred: retroactive policy changes (redacting what was already readable)"
kind: idea
state: draft
unit_id: 4oxn1ouk65
tags: [security]
name: saffron
created_at: "2026-12-19T15:52:44+08:00"
generated: {by: claude-code, at: "2026-12-19T15:52:43+08:00"}
---

# Deferred: retroactive policy changes (redacting what was already readable)

Deferred by the person (2026-12-19). From anfs-ici0c's policy section: whether a policy change
applies forward only or retroactively is itself a setting. A retroactive restriction on content
that was already readable (the redaction case) cannot be done by policy alone, because git keeps
history: the content moves to a store with narrower access, is encrypted, or history is rewritten
(and every clone is then stale). anfs must say which it does, never pretend. Not now.
