---
type: item
id: anfs-97sld
title: "Runs through herdr can reach herdr-core's socket: no HC_* in a run, the socket among its secrets"
kind: bug
state: draft
unit_id: 4oxn1ouk65
created_at: "2026-12-24T12:29:50+08:00"
generated: {by: claude-code, at: "2026-12-24T12:29:50+08:00"}
blocked_by_ids: [anfs-t1eky]
tags: [security, opening-night]
name: tortoise
---

# Runs through herdr can reach herdr-core's socket: no HC_* in a run, the socket among its secrets

From anfs-t1eky's question 4, deferred by the person (2026-12-25) until the plan is implemented: as built, agm's herdr session host passes `HC_*` into the program's environment, and herdr-core's socket can run commands outside a run's sandbox. Proposed: a run gets no `HC_*`, herdr-core's socket and state directories are among its secrets, and `hc` joins `Never`.

Until this is settled, dispatched runs use the plain-process session host (anfs-t1eky question 5), not herdr's.

Found 2026-12-25 (anfs-t1eky-herdr-plugins.research.md): the Herdr app's JS mods are unsandboxed and reload on save, so a run that can write `~/.config/herdr-app/` (mods, the control socket), `~/.config/herdr/` or herdr-core's templates gets code run as the person; add them to this item's list. Approvals are never carried in herdr labels or documents (anything running as the person can write them).
