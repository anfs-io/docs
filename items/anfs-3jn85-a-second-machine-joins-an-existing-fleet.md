---
type: item
id: anfs-3jn85
title: "A second machine joins an existing fleet: at setup or fleet join, its entry, its bus link to the hub"
kind: task
state: draft
unit_id: platform
name: nightjar
created_at: "2026-12-31T14:36:55+08:00"
epic_id: anfs-az85u
blocked_by_ids: [anfs-zc92a]
generated: {by: claude, at: "2026-12-31T14:36:55+08:00"}
---

# A second machine joins an existing fleet: at setup or fleet join, its entry, its bus link to the hub

## What (badger Q10, piece 3)

A second machine joins its organisation's existing fleet (Sapphire): at setup (offered when the organisation's fleet exists) or later by `fleet join`: the operations repository cloned, its node entry written and committed, and its bus link to the fleet's hub (holly anfs-1ny19: the join names the hub's role; cotton anfs-c0gi: zero-touch where it can be), scoped to the organisation (dresser anfs-74cd8's scoping). The hub sees it (`fleet node ls` on both machines), events cross. Never a tailnet change from an agent (tsm serve/join are the person's). Tests with fakes (two temp HOMEs, a fake hub).

## Log

### 2026-12-31

- Wires sardine's secrets slice (anfs-2sdwe): setup makes the host key and the organisation's empty secrets.toml; a join adds the host as a reader.
