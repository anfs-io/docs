---
type: item
id: anfs-46ip
title: "herdr's upgrade_check could say it is current"
kind: idea
state: draft
unit_id: 6uto690puj
tags: [toolkit]
name: jazz
created_at: "2026-12-14T14:00:00+08:00"
---

# herdr's upgrade_check could say it is current

**herdr's upgrade_check could say it is current** (2026-12-14, records/anfs-lgd3-software.md): `ppm software
list` takes an `upgrade_check` line whose `<from>` is its `<to>` as `current`; herdr prints
nothing when current, so its row is `stack/herdr current` with no version. Printing `herdr-core
<have> <have>` would show the version (stack, herdr's install.sh).
