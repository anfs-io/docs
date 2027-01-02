---
type: item
id: anfs-6i0px
title: "anfs ui restart unloads the launchd agent, then cannot load it again, leaving 9292 down"
kind: bug
state: draft
unit_id: 8mw2aomzbf
tags: [fleet]
name: ginseng
created_at: "2026-12-24T04:19:03+08:00"
generated: {by: claude-code, at: "2026-12-24T04:19:03+08:00"}
---

# anfs ui restart unloads the launchd agent, then cannot load it again, leaving 9292 down

Found 2026-12-24 by an agent (the wsm-state work), from a Claude Code session on this Mac:
`anfs ui restart` unloaded `io.anfs.ui`, then failed with "could not load io.anfs.ui (no GUI
session?)" and left 127.0.0.1:9292 down. `launchctl bootstrap gui/501
~/Library/LaunchAgents/io.anfs.ui.plist` loaded it again. The restart should not unload what it
cannot load back: `launchctl kickstart -k gui/<uid>/io.anfs.ui` restarts in place; a failed load
says the command that recovers it. A candidate for the person's bug-fix proof (anfs-k3ehi).
